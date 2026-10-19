/// The shop's real contact details, and the account-deletion web resource.
///
/// These are compile-time constants rather than values read from
/// `GET /v1/config`, deliberately. The config endpoint serves whatever is in
/// the `AppConfig` document, and a stored document written before the real
/// number was known still carries the old placeholder — a schema default only
/// applies to a document that does not exist yet. A wrong support number is a
/// Play and Razorpay review risk, so the app does not depend on production
/// data being correct to show the right one.
///
/// If these ever need to change without an app update, move them behind
/// `appConfigProvider` *and* fix the stored document at the same time.
class SupportContact {
  SupportContact._();

  /// E.164, for `tel:` and `wa.me` links.
  static const String phoneE164 = '+919601313952';

  /// Grouped for display. Same number as [phoneE164].
  static const String phoneDisplay = '+91 96013 13952';

  /// Mailbox that is actually read — privacy and deletion requests arrive here
  /// (matches `carnet_mmm_site/site.config.ts` → `email` / `privacyEmail`).
  static const String email = 'husenistationery87@gmail.com';

  static const String hours = 'Mon – Sat · 10 AM – 9 PM';

  /// `wa.me` wants the number without `+` or spaces.
  static String get whatsAppUrl =>
      'https://wa.me/${phoneE164.replaceAll(RegExp(r'[^0-9]'), '')}';

  static String get telUrl => 'tel:$phoneE164';

  static String mailtoUrl({String? subject}) =>
      'mailto:$email${subject == null ? '' : '?subject=${Uri.encodeComponent(subject)}'}';

  /// Google Play requires an in-app path to account deletion for any app that
  /// lets users create an account. A link to this page satisfies it; the page
  /// itself is the "web link resource" the policy also requires.
  /// See carnet_mmm_site/app/delete-account/page.tsx.
  static const String deleteAccountUrl =
      'https://carnet-mmm-marketing.vercel.app/delete-account';

  /// Shop location, for the About screen's "Get Directions".
  static const String directionsUrl =
      'https://maps.google.com/?q=Huseni+Stationery+%26+Paper+Mart%2C+Pinjarwad+M.G.+Road%2C+Godhra+389001';
}
