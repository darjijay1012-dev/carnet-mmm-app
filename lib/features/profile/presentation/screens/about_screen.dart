import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class _LegalDoc {
  final String title;
  final List<String> paragraphs;
  const _LegalDoc(this.title, this.paragraphs);
}

const _legalRowTitles = [
  'Terms of Service',
  'Privacy Policy',
  'Refund & Cancellation',
  'Open Source Licenses',
];

const _legalDocs = [
  _LegalDoc('Terms of Service', [
    'By creating an account or placing an order on Carnet, you agree to these terms. Carnet MMM (Godhra, Gujarat) sells stationery, art, and office supplies for personal and bulk use. Prices, offers, and product availability are subject to change without prior notice, and we reserve the right to cancel any order in case of pricing errors, stock unavailability, or suspected fraud.',
    'You are responsible for providing accurate shipping and contact details at checkout. Orders are confirmed only after successful online payment or, for eligible pincodes, after a Cash on Delivery order is placed. Continued use of the app after any update to these terms constitutes acceptance of the revised terms.',
  ]),
  _LegalDoc('Privacy Policy', [
    'We collect the information you provide directly — your name, phone number, email, and delivery addresses — to process orders, verify your identity via OTP, and communicate order updates. Payment details are handled securely by our payment partner and are never stored on our servers.',
    'We do not sell your personal data to third parties. Your information is used only to fulfil orders, improve our catalogue and recommendations, and send you order-related or promotional notifications, which you can opt out of at any time from your profile settings.',
  ]),
  _LegalDoc('Refund & Cancellation', [
    'Orders can be cancelled free of charge before they are shipped. Once an order is out for delivery, cancellation is no longer possible — you may instead request a return after delivery for eligible items.',
    'Most products are eligible for return within 7 days of delivery if unused and in original packaging, except items marked non-returnable (e.g. customised or hygiene-sensitive products). Approved refunds are credited to the original payment method within 5–7 business days, or adjusted against your next Cash on Delivery order.',
  ]),
];

/// Hands [url] to the system (dialler, maps, browser) and says so plainly when
/// nothing on the device can take it, rather than failing silently.
Future<void> _openUrl(
  BuildContext context,
  String url, {
  required String failureMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
  }
}

/// Installed version (was a hardcoded "v1.0.0" on every release).
final Future<String> _appVersion = PackageInfo.fromPlatform()
    .then((i) => 'v${i.version}', onError: (_) => '');

void _openLegalRow(BuildContext context, int index) async {
  if (index == _legalRowTitles.length - 1) {
    final version = await _appVersion;
    if (!context.mounted) return;
    showLicensePage(
      context: context,
      applicationName: 'Carnet',
      applicationVersion: version,
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _LegalDetailScreen(doc: _legalDocs[index]),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('About Carnet', style: AppTextStyles.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xxl,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'H',
                    style: AppTextStyles.displayXl.copyWith(
                      fontSize: 38,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Carnet',
                  style: AppTextStyles.titleLg.copyWith(
                    color: AppColors.textOnPrimary,
                    fontSize: 20,
                  ),
                ),
                Text(
                  'Your Stationery, Delivered Smart.',
                  style: AppTextStyles.bodyMd.copyWith(
                    fontSize: 12,
                    color: AppColors.textOnPrimary.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.textOnPrimary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: FutureBuilder<String>(
                    future: _appVersion,
                    builder: (_, snap) => Text(
                      snap.data ?? '',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STORE',
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Carnet MMM',
                  style: AppTextStyles.titleMd.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                  icon: Icons.location_on_outlined,
                  text:
                      'Pinjarwad M.G. Road, Near M.A. Art,\nLimdi Falia Nichawas Bazar,\nGodhra – 389001, Gujarat',
                ),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                  icon: Icons.phone_outlined,
                  text: SupportContact.phoneDisplay,
                  onTap: () => _openUrl(
                    context,
                    SupportContact.telUrl,
                    failureMessage: 'No dialler on this device.',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _IconLine(
                  icon: Icons.calendar_today_outlined,
                  text: SupportContact.hours,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const Key('about_get_directions_btn'),
                  label: 'Get Directions',
                  variant: AppButtonVariant.secondary,
                  leadingIcon: const Icon(Icons.location_on_outlined),
                  onTap: () => _openUrl(
                    context,
                    SupportContact.directionsUrl,
                    failureMessage: "Couldn't open Maps.",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var li = 0; li < _legalRowTitles.length; li++) ...[
                  InkWell(
                    key: Key('about_legal_${li}_row'),
                    onTap: () => _openLegalRow(context, li),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md + 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _legalRowTitles[li],
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (li < 3)
                    const Divider(
                      color: Color(0xFFEFEEEA),
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              'Made with care in Godhra · © 2026 Carnet',
              style: AppTextStyles.bodySm.copyWith(fontSize: 11),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _LegalDetailScreen extends StatelessWidget {
  final _LegalDoc doc;
  const _LegalDetailScreen({required this.doc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text(doc.title, style: AppTextStyles.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          for (final p in doc.paragraphs) ...[
            Text(
              p,
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5, height: 1.6),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  final IconData icon;
  final String text;

  /// When set, the line becomes tappable and the text is tinted to say so.
  final VoidCallback? onTap;

  const _IconLine({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMd.copyWith(
              fontSize: 13,
              height: 1.5,
              color: onTap == null ? null : AppColors.primary,
              fontWeight: onTap == null ? null : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
