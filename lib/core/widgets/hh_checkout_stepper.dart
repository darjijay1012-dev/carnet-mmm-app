import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Checkout progress: three labelled segments that fill navy as the customer
/// moves through Address → Payment → Confirm.
class HhCheckoutStepper extends StatelessWidget {
  final int activeIndex;
  static const List<String> _steps = ['Address', 'Payment', 'Confirm'];

  const HhCheckoutStepper({super.key, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.md,
      ),
      child: Semantics(
        label: 'Step ${activeIndex + 1} of ${_steps.length}: ${_steps[activeIndex.clamp(0, 2)]}',
        child: Row(
          children: [
            for (var i = 0; i < _steps.length; i++) ...[
              Expanded(child: _Segment(index: i, activeIndex: activeIndex, label: _steps[i])),
              if (i < _steps.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final int index;
  final int activeIndex;
  final String label;
  const _Segment({
    required this.index,
    required this.activeIndex,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final done = index < activeIndex;
    final active = index == activeIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: SizedBox(
            height: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: AppColors.surfaceVariant),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: done || active ? 1 : 0),
                  duration: AppMotion.slow,
                  curve: AppMotion.emphasized,
                  builder: (_, v, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: ColoredBox(
                      color: active ? AppColors.accent : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            if (done) ...[
              const Icon(Icons.check_rounded, size: 13, color: AppColors.primary),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 11.5,
                color: done || active ? AppColors.textPrimary : AppColors.textTertiary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
