import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/notifications/push_service.dart';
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

  /// Whether the in-flight code is for a signup, a sign-in or a password reset.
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
  }) => AuthState(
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
  ///
  /// [password] is only sent for signup: it is held server-side (hashed) and
  /// set on the account once the emailed code proves the address.
  Future<Either<Failure, EmailOtpSession>> requestOtp({
    required String email,
    required AuthPurpose purpose,
    String? name,
    String? phone,
    String? password,
  }) async {
    state = state.copyWith(email: email, purpose: purpose);
    final res = await _repo.requestEmailOtp(
      email: email,
      purpose: purpose,
      name: name,
      phone: phone,
      password: password,
    );
    res.fold((_) {}, _storeSession);
    return res;
  }

  void _storeSession(EmailOtpSession s) => state = state.copyWith(
    sessionId: s.sessionId,
    otpExpiresIn: s.expiresIn,
    resendAfter: s.resendAfter,
    maskedEmail: s.maskedEmail,
    purpose: s.purpose,
  );

  /// Email + password sign-in.
  Future<Either<Failure, AuthResult>> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final res = await _repo.loginWithPassword(email: email, password: password);
    res.fold((_) {}, _signedIn);
    return res;
  }

  /// "Forgot password" step 1: mails a reset code and remembers its session.
  Future<Either<Failure, EmailOtpSession>> requestPasswordReset({
    required String email,
  }) async {
    state = state.copyWith(email: email, purpose: AuthPurpose.reset);
    final res = await _repo.requestPasswordReset(email: email);
    res.fold((_) {}, _storeSession);
    return res;
  }

  /// "Forgot password" step 2: sets the new password and signs in.
  Future<Either<Failure, AuthResult>> resetPassword({
    required String otp,
    required String newPassword,
  }) async {
    final email = state.email;
    final sessionId = state.sessionId;
    if (email == null ||
        sessionId == null ||
        state.purpose != AuthPurpose.reset) {
      return Left(
        const UnknownFailure(
          'Your reset session expired. Please request a new code.',
        ),
      );
    }
    final res = await _repo.resetPassword(
      sessionId: sessionId,
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
    res.fold((_) {}, _signedIn);
    return res;
  }

  void _signedIn(AuthResult r) => state = AuthState(
    status: AuthStatus.authenticated,
    user: r.user,
    email: r.user.email,
  );

  Future<Either<Failure, EmailOtpSession>> resendOtp() async {
    final sessionId = state.sessionId;
    if (sessionId == null) {
      return Left(
        const UnknownFailure(
          'Your verification session expired. Please start again.',
        ),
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
        const UnknownFailure(
          'Your verification session expired. Please request a new code.',
        ),
      );
    }
    final res = await _repo.verifyEmailOtp(
      sessionId: sessionId,
      email: email,
      otp: otp,
    );
    res.fold((_) {}, _signedIn);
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
      (user) =>
          state = state.copyWith(status: AuthStatus.authenticated, user: user),
    );
    return res;
  }

  /// Signs out on this device. The push token is detached inside the same
  /// authenticated logout call — doing it afterwards (as the auth listener in
  /// app.dart used to) runs with the tokens already cleared, the request is
  /// rejected, and the phone keeps receiving the previous account's pushes.
  Future<void> signOut() async {
    final pushToken = await ref.read(pushServiceProvider).takeTokenForLogout();
    await _repo.logout(pushToken: pushToken);
    state = const AuthState(status: AuthStatus.guest);
  }

  /// Called by the Dio client when a refresh fails irrecoverably.
  void onSessionExpired() => state = const AuthState(status: AuthStatus.guest);
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// The signed-in account's id, or null for a guest or while booting.
///
/// Every provider that holds per-account data (orders, notifications,
/// addresses, wishlist, coupons, checkout) watches this, so signing out or
/// switching accounts rebuilds it from scratch. Without it those providers
/// kept the previous account's data in memory until the app was restarted.
final sessionUserIdProvider = Provider<String?>((ref) {
  return ref.watch(
    authProvider.select((s) => s.isAuthenticated ? s.user?.id : null),
  );
});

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
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );
