/// Result of `POST /v1/auth/send-otp`. The backend returns a Twilio Verify
/// session id that MUST be sent back with the OTP on verification.
class OtpSession {
  final String sessionId;
  final int expiresIn;
  final String channel;
  final String? maskedPhone;

  const OtpSession({
    required this.sessionId,
    required this.expiresIn,
    required this.channel,
    this.maskedPhone,
  });

  factory OtpSession.fromJson(Map<String, dynamic> json) => OtpSession(
        sessionId: json['sessionId'].toString(),
        expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 300,
        channel: json['channel']?.toString() ?? 'sms',
        maskedPhone: json['maskedPhone']?.toString(),
      );
}

/// The authenticated user's public profile (`toPublicProfile` on the backend).
/// Note: there is no `is_new_user` flag — `isProfileComplete` drives routing.
class AuthUser {
  final String id;
  final String? name;
  final String? email;
  final String phone;
  final bool phoneVerified;
  final bool isProfileComplete;
  final String? pincode;
  final String? city;
  final String? state;
  final String? avatarUrl;

  const AuthUser({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.phoneVerified = false,
    this.isProfileComplete = false,
    this.pincode,
    this.city,
    this.state,
    this.avatarUrl,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'].toString(),
        name: json['name']?.toString(),
        email: json['email']?.toString(),
        phone: json['phone']?.toString() ?? '',
        phoneVerified: json['phoneVerified'] as bool? ?? false,
        isProfileComplete: json['isProfileComplete'] as bool? ?? false,
        pincode: json['pincode']?.toString(),
        city: json['city']?.toString(),
        state: json['state']?.toString(),
        avatarUrl: json['avatarUrl']?.toString(),
      );
}
