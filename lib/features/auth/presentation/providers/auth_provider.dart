import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/storage/app_prefs.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_models.dart';

/// Auth lifecycle the rest of the app reads via [AuthState].
///
/// * [unknown]   – cold-start, bootstrap still running. Treat as loading.
/// * [guest]     – no valid session. The app remains usable for browsing,
///                 wishlist and local cart; protected screens trigger the
///                 auth-intercept bottom sheet.
/// * [authenticated] – JWT in secure storage and a server-validated profile.
enum AuthStatus { unknown, guest, authenticated }

class AuthState {
  final AuthStatus status;
  final AuthUser? user;

  /// The email address currently being verified.
  final String? email;

  /// Session id returned by request-otp; required by verify-otp.
  final String? sessionId;

  /// Whether the in-flight verification is a signup or a sign-in.
  final AuthPurpose purpose;

  /// Seconds the current OTP remains valid.
  final int otpExpiresIn;

  /// Seconds before "resend" becomes available again.
  final int resendAfter;

  /// Masked address to show on the OTP screen, e.g. `vag***@gmail.com`.
  final String? maskedEmail;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.email,
    this.sessionId,
    this.purpose = AuthPurpose.login,
    this.otpExpiresIn = 600,
    this.resendAfter = 60,
    this.maskedEmail,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => status == AuthStatus.guest;
  bool get isLoading => status == AuthStatus.unknown;
  bool get isProfileComplete => user?.isProfileComplete ?? false;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? email,
    String? sessionId,
    AuthPurpose? purpose,
    int? otpExpiresIn,
    int? resendAfter,
    String? maskedEmail,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        email: email ?? this.email,
        sessionId: sessionId ?? this.sessionId,
        purpose: purpose ?? this.purpose,
        otpExpiresIn: otpExpiresIn ?? this.otpExpiresIn,
        resendAfter: resendAfter ?? this.resendAfter,
        maskedEmail: maskedEmail ?? this.maskedEmail,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() => const AuthState();

  /// Cold-start session restore: if a token exists, fetch the profile; any
  /// failure (incl. an expired/cleared session) lands on guest.
  Future<void> bootstrap() async {
    if (!await _repo.hasSession()) {
      state = state.copyWith(status: AuthStatus.guest);
      return;
    }
    final res = await _repo.getMe();
    res.fold(
      (_) => state = state.copyWith(status: AuthStatus.guest),
      (user) => state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        email: user.email,
      ),
    );
  }

  /// Sends a code and, on success, stores the session for verification.
  Future<Either<Failure, EmailOtpSession>> requestOtp({
    required String email,
    required AuthPurpose purpose,
    String? name,
    String? phone,
  }) async {
    state = state.copyWith(email: email, purpose: purpose);
    final res = await _repo.requestEmailOtp(
      email: email,
      purpose: purpose,
      name: name,
      phone: phone,
    );
    res.fold(
      (_) {},
      (s) => state = state.copyWith(
        sessionId: s.sessionId,
        otpExpiresIn: s.expiresIn,
        resendAfter: s.resendAfter,
        maskedEmail: s.maskedEmail,
        purpose: s.purpose,
      ),
    );
    return res;
  }

  Future<Either<Failure, EmailOtpSession>> resendOtp() async {
    final sessionId = state.sessionId;
    if (sessionId == null) {
      return Left(
        const UnknownFailure('Your verification session expired. Please start again.'),
      );
    }
    final res = await _repo.resendEmailOtp(sessionId: sessionId);
    res.fold(
      (_) {},
      (s) => state = state.copyWith(
        otpExpiresIn: s.expiresIn,
        resendAfter: s.resendAfter,
      ),
    );
    return res;
  }

  /// Verifies the code against the stored session.
  Future<Either<Failure, AuthResult>> verifyOtp({required String otp}) async {
    final email = state.email;
    final sessionId = state.sessionId;
    if (email == null || sessionId == null) {
      return Left(
        const UnknownFailure('Your verification session expired. Please request a new code.'),
      );
    }
    final res = await _repo.verifyEmailOtp(
      sessionId: sessionId,
      email: email,
      otp: otp,
    );
    res.fold(
      (_) {},
      (r) => state = state.copyWith(
        status: AuthStatus.authenticated,
        user: r.user,
      ),
    );
    return res;
  }

  Future<Either<Failure, AuthUser>> completeProfile({
    required String name,
    String? phone,
    required String pincode,
  }) async {
    final res = await _repo.completeProfile(
      name: name,
      phone: phone,
      pincode: pincode,
    );
    res.fold(
      (_) {},
      (user) => state = state.copyWith(status: AuthStatus.authenticated, user: user),
    );
    return res;
  }

  Future<void> signOut() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.guest);
  }

  /// Called by the Dio client when a refresh fails irrecoverably.
  void onSessionExpired() => state = const AuthState(status: AuthStatus.guest);
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class OnboardingState {
  final bool isCompleted;
  const OnboardingState({this.isCompleted = false});
}

/// Onboarding completion is persisted in Hive (`AppPrefs.hasSeenOnboarding`) so
/// that subsequent launches skip the carousel and go straight to home.
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() =>
      OnboardingState(isCompleted: AppPrefs.hasSeenOnboarding);

  Future<void> complete() async {
    await AppPrefs.markOnboardingSeen();
    state = const OnboardingState(isCompleted: true);
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(OnboardingNotifier.new);
