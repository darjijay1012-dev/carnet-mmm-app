/// Which flow an OTP belongs to. Sent to the backend on request-otp so it can
/// reject a signup on an address that already exists, and a login on one that
/// doesn't, before the customer waits on an email that was never going to help.
/// [reset] codes come from "Forgot password" and can only replace a password.
enum AuthPurpose { login, signup, reset }

extension AuthPurposeWire on AuthPurpose {
  String get wire => switch (this) {
    AuthPurpose.signup => 'signup',
    AuthPurpose.reset => 'reset',
    AuthPurpose.login => 'login',
  };

  static AuthPurpose parse(String? raw) => switch (raw) {
    'signup' => AuthPurpose.signup,
    'reset' => AuthPurpose.reset,
    _ => AuthPurpose.login,
  };
}

/// Result of `POST /v1/auth/email/request-otp`.
///
/// [sessionId] identifies the verification server-side and must be sent back
/// with the code. Unlike the old phone flow's opaque compatibility token, this
/// one is load-bearing: a code is only valid against the session that issued it.
class EmailOtpSession {
  final String sessionId;
  final int expiresIn;
  final String maskedEmail;

  /// Seconds before "resend" is allowed again.
  final int resendAfter;
  final AuthPurpose purpose;

  const EmailOtpSession({
    required this.sessionId,
    required this.expiresIn,
    required this.maskedEmail,
    required this.resendAfter,
    required this.purpose,
  });

  factory EmailOtpSession.fromJson(Map<String, dynamic> json) =>
      EmailOtpSession(
        sessionId: json['sessionId'].toString(),
        expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 600,
        maskedEmail: json['maskedEmail']?.toString() ?? '',
        resendAfter: (json['resendAfter'] as num?)?.toInt() ?? 60,
        purpose: AuthPurposeWire.parse(json['purpose']?.toString()),
      );
}

/// The authenticated user's public profile (`toPublicProfile` on the backend).
///
/// [email] is the account identity and is always present. [phone] is a contact
/// and delivery detail collected at signup — it is nullable because it is no
/// longer what identifies the account.
class AuthUser {
  final String id;
  final String email;
  final bool emailVerified;
  final String? name;
  final String? phone;
  final bool isProfileComplete;

  /// Whether the account can sign in with a password. Accounts created before
  /// passwords existed sign in by email code until they set one.
  final bool hasPassword;
  final String? pincode;
  final String? city;
  final String? state;
  final String? avatarUrl;

  const AuthUser({
    required this.id,
    required this.email,
    this.emailVerified = false,
    this.name,
    this.phone,
    this.isProfileComplete = false,
    this.hasPassword = false,
    this.pincode,
    this.city,
    this.state,
    this.avatarUrl,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'].toString(),
    email: json['email']?.toString() ?? '',
    emailVerified: json['emailVerified'] as bool? ?? false,
    name: json['name']?.toString(),
    phone: json['phone']?.toString(),
    isProfileComplete: json['isProfileComplete'] as bool? ?? false,
    hasPassword: json['hasPassword'] as bool? ?? false,
    pincode: json['pincode']?.toString(),
    city: json['city']?.toString(),
    state: json['state']?.toString(),
    avatarUrl: json['avatarUrl']?.toString(),
  );
}

/// Result of a successful sign-in (`verify-otp`, password login or password
/// reset). [isNewUser] tells the caller whether an account was just created,
/// so the app can show a welcome rather than a "welcome back".
class AuthResult {
  final AuthUser user;
  final bool isNewUser;
  const AuthResult({required this.user, required this.isNewUser});
}
