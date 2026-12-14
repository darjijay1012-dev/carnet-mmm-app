import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';

/// Category shortcut: a tinted rounded tile with a line icon, label beneath.
class HhCategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color tint;
  final double size;
  final VoidCallback? onTap;

  const HhCategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.tint,
    this.size = 64,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        pressedScale: 0.92,
        child: SizedBox(
          width: size + 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(size * 0.32),
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.9),
                    width: 1.5,
                  ),
                ),
                child: Icon(icon, color: AppColors.primary, size: size * 0.4),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 30,
                child: Text(
                  label,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
