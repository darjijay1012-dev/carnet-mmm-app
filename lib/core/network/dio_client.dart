import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../storage/token_storage.dart';
import 'api_endpoints.dart';

/// Builds the app's [Dio] instance with:
///  - a Bearer-token request interceptor (token read from [TokenStorage]),
///  - a 401 handler that transparently refreshes the JWT once and retries,
///  - pretty logging in debug builds only.
class DioClient {
  final TokenStorage _tokenStorage;

  /// Called when refresh fails / no refresh token exists, so the app can drop
  /// to the unauthenticated state and route back to login.
  final void Function()? onSessionExpired;

  late final Dio dio;

  DioClient({required TokenStorage tokenStorage, this.onSessionExpired})
    : _tokenStorage = tokenStorage {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        contentType: Headers.jsonContentType,
        headers: const {'x-platform': 'mobile'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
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
        path.contains(ApiEndpoints.emailRequestOtp) ||
        path.contains(ApiEndpoints.passwordLogin) ||
        path.contains(ApiEndpoints.passwordForgot) ||
        path.contains(ApiEndpoints.passwordReset);
    final alreadyRetried = error.requestOptions.extra['__retried'] == true;

    if (status == 401 && !isAuthCall && !alreadyRetried) {
      final newToken = await _tryRefresh();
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
