import 'package:dio/dio.dart';

/// Typed failures surfaced to the presentation layer. Repositories return
/// `Either<Failure, T>` so screens can render a precise loading / error state.
sealed class Failure {
  final String message;
  final String? code;
  const Failure(this.message, {this.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    String message = 'No internet connection. Check your network and try again.',
  ]) : super(message, code: 'NETWORK');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    String message = 'The request timed out. Please try again.',
  ]) : super(message, code: 'TIMEOUT');
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    String message = 'Your session has expired. Please sign in again.',
  ]) : super(message, code: 'UNAUTHORIZED');
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([
    String message = 'Too many attempts. Please wait a moment and try again.',
  ]) : super(message, code: 'RATE_LIMITED');
}

class ServerFailure extends Failure {
  final String? field;
  const ServerFailure(super.message, {super.code, this.field});
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    String message = 'Something went wrong. Please try again.',
  ]) : super(message);
}

/// Maps a thrown error (usually a [DioException]) into a [Failure], reading the
/// backend's mobile error envelope: `{ error: { code, message, field } }`.
Failure mapError(Object error) {
  if (error is! DioException) return const UnknownFailure();

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutFailure();
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    default:
      break;
  }

  final status = error.response?.statusCode;
  final data = error.response?.data;

  String? code;
  String? message;
  String? field;
  if (data is Map) {
    final err = data['error'];
    if (err is Map) {
      code = err['code']?.toString();
      message = err['message']?.toString();
      field = err['field']?.toString();
    }
  }

  if (status == 401) {
    return UnauthorizedFailure(
      message ?? 'Your session has expired. Please sign in again.',
    );
  }
  if (status == 429) {
    return RateLimitFailure(
      message ?? 'Too many attempts. Please wait a moment and try again.',
    );
  }
  if (message != null && message.isNotEmpty) {
    return ServerFailure(message, code: code, field: field);
  }
  return const UnknownFailure();
}
