import 'package:flutter/widgets.dart';

/// Shared field validation for every auth surface — the login screen, the
/// signup screen and the guest intercept sheet all run the same rules, so a
/// customer can't be told their email is fine in one place and invalid in
/// another.
class AuthValidators {
  AuthValidators._();

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email address';
    if (!_email.hasMatch(v)) return 'That doesn\'t look like a valid email';
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your name';
    if (v.length < 2) return 'Name is too short';
    if (v.length > 60) return 'Name is too long';
    return null;
  }

  /// Indian mobile number, entered as 10 digits and sent as E.164.
  /// The backend still validates E.164 — the number is a delivery detail now,
  /// but it must stay unique and dialable.
  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter your mobile number';
    if (digits.length != 10) return 'Enter a 10-digit mobile number';
    if (!RegExp(r'^[6-9]').hasMatch(digits)) {
      return 'Indian mobile numbers start with 6-9';
    }
    return null;
  }

  /// New-password rule. Kept identical to the backend's `password` schema
  /// (auth.validation.js) so the form never accepts what the server rejects.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Choose a password';
    if (v.length < 8) return 'Use at least 8 characters';
    if (v.length > 128) return 'Password is too long';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Include at least one letter';
    if (!RegExp(r'\d').hasMatch(v)) return 'Include at least one number';
    return null;
  }

  /// Sign-in only checks presence: an account created under an older rule
  /// must still be able to sign in.
  static String? password(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password';
    return null;
  }

  static String? Function(String?) confirmPassword(
    TextEditingController original,
  ) => (value) {
    if ((value ?? '').isEmpty) return 'Re-enter your password';
    if (value != original.text) return 'Passwords don\'t match';
    return null;
  };

  /// `9876543210` → `+919876543210`
  static String toE164(String raw, {String countryCode = '+91'}) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    return '$countryCode$digits';
  }
}
