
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

  /// `9876543210` → `+919876543210`
  static String toE164(String raw, {String countryCode = '+91'}) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    return '$countryCode$digits';
  }
}
