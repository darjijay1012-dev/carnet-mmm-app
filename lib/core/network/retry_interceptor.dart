import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';

/// Retries requests that failed for reasons worth retrying.
///
/// Two things this is for:
///  - Render's free tier sleeps. The first request after that either times out
///    or 502s while the instance boots, and a single retry a few seconds later
///    usually succeeds. Without this the customer sees an error for a server
///    that is simply waking up.
///  - Mobile networks drop a request mid-handover. Retrying once is almost
///    always right.
///
/// Deliberately conservative about *what* it retries: only idempotent methods,
/// only transport failures and the gateway family. A failed POST is never
/// retried — placing the same order twice is far worse than showing an error.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxAttempts = 3,
    this.onRetryScheduled,
  });

  final Dio dio;
  final int maxAttempts;

  /// Called with the attempt number when a retry is about to be waited out, so
  /// the UI can say "waking things up" instead of showing a dead spinner.
  final void Function(int attempt)? onRetryScheduled;

  static const _attemptKey = 'retry_attempt';

  static const _idempotent = {'GET', 'HEAD', 'OPTIONS'};

  bool _worthRetrying(DioException e) {
    final method = (e.requestOptions.method).toUpperCase();
    if (!_idempotent.contains(method)) return false;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        // 502/503/504 are what a cold or restarting instance answers.
        final code = e.response?.statusCode ?? 0;
        return code == 502 || code == 503 || code == 504;
      default:
        return false;
    }
  }

  /// Exponential backoff with jitter: 1s, 2s, 4s (±25%). The jitter matters
  /// because the app fires several requests at once on launch, and without it
  /// they would all retry in lockstep and hit the waking server together.
  Duration _delayFor(int attempt) {
    final base = 1000 * math.pow(2, attempt - 1).toInt();
    final jitter = (base * 0.25).round();
    final offset = math.Random().nextInt(jitter * 2 + 1) - jitter;
    return Duration(milliseconds: base + offset);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[_attemptKey] as int?) ?? 0;

    if (attempt >= maxAttempts - 1 || !_worthRetrying(err)) {
      return handler.next(err);
    }

    final next = attempt + 1;
    onRetryScheduled?.call(next);
    await Future<void>.delayed(_delayFor(next));

    final options = err.requestOptions;
    options.extra = {...options.extra, _attemptKey: next};

    try {
      final response = await dio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }
}
