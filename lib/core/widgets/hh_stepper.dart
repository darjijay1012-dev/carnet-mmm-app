import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class HhStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final double size;

  const HhStepper({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepperButton(
              icon: Icons.remove_rounded,
              onTap: onDecrement,
              size: size,
            ),
            SizedBox(
              width: size - 4,
              child: Center(
                child: Text(
                  '$value',
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: size < 28 ? 12 : 14,
                  ),
                ),
              ),
            ),
            _StepperButton(
              icon: Icons.add_rounded,
              onTap: onIncrement,
              size: size,
              isGold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool isGold;
  const _StepperButton({
    required this.icon,
    this.onTap,
    required this.size,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isGold ? AppColors.accent : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.55,
            color: isGold ? AppColors.textPrimary : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
