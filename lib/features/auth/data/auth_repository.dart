import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/token_storage.dart';
import '../../cart/data/guest_cart_service.dart';
import '../domain/auth_models.dart';

/// All `/v1/auth/*` and profile-bootstrap calls. Tokens issued by the backend
/// are persisted to [TokenStorage]; the app signs in with the backend's own JWT
/// (no Firebase custom token — the backend does not issue one).
class AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepository(this._dio, this._tokenStorage);

  /// `POST /v1/auth/send-otp` → triggers a Twilio Verify SMS.
  Future<Either<Failure, OtpSession>> sendOtp({required String phone}) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.sendOtp,
        data: {'phone': phone, 'intent': 'login'},
      );
      return Right(OtpSession.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/auth/verify-otp` → validates the code with Twilio, then stores
  /// the returned access + refresh JWTs and returns the user profile.
  Future<Either<Failure, AuthUser>> verifyOtp({
    required String phone,
    required String otp,
    required String sessionId,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'otp': otp, 'sessionId': sessionId},
      );
      final data = resp.data as Map<String, dynamic>;
      final tokens = data['tokens'] as Map<String, dynamic>;
      await _tokenStorage.saveTokens(
        accessToken: tokens['accessToken'].toString(),
        refreshToken: tokens['refreshToken'].toString(),
      );
      return Right(AuthUser.fromJson(data['user'] as Map<String, dynamic>));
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

  /// `PUT /v1/users/me` → completes profile setup (name, optional email,
  /// required pincode).
  Future<Either<Failure, AuthUser>> completeProfile({
    required String name,
    String? email,
    required String pincode,
  }) async {
    try {
      final resp = await _dio.put<dynamic>(
        ApiEndpoints.usersMe,
        data: {
          'name': name,
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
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
