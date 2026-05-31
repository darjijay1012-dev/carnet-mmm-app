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

  /// The E.164 phone currently being verified (e.g. `+919876543210`).
  final String? phone;

  /// Twilio Verify session id returned by send-otp; required by verify-otp.
  final String? sessionId;

  /// Seconds the current OTP remains valid (from send-otp).
  final int otpExpiresIn;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.phone,
    this.sessionId,
    this.otpExpiresIn = 300,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => status == AuthStatus.guest;
  bool get isLoading => status == AuthStatus.unknown;
  bool get isProfileComplete => user?.isProfileComplete ?? false;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? phone,
    String? sessionId,
    int? otpExpiresIn,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        phone: phone ?? this.phone,
        sessionId: sessionId ?? this.sessionId,
        otpExpiresIn: otpExpiresIn ?? this.otpExpiresIn,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() => const AuthState();

  /// Cold-start session restore: if a token exists, fetch the profile; any
  /// failure (incl. an expired/cleared session) lands on unauthenticated.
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
        phone: user.phone,
      ),
    );
  }

  void setPhone(String phone) => state = state.copyWith(phone: phone);

  /// Sends an OTP and, on success, stores the session id for verification.
  Future<Either<Failure, OtpSession>> sendOtp({required String phone}) async {
    state = state.copyWith(phone: phone);
    final res = await _repo.sendOtp(phone: phone);
    res.fold(
      (_) {},
      (session) => state = state.copyWith(
        sessionId: session.sessionId,
        otpExpiresIn: session.expiresIn,
      ),
    );
    return res;
  }

  /// Verifies the code with the stored phone + session id.
  Future<Either<Failure, AuthUser>> verifyOtp({required String otp}) async {
    final phone = state.phone;
    final sessionId = state.sessionId;
    if (phone == null || sessionId == null) {
      return Left(
        const UnknownFailure('Your OTP session expired. Please request a new code.'),
      );
    }
    final res = await _repo.verifyOtp(phone: phone, otp: otp, sessionId: sessionId);
    res.fold(
      (_) {},
      (user) => state = state.copyWith(status: AuthStatus.authenticated, user: user),
    );
    return res;
  }

  Future<Either<Failure, AuthUser>> completeProfile({
    required String name,
    String? email,
    required String pincode,
  }) async {
    final res = await _repo.completeProfile(name: name, email: email, pincode: pincode);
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
  void onSessionExpired() =>
      state = const AuthState(status: AuthStatus.guest);
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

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
        OnboardingNotifier.new);
