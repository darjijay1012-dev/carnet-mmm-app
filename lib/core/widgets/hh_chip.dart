import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';

enum HhChipVariant { neutral, active, gold, outline, success }

/// Pill chip. [HhChipVariant.active] is the selected state (solid navy);
/// [HhChipVariant.outline] is the resting state of a selectable chip. The
/// change between them animates.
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
    this.height = 34,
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
        HhChipVariant.gold => AppColors.textOnAccent,
        HhChipVariant.outline => AppColors.textPrimary,
        HhChipVariant.success => AppColors.success,
        HhChipVariant.neutral => AppColors.textSecondary,
      };

  Color get _iconColor => switch (variant) {
        HhChipVariant.active => AppColors.accent,
        HhChipVariant.outline => AppColors.textPrimary,
        _ => _fg,
      };

  Border? get _border => variant == HhChipVariant.outline
      ? Border.all(color: AppColors.divider, width: 1)
      : null;

  @override
  Widget build(BuildContext context) {
    final content = AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.emphasized,
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: leadingIcon != null ? AppSpacing.md : AppSpacing.lg - 2,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: _border,
        gradient: variant == HhChipVariant.active ? AppColors.inkButton : null,
        boxShadow: variant == HhChipVariant.active
            ? const [
                BoxShadow(
                  color: Color(0x2E1C2951),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                  spreadRadius: -5,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 15, color: _iconColor),
            const SizedBox(width: 6),
          ],
          AnimatedDefaultTextStyle(
            duration: AppMotion.base,
            style: AppTextStyles.labelMd.copyWith(
              color: _fg,
              fontSize: 12.5,
              letterSpacing: -0.1,
              fontWeight: variant == HhChipVariant.active
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
            child: Text(label),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 6),
            DefaultTextStyle.merge(
              style: TextStyle(color: _fg),
              child: IconTheme.merge(
                data: IconThemeData(color: _fg, size: 15),
                child: trailing!,
              ),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return PressableScale(
      onTap: onTap,
      haptic: true,
      pressedScale: 0.94,
      child: content,
    );
  }
}
