import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

/// Blocking screen shown on start when the backend config has
/// `forceUpdate: true` and this build is older than `minSupportedVersion`.
/// There is deliberately no way past it except updating.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  static const _packageId = 'com.carnetmmm.app';

  Future<void> _openStore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Play Store app first, then the web listing.
      var ok = await launchUrl(
        Uri.parse('market://details?id=$_packageId'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        ok = await launchUrl(
          Uri.parse(
            'https://play.google.com/store/apps/details?id=$_packageId',
          ),
          mode: LaunchMode.externalApplication,
        );
      }
      if (!ok) throw Exception('no handler');
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Open the Play Store and update Carnet to continue.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceVariant,
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      size: 64,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Update required',
                    style: AppTextStyles.displayMd
                        .copyWith(fontSize: 22, letterSpacing: -0.3),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      'This version of Carnet is no longer supported. Please '
                      'update to the latest version to keep shopping.',
                      style: AppTextStyles.bodyMd
                          .copyWith(fontSize: 14, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl + 4),
                  SizedBox(
                    width: 220,
                    child: AppButton(
                      key: const Key('update_required_update_btn'),
                      label: 'Update now',
                      leadingIcon: const Icon(Icons.open_in_new_rounded),
                      onTap: () => _openStore(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
