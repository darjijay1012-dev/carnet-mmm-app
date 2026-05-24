import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    Icons.wifi_off_rounded,
                    size: 64,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text("You're Offline",
                    style: AppTextStyles.displayMd
                        .copyWith(fontSize: 22, letterSpacing: -0.3)),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    'Check your internet connection and try again. Some cached content may still be available.',
                    style: AppTextStyles.bodyMd
                        .copyWith(fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl + 4),
                SizedBox(
                  width: 200,
                  child: AppButton(
                    key: const Key('no_internet_retry_btn'),
                    label: 'Retry',
                    leadingIcon: const Icon(Icons.refresh_rounded),
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                    key: const Key('no_internet_browse_cached_btn'),
                    'Browse cached items →',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String? message;
  const ErrorScreen({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    color: AppColors.errorSurface,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 56,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text('Something Went Wrong',
                    style: AppTextStyles.displayMd
                        .copyWith(fontSize: 22, letterSpacing: -0.3)),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    message ??
                        "We're on it. Please try again in a moment. If the problem persists, contact our support team.",
                    style: AppTextStyles.bodyMd
                        .copyWith(fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    'Error code: HH-ERR-503',
                    style: AppTextStyles.mono.copyWith(fontSize: 11),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl + 4),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const Key('error_go_home_btn'),
                        label: 'Go to Home',
                        variant: AppButtonVariant.secondary,
                        onTap: () => GoRouter.of(context).go('/home'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(key: const Key('error_retry_btn'), label: 'Retry', onTap: () => Navigator.of(context).maybePop()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
