import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum HhChipVariant { neutral, active, gold, outline, success }

class HhChip extends StatelessWidget {
  final String label;
  final HhChipVariant variant;
  final IconData? leadingIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double height;

  const HhChip({
    super.key,
    required this.label,
    this.variant = HhChipVariant.neutral,
    this.leadingIcon,
    this.trailing,
    this.onTap,
    this.height = 32,
  });

  Color get _bg => switch (variant) {
        HhChipVariant.active => AppColors.primary,
        HhChipVariant.gold => AppColors.accent,
        HhChipVariant.outline => AppColors.surface,
        HhChipVariant.success => AppColors.successSurface,
        HhChipVariant.neutral => AppColors.surfaceVariant,
      };

  Color get _fg => switch (variant) {
        HhChipVariant.active => AppColors.textOnPrimary,
        HhChipVariant.gold => AppColors.textPrimary,
        HhChipVariant.outline => AppColors.textSecondary,
        HhChipVariant.success => AppColors.success,
        HhChipVariant.neutral => AppColors.textSecondary,
      };

  Border? get _border => variant == HhChipVariant.outline
      ? Border.all(color: AppColors.divider, width: 1)
      : null;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: _border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 14, color: _fg),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: _fg,
              fontSize: 12.5,
              fontWeight:
                  variant == HhChipVariant.active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.xs + 2),
            DefaultTextStyle.merge(
              style: TextStyle(color: _fg),
              child: trailing!,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: content,
    );
  }
}
