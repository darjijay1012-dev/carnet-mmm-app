import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class HhCheckoutStepper extends StatelessWidget {
  final int activeIndex;
  static const List<String> _steps = ['Address', 'Payment', 'Confirm'];

  const HhCheckoutStepper({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
            _Step(
              index: i,
              label: _steps[i],
              activeIndex: activeIndex,
            ),
            if (i < _steps.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    right: AppSpacing.sm,
                    bottom: 18,
                  ),
                  color: i < activeIndex ? AppColors.accent : AppColors.divider,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int index;
  final String label;
  final int activeIndex;
  const _Step({
    required this.index,
    required this.label,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    final done = index < activeIndex;
    final active = index == activeIndex;
    final filled = done || active;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? AppColors.accent : AppColors.surfaceVariant,
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(Icons.check_rounded,
                  size: 14, color: AppColors.textPrimary)
              : Text(
                  '${index + 1}',
                  style: AppTextStyles.labelMd.copyWith(
                    color: filled
                        ? AppColors.textPrimary
                        : AppColors.textTertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 10,
            color: filled ? AppColors.textPrimary : AppColors.textTertiary,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
