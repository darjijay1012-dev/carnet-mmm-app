import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity_service.dart';
import '../network/network_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// A slim strip above a screen's content explaining the network, when there is
/// something worth explaining.
///
/// Three states, in priority order:
///  - offline: we know nothing will load
///  - waking: the API is slow because it is booting, which is the common case
///    on a free Render instance and reads as "broken" without a word about it
///  - back online: a brief confirmation so recovery is visible
///
/// Deliberately a banner rather than a blocking page: these screens usually
/// have cached content worth showing, and hiding it behind a full-screen state
/// would be worse than a quiet notice.
class HhNetworkBanner extends ConsumerStatefulWidget {
  const HhNetworkBanner({super.key});

  @override
  ConsumerState<HhNetworkBanner> createState() => _HhNetworkBannerState();
}

class _HhNetworkBannerState extends ConsumerState<HhNetworkBanner> {
  bool _showRecovered = false;
  NetworkStatus? _previous;

  @override
  Widget build(BuildContext context) {
    final status =
        ref.watch(networkStatusProvider).valueOrNull ?? NetworkStatus.online;
    final waking = ref.watch(apiWakingProvider);

    // Coming back from offline is worth confirming; going offline is not.
    if (_previous == NetworkStatus.offline && status == NetworkStatus.online) {
      _showRecovered = true;
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showRecovered = false);
      });
    }
    _previous = status;

    final (visible, bg, fg, icon, text) = switch (status) {
      NetworkStatus.offline => (
          true,
          AppColors.warningSurface,
          AppColors.warningDark,
          Icons.cloud_off_rounded,
          'Offline, showing saved data',
        ),
      NetworkStatus.waking => (
          true,
          AppColors.primarySurface,
          AppColors.primary,
          Icons.hourglass_top_rounded,
          'Waking things up…',
        ),
      NetworkStatus.online => _showRecovered
          ? (
              true,
              AppColors.successSurface,
              AppColors.success,
              Icons.cloud_done_rounded,
              'Back online',
            )
          : waking
              ? (
                  true,
                  AppColors.primarySurface,
                  AppColors.primary,
                  Icons.hourglass_top_rounded,
                  'Waking things up…',
                )
              : (false, AppColors.surface, AppColors.surface, Icons.circle, ''),
    };

    return AnimatedSize(
      duration: AppMotion.base,
      curve: AppMotion.emphasized,
      child: visible
          ? Container(
              width: double.infinity,
              color: bg,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 7,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 14, color: fg),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11.5,
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );
  }
}

/// Puts [HhNetworkBanner] above any screen body without each screen having to
/// restructure its layout.
class HhNetworkAware extends StatelessWidget {
  final Widget child;
  const HhNetworkAware({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HhNetworkBanner(),
        Expanded(child: child),
      ],
    );
  }
}
