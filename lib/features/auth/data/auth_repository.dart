import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/token_storage.dart';
import '../../cart/data/guest_cart_service.dart';
import '../domain/auth_models.dart';

/// All `/v1/auth/*` and profile-bootstrap calls.
///
/// Two ways to sign in, one identity (the email address): email + password,
/// or a one-time code mailed to the address. A code also verifies the address
/// at signup and authorises "Forgot password". There is no SMS path — the
/// mobile number is a delivery detail collected at signup. Tokens issued by the
/// backend are persisted to [TokenStorage]; the app signs in with the
/// backend's own JWT.
class AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepository(this._dio, this._tokenStorage);

  /// `POST /v1/auth/email/request-otp` → mails a code.
  ///
  /// [name] and [phone] are required when [purpose] is signup and rejected
  /// otherwise: capturing them up front means a verified code can create a
  /// complete account without a second profile-setup step.
  Future<Either<Failure, EmailOtpSession>> requestEmailOtp({
    required String email,
    required AuthPurpose purpose,
    String? name,
    String? phone,
    String? password,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.emailRequestOtp,
        data: {
          'email': email.trim().toLowerCase(),
          'purpose': purpose.wire,
          if (purpose == AuthPurpose.signup)
            'profile': {'name': name?.trim(), 'phone': phone?.trim()},
          // Held server-side (hashed) until the code is verified, then set on
          // the new account.
          if (purpose == AuthPurpose.signup && password != null)
            'password': password,
        },
      );
      return Right(EmailOtpSession.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/email/resend-otp` → issues a fresh code for the same
  /// session. The old code is not re-sent; only its hash was ever stored.
  Future<Either<Failure, EmailOtpSession>> resendEmailOtp({
    required String sessionId,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.emailResendOtp,
        data: {'sessionId': sessionId},
      );
      return Right(EmailOtpSession.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/email/verify-otp` → stores the access + refresh JWTs and
  /// returns the profile.
  Future<Either<Failure, AuthResult>> verifyEmailOtp({
    required String sessionId,
    required String email,
    required String otp,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.emailVerifyOtp,
        data: {
          'sessionId': sessionId,
          'email': email.trim().toLowerCase(),
          'otp': otp,
        },
      );
      return Right(await _openSession(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/login` → email + password sign-in.
  Future<Either<Failure, AuthResult>> loginWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.passwordLogin,
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      return Right(await _openSession(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/password/forgot` → mails a reset code. The returned
  /// session is resent through [resendEmailOtp] like any other code.
  Future<Either<Failure, EmailOtpSession>> requestPasswordReset({
    required String email,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.passwordForgot,
        data: {'email': email.trim().toLowerCase()},
      );
      return Right(EmailOtpSession.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/password/reset` → sets the new password and signs in.
  /// Every other device is signed out server-side.
  Future<Either<Failure, AuthResult>> resetPassword({
    required String sessionId,
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.passwordReset,
        data: {
          'sessionId': sessionId,
          'email': email.trim().toLowerCase(),
          'otp': otp,
          'newPassword': newPassword,
        },
      );
      return Right(await _openSession(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// Persists the JWT pair from a sign-in response and returns the profile.
  Future<AuthResult> _openSession(Map<String, dynamic> data) async {
    final tokens = data['tokens'] as Map<String, dynamic>;
    await _tokenStorage.saveTokens(
      accessToken: tokens['accessToken'].toString(),
      refreshToken: tokens['refreshToken'].toString(),
    );
    return AuthResult(
      user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
      isNewUser: data['isNewUser'] as bool? ?? false,
    );
  }

  /// `GET /v1/auth/me` → used on cold start to restore the session.
  Future<Either<Failure, AuthUser>> getMe() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.authMe);
      final data = resp.data as Map<String, dynamic>;
      return Right(AuthUser.fromJson(data['user'] as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `PUT /v1/users/me` → fills in the details signup doesn't ask for.
  /// Email is not settable here: it is the account identity.
  Future<Either<Failure, AuthUser>> completeProfile({
    required String name,
    String? phone,
    required String pincode,
  }) async {
    try {
      final resp = await _dio.put<dynamic>(
        ApiEndpoints.usersMe,
        data: {
          'name': name,
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          'pincode': pincode,
        },
      );
      final data = resp.data as Map<String, dynamic>;
      final user = (data['user'] ?? data) as Map<String, dynamic>;
      return Right(AuthUser.fromJson(user));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/logout` → best-effort revoke, then always clears local
  /// tokens. Also wipes the on-device guest cart so the next sign-in starts
  /// clean (Rule 9 of the guest-first spec).
  ///
  /// [pushToken] is this device's FCM token. Sending it detaches the phone
  /// from the account in the same authenticated call, so whoever signs in next
  /// never receives this account's pushes.
  Future<void> logout({String? pushToken}) async {
    try {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post<dynamic>(
          ApiEndpoints.logout,
          data: {
            'refreshToken': refreshToken,
            if (pushToken != null && pushToken.isNotEmpty)
              'pushToken': pushToken,
          },
        );
      }
    } catch (_) {
      // logout is idempotent — ignore network/credential errors
    } finally {
      await _tokenStorage.clear();
      await GuestCartService().clear();
    }
  }

  Future<bool> hasSession() => _tokenStorage.hasSession();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioProvider),
    ref.watch(tokenStorageProvider),
  );
});
