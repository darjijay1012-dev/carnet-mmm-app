import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Button styles.
///
/// * [primary] — lacquered ink, the one main action on a screen.
/// * [accent] — brass, reserved for promotional moments.
/// * [secondary] — white with a hairline, the companion action.
/// * [ghost] — text only.
/// * [destructive] — solid red, for irreversible actions.
/// * [tonal] — a paper-grey fill, for low-emphasis actions on white (the
///   "Continue shopping" under a primary CTA).
enum AppButtonVariant { primary, accent, secondary, ghost, destructive, tonal }

enum AppButtonSize { small, medium, large }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool isLoading;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.fullWidth = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
        AppButtonSize.small => 36,
        AppButtonSize.medium => 46,
        AppButtonSize.large => 54,
      };

  double get _radius => switch (widget.size) {
        AppButtonSize.small => AppRadius.sm,
        AppButtonSize.medium => AppRadius.md,
        AppButtonSize.large => AppRadius.lg,
      };

  TextStyle _labelStyle(Color color) {
    final base = switch (widget.size) {
      AppButtonSize.small => AppTextStyles.labelMd.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      AppButtonSize.medium => AppTextStyles.button.copyWith(fontSize: 14),
      AppButtonSize.large => AppTextStyles.button,
    };
    return base.copyWith(color: color);
  }

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null && !widget.isLoading;
    final interactive = widget.onTap != null && !widget.isLoading;
    final c = _resolveColors(disabled);
    final radius = BorderRadius.circular(_radius);

    final iconTheme = IconThemeData(color: c.foreground, size: 18);
    final child = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation(c.foreground),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leadingIcon != null) ...[
                IconTheme(data: iconTheme, child: widget.leadingIcon!),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: _labelStyle(c.foreground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                IconTheme(data: iconTheme, child: widget.trailingIcon!),
              ],
            ],
          );

    final button = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: _pressed ? const Duration(milliseconds: 110) : AppMotion.base,
      curve: _pressed ? Curves.easeOut : AppMotion.spring,
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          color: c.gradient == null ? c.background : null,
          gradient: c.gradient,
          borderRadius: radius,
          border: c.border != null
              ? Border.all(color: c.border!, width: 1)
              : null,
          boxShadow: c.shadow,
        ),
        foregroundDecoration: c.gradient != null
            ? BoxDecoration(
                borderRadius: radius,
                // The lit top edge of the lacquer.
                border: const Border(
                  top: BorderSide(color: Color(0x2EFFFFFF), width: 1),
                ),
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: interactive
                ? () {
                    HapticFeedback.selectionClick();
                    widget.onTap!();
                  }
                : null,
            onTapDown: interactive ? (_) => _setPressed(true) : null,
            onTapUp: interactive ? (_) => _setPressed(false) : null,
            onTapCancel: interactive ? () => _setPressed(false) : null,
            borderRadius: radius,
            splashColor: c.foreground.withValues(alpha: 0.08),
            highlightColor: c.foreground.withValues(alpha: 0.04),
            child: SizedBox(
              height: _height,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.size == AppButtonSize.small
                      ? AppSpacing.md
                      : AppSpacing.xl,
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: AppMotion.base,
                    switchInCurve: AppMotion.emphasized,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.9, end: 1.0).animate(a),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(widget.isLoading),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return widget.fullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  _ButtonColors _resolveColors(bool disabled) {
    if (disabled) {
      return switch (widget.variant) {
        AppButtonVariant.ghost => const _ButtonColors(
            background: Colors.transparent,
            foreground: AppColors.textTertiary,
          ),
        AppButtonVariant.secondary => const _ButtonColors(
            background: AppColors.surface,
            foreground: AppColors.textTertiary,
            border: AppColors.divider,
          ),
        _ => const _ButtonColors(
            background: AppColors.surfaceVariant,
            foreground: AppColors.textTertiary,
          ),
      };
    }
    return switch (widget.variant) {
      AppButtonVariant.primary => const _ButtonColors(
          background: AppColors.primary,
          gradient: AppColors.inkButton,
          foreground: AppColors.textOnPrimary,
          shadow: AppShadows.cta,
        ),
      AppButtonVariant.accent => const _ButtonColors(
          background: AppColors.accent,
          foreground: AppColors.textOnAccent,
        ),
      AppButtonVariant.secondary => const _ButtonColors(
          background: AppColors.surface,
          foreground: AppColors.primary,
          border: AppColors.divider,
        ),
      AppButtonVariant.ghost => const _ButtonColors(
          background: Colors.transparent,
          foreground: AppColors.textSecondary,
        ),
      AppButtonVariant.destructive => const _ButtonColors(
          background: AppColors.error,
          foreground: AppColors.textOnPrimary,
        ),
      AppButtonVariant.tonal => const _ButtonColors(
          background: AppColors.surfaceVariant,
          foreground: AppColors.textPrimary,
        ),
    };
  }
}

class _ButtonColors {
  final Color background;
  final Gradient? gradient;
  final Color foreground;
  final Color? border;
  final List<BoxShadow>? shadow;
  const _ButtonColors({
    required this.background,
    required this.foreground,
    this.gradient,
    this.border,
    this.shadow,
  });
}
