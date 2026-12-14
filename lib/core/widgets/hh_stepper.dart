import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';

/// Quantity stepper: a white pill with − and + either side of the count.
/// The count rolls vertically when it changes.
class HhStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final double size;

  /// Show a bin instead of − at quantity 1, where decrementing removes the
  /// line (the cart). Leave off where the quantity simply stops at 1.
  final bool removeAtMin;

  const HhStepper({
    super.key,
    required this.value,
    this.onIncrement,
    this.onDecrement,
    this.size = 34,
    this.removeAtMin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: removeAtMin && value <= 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: onDecrement,
            size: size - 6,
            semantic: 'Decrease quantity',
          ),
          SizedBox(
            width: size - 2,
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.base,
                switchInCurve: AppMotion.emphasized,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.5),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                child: Text(
                  '$value',
                  key: ValueKey(value),
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: size < 30 ? 12.5 : 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add_rounded,
            onTap: onIncrement,
            size: size - 6,
            filled: true,
            semantic: 'Increase quantity',
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final String semantic;
  const _StepperButton({
    required this.icon,
    this.onTap,
    required this.size,
    this.filled = false,
    required this.semantic,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: semantic,
      child: PressableScale(
        pressedScale: 0.85,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled
                ? (enabled ? AppColors.primary : AppColors.surfaceVariant)
                : AppColors.background,
          ),
          child: Icon(
            icon,
            size: size * 0.56,
            color: filled
                ? (enabled ? AppColors.textOnPrimary : AppColors.textTertiary)
                : (enabled ? AppColors.textPrimary : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}
