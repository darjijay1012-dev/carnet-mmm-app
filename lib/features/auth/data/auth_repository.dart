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
/// Authentication is an email OTP and nothing else — no password, no SMS. The
/// mobile number is collected on the signup form as a delivery detail and is
/// never used to prove identity. Tokens issued by the backend are persisted to
/// [TokenStorage]; the app signs in with the backend's own JWT.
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
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.emailRequestOtp,
        data: {
          'email': email.trim().toLowerCase(),
          'purpose': purpose.wire,
          if (purpose == AuthPurpose.signup)
            'profile': {'name': name?.trim(), 'phone': phone?.trim()},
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
      final data = resp.data as Map<String, dynamic>;
      final tokens = data['tokens'] as Map<String, dynamic>;
      await _tokenStorage.saveTokens(
        accessToken: tokens['accessToken'].toString(),
        refreshToken: tokens['refreshToken'].toString(),
      );
      return Right(
        AuthResult(
          user: AuthUser.fromJson(data['user'] as Map<String, dynamic>),
          isNewUser: data['isNewUser'] as bool? ?? false,
        ),
      );
    } catch (e) {
      return Left(mapError(e));
    }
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
  Future<void> logout() async {
    try {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _dio.post<dynamic>(
          ApiEndpoints.logout,
          data: {'refreshToken': refreshToken},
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
