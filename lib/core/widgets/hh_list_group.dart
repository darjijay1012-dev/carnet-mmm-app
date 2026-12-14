import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';

/// A white rounded group of rows separated by inset hairlines — the
/// settings-list pattern used for profile menus, checkout summaries and order
/// facts.
class HhListGroup extends StatelessWidget {
  final List<Widget> children;
  final String? header;
  final EdgeInsets margin;

  const HhListGroup({
    super.key,
    required this.children,
    this.header,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(const Padding(
          padding: EdgeInsets.only(left: AppSpacing.lg),
          child: Divider(height: 1),
        ));
      }
    }
    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
              child: Text(header!.toUpperCase(), style: AppTextStyles.eyebrow),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.divider.withValues(alpha: 0.8)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Material(
                type: MaterialType.transparency,
                child: Column(children: rows),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One row in an [HhListGroup]: optional icon tile, a small caption over a
/// value (or a single title), and a trailing widget or chevron.
class HhListRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final Color? iconTint;
  final Widget? leading;
  final String? caption;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;
  final Color? titleColor;

  const HhListRow({
    super.key,
    this.icon,
    this.iconColor,
    this.iconTint,
    this.leading,
    this.caption,
    required this.title,
    this.subtitle,
    this.trailing,
    this.chevron = true,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final lead = leading ??
        (icon == null
            ? null
            : Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconTint ?? AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                ),
                child: Icon(icon, size: 19, color: iconColor ?? AppColors.primary),
              ));
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md + 1,
      ),
      child: Row(
        children: [
          if (lead != null) ...[lead, const SizedBox(width: AppSpacing.md)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (caption != null) ...[
                  Text(
                    caption!,
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  title,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 14,
                    color: titleColor ?? AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
          if (chevron && onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textTertiary,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return PressableScale(
      pressedScale: 0.985,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// Label-left, value-right fact row with a hairline under it — product
/// details, price breakdowns.
class HhKeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;
  final bool divider;
  final EdgeInsets padding;

  const HhKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
    this.divider = false,
    this.padding = const EdgeInsets.symmetric(vertical: 7),
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: emphasize
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: emphasize
                  ? AppTextStyles.titleLg.copyWith(fontSize: 17)
                  : AppTextStyles.bodyMd.copyWith(fontSize: 13.5),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasize
                  ? AppTextStyles.priceLg.copyWith(fontSize: 19)
                  : AppTextStyles.labelLg.copyWith(
                      fontSize: 13.5,
                      color: valueColor ?? AppColors.textPrimary,
                    ),
            ),
          ),
        ],
      ),
    );
    if (!divider) return row;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: row,
    );
  }
}
