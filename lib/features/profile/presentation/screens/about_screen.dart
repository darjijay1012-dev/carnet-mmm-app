import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/carnet_wordmark.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/reveal.dart';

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
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(title: 'About Carnet'),
      body: RevealScope(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            bottomPad + AppSpacing.xxl,
          ),
          children: [
            const Reveal(child: _BrandBlock()),
            const SizedBox(height: AppSpacing.xxxl),
            Reveal(
              index: 1,
              child: HhListGroup(
                header: 'Store',
                children: [
                  const HhListRow(
                    icon: Icons.storefront_outlined,
                    title: 'Carnet MMM',
                    subtitle: 'Pinjarwad M.G. Road, Near M.A. Art, '
                        'Limdi Falia Nichawas Bazar, Godhra – 389001, Gujarat',
                  ),
                  const HhListRow(
                    icon: Icons.schedule_rounded,
                    caption: 'Open',
                    title: SupportContact.hours,
                  ),
                  HhListRow(
                    key: const Key('about_get_directions_btn'),
                    icon: Icons.directions_outlined,
                    iconColor: AppColors.accentDark,
                    iconTint: AppColors.accentSurface,
                    title: 'Get directions',
                    subtitle: 'Open the store in Maps',
                    onTap: () => _openUrl(
                      context,
                      SupportContact.directionsUrl,
                      failureMessage: "Couldn't open Maps.",
                    ),
                  ),
                  HhListRow(
                    icon: Icons.phone_outlined,
                    iconColor: AppColors.accentDark,
                    iconTint: AppColors.accentSurface,
                    caption: 'Call the store',
                    title: SupportContact.phoneDisplay,
                    onTap: () => _openUrl(
                      context,
                      SupportContact.telUrl,
                      failureMessage: 'No dialler on this device.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Reveal(
              index: 2,
              child: HhListGroup(
                header: 'Legal',
                children: [
                  for (var li = 0; li < _legalRowTitles.length; li++)
                    HhListRow(
                      key: Key('about_legal_${li}_row'),
                      title: _legalRowTitles[li],
                      onTap: () => _openLegalRow(context, li),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Made with care in Godhra · © 2026 Carnet',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm,
            ),
          ],
        ),
      ),
    );
  }
}

/// The wordmark, the line under it and the installed version.
class _BrandBlock extends StatelessWidget {
  const _BrandBlock();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        children: [
          const CarnetWordmark(size: 40, color: AppColors.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your stationery, delivered smart.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: AppSpacing.md),
          FutureBuilder<String>(
            future: _appVersion,
            builder: (_, snap) {
              final v = snap.data ?? '';
              if (v.isEmpty) return const SizedBox(height: 24);
              return Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                alignment: Alignment.center,
                child: Text(
                  v,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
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
      appBar: HhAppBar(title: doc.title),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          MediaQuery.paddingOf(context).bottom + AppSpacing.xxl,
        ),
        children: [
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CARNET MMM', style: AppTextStyles.eyebrow),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < doc.paragraphs.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  Text(
                    doc.paragraphs[i],
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 14,
                      height: 1.65,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
