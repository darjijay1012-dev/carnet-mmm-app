import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';

class CancelOrderModal extends StatelessWidget {
  const CancelOrderModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.stroke,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.errorSurface,
            ),
            child: const Icon(Icons.warning_amber_rounded,
                size: 28, color: AppColors.error),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Cancel Order?',
              style: AppTextStyles.displayMd
                  .copyWith(fontSize: 20, letterSpacing: -0.3)),
          const SizedBox(height: 4),
          Text('This action cannot be undone.',
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
          const SizedBox(height: AppSpacing.lg),
          HhCard(
            color: AppColors.background,
            shadow: const [],
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: const [
                HhProductPlaceholder(
                  label: 'NB A5',
                  variant: HhPlaceholderVariant.cream,
                  width: 48,
                  height: 48,
                  labelFontSize: 7,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _OrderSummary(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Why are you cancelling?',
                style: AppTextStyles.labelMd.copyWith(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 2, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.divider, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Text('Ordered by mistake',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
                const Spacer(),
                const Icon(Icons.expand_more_rounded,
                    size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Confirm Cancellation',
            variant: AppButtonVariant.destructive,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Keep Order',
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order #HH-028491',
            style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
        const SizedBox(height: 2),
        Text('4 items · ₹615',
            style: AppTextStyles.labelMd.copyWith(fontSize: 13)),
      ],
    );
  }
}
