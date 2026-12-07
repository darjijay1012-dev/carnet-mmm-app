import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../storage/token_storage.dart';
import 'api_endpoints.dart';
import 'retry_interceptor.dart';

/// Builds the app's [Dio] instance with:
///  - a Bearer-token request interceptor (token read from [TokenStorage]),
///  - a 401 handler that transparently refreshes the JWT once and retries,
///  - pretty logging in debug builds only.
class DioClient {
  final TokenStorage _tokenStorage;

  /// Called when refresh fails / no refresh token exists, so the app can drop
  /// to the unauthenticated state and route back to login.
  final void Function()? onSessionExpired;

  /// Called when a request is being retried because the API is slow to answer,
  /// so the UI can explain the wait instead of showing a dead spinner.
  final void Function()? onApiWaking;

  late final Dio dio;

  /// The in-flight token refresh, shared by every request that hits a 401
  /// while it runs.
  Future<String?>? _refreshing;

  DioClient({
    required TokenStorage tokenStorage,
    this.onSessionExpired,
    this.onApiWaking,
  })
    : _tokenStorage = tokenStorage {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        // The API is always on (Railway), so these no longer have to cover a
        // 20–50 s cold start. Connect is TCP + TLS only: 15 s is generous even
        // on a weak 3G signal, and failing sooner shows a real network problem
        // sooner. Receive stays at 30 s for the slow server-side work
        // (checkout calls Razorpay / Shiprocket); send covers photo uploads.
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 60),
        contentType: Headers.jsonContentType,
        headers: const {'x-platform': 'mobile'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );

    // Retries idempotent requests that failed for a reason worth retrying —
    // a sleeping server, a dropped mobile connection. Never retries a POST.
    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        onRetryScheduled: (attempt) {
          // Second attempt onwards means the server is slow rather than gone;
          // screens use this to say "Taking longer than usual…".
          if (attempt >= 1) onApiWaking?.call();
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: true,
          responseBody: true,
          error: true,
          compact: true,
        ),
      );
    }
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.headers['Authorization'] == null) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final status = error.response?.statusCode;
    final path = error.requestOptions.path;
    // A 401 from the auth endpoints themselves means bad credentials, not an
    // expired session — retrying them through the refresh path would loop.
    final isAuthCall =
        path.contains(ApiEndpoints.refresh) ||
        path.contains(ApiEndpoints.emailVerifyOtp) ||
        path.contains(ApiEndpoints.emailRequestOtp);
    final alreadyRetried = error.requestOptions.extra['__retried'] == true;

    if (status == 401 && !isAuthCall && !alreadyRetried) {
      // Several requests can expire together (e.g. opening Profile after the
      // 15-min access token lapsed). The backend rotates refresh tokens and
      // rejects a second use of the same one, so concurrent 401s must share a
      // single refresh — otherwise the loser clears the session the winner
      // just renewed and the user is signed out.
      final sentToken = error.requestOptions.headers['Authorization'];
      var newToken = await (_refreshing ??= _tryRefresh().whenComplete(
        () => _refreshing = null,
      ));
      if (newToken == null) {
        // This request may have expired just after another one already
        // finished refreshing; if the stored token has changed, use it.
        final stored = await _tokenStorage.readAccessToken();
        if (stored != null &&
            stored.isNotEmpty &&
            'Bearer $stored' != sentToken) {
          newToken = stored;
        }
      }
      if (newToken != null) {
        final req = error.requestOptions;
        req.headers['Authorization'] = 'Bearer $newToken';
        req.extra['__retried'] = true;
        try {
          final response = await dio.fetch<dynamic>(req);
          return handler.resolve(response);
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      }
      await _tokenStorage.clear();
      onSessionExpired?.call();
    }

    handler.next(error);
  }

  /// Refreshes tokens using a bare Dio (no interceptors) to avoid recursion.
  Future<String?> _tryRefresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final bare = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
      final resp = await bare.post<dynamic>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = resp.data;
      if (data is Map) {
        final access = data['accessToken']?.toString();
        final newRefresh = data['refreshToken']?.toString();
        if (access != null && newRefresh != null) {
          await _tokenStorage.saveTokens(
            accessToken: access,
            refreshToken: newRefresh,
          );
          return access;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
