import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isProfileComplete;
  final String? phone;
  final String? name;

  const AuthState({
    this.isAuthenticated = false,
    this.isProfileComplete = false,
    this.phone,
    this.name,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isProfileComplete,
    String? phone,
    String? name,
  }) =>
      AuthState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        isProfileComplete: isProfileComplete ?? this.isProfileComplete,
        phone: phone ?? this.phone,
        name: name ?? this.name,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void setPhone(String phone) => state = state.copyWith(phone: phone);

  void verifyOtp() => state = state.copyWith(isAuthenticated: true);

  void completeProfile({required String name}) =>
      state = state.copyWith(isProfileComplete: true, name: name);

  void signOut() => state = const AuthState();
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class OnboardingState {
  final bool isCompleted;
  const OnboardingState({this.isCompleted = false});
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void complete() => state = const OnboardingState(isCompleted: true);
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
        OnboardingNotifier.new);
