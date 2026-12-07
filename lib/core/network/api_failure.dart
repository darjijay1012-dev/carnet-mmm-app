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
    String message =
        'No internet connection. Check your network and try again.',
  ]) : super(message, code: 'NETWORK');
}

class TimeoutFailure extends Failure {
  /// True when no connection to the server was ever made (connect timeout).
  /// False when we were connected and the server was slow to answer — a
  /// server problem, not the customer's network.
  final bool beforeConnect;

  const TimeoutFailure([
    String message = 'The request timed out. Please try again.',
    this.beforeConnect = false,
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

/// True when the failure means the device could not reach us at all, as
/// opposed to the server answering with a problem. Screens use it to choose
/// between the offline state and a generic retry state.
///
/// A receive/send timeout is *not* connectivity: the connection was made and
/// the server was slow. Counting it as offline is what told customers
/// "You're offline" while their internet was fine and the server was busy.
bool isConnectivityFailure(Failure f) =>
    f is NetworkFailure || (f is TimeoutFailure && f.beforeConnect);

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
      return const TimeoutFailure(
        'Could not reach the server. Check your connection and try again.',
        true,
      );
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

  // Codes the UI branches on rather than just displaying. Keep the message the
  // server sent — it carries specifics the client can't reconstruct (which
  // limit was breached, when a lockout lifts) — but preserve the code so the
  // screen can react: switch to signup, re-fetch config, start a cooldown.
  const actionable = {
    'ACCOUNT_NOT_FOUND',
    'EMAIL_IN_USE',
    'PHONE_IN_USE',
    'OTP_COOLDOWN',
    'MAX_ATTEMPTS_EXCEEDED',
    'INVALID_OTP',
    'MAIL_SEND_FAILED',
    'COD_UNAVAILABLE',
    'ONLINE_PAYMENT_UNAVAILABLE',
    // Password sign-in: a wrong password is a 401 but NOT an expired
    // session, so it must keep its code instead of becoming
    // UnauthorizedFailure("Your session has expired").
    'INVALID_CREDENTIALS',
    'PASSWORD_NOT_SET',
    'ACCOUNT_BLOCKED',
  };
  if (code != null && actionable.contains(code)) {
    return ServerFailure(
      message ?? _fallbackFor(code),
      code: code,
      field: field,
    );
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
  // A 5xx body is written for operators, not customers — it can carry stack
  // frames or driver text. Never show it; say something true and useful.
  if (status != null && status >= 500) {
    return ServerFailure(
      "We're having trouble reaching the store. Please try again in a moment.",
      code: code ?? 'SERVER_ERROR',
    );
  }
  if (message != null && message.isNotEmpty) {
    return ServerFailure(message, code: code, field: field);
  }
  return const UnknownFailure();
}

String _fallbackFor(String code) => switch (code) {
  'ACCOUNT_NOT_FOUND' =>
    'No account found for this email. Create one to continue.',
  'EMAIL_IN_USE' => 'This email already has an account. Sign in instead.',
  'PHONE_IN_USE' => 'This mobile number is already linked to another account.',
  'OTP_COOLDOWN' => 'Please wait a moment before requesting another code.',
  'MAX_ATTEMPTS_EXCEEDED' => 'Too many wrong codes. Please try again later.',
  'INVALID_OTP' => 'That code is incorrect or has expired.',
  'MAIL_SEND_FAILED' => "We couldn't send the email. Please try again shortly.",
  'COD_UNAVAILABLE' => 'Cash on Delivery is not available for this order.',
  'ONLINE_PAYMENT_UNAVAILABLE' => 'Online payment is unavailable right now.',
  'INVALID_CREDENTIALS' => 'Incorrect email or password.',
  'PASSWORD_NOT_SET' =>
    'This account signs in with an email code. Use a code, or set a password with Forgot password.',
  'ACCOUNT_BLOCKED' => 'This account has been suspended.',
  _ => 'Something went wrong. Please try again.',
};
