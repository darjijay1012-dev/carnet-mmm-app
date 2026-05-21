import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

enum AppButtonSize { small, medium, large }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? leadingIcon;
  final bool isLoading;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.leadingIcon,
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
        AppButtonSize.medium => 44,
        AppButtonSize.large => 52,
      };

  TextStyle _labelStyle(Color color) {
    final base = switch (widget.size) {
      AppButtonSize.small => AppTextStyles.labelMd,
      AppButtonSize.medium => AppTextStyles.labelLg,
      AppButtonSize.large => AppTextStyles.labelLg.copyWith(fontSize: 15),
    };
    return base.copyWith(color: color);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null || widget.isLoading;
    final colors = _resolveColors(disabled);

    final child = widget.isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation(colors.foreground),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: colors.foreground, size: 18),
                  child: widget.leadingIcon!,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(widget.label, style: _labelStyle(colors.foreground)),
            ],
          );

    final button = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: colors.border != null
              ? BorderSide(color: colors.border!, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: disabled ? null : widget.onTap,
          onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
          onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
          onTapCancel:
              disabled ? null : () => setState(() => _pressed = false),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: _height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey(widget.isLoading),
                child: child,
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
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _ButtonColors(
          background: disabled
              ? AppColors.accent.withOpacity(0.5)
              : AppColors.accent,
          foreground: AppColors.textOnAccent,
        );
      case AppButtonVariant.secondary:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: disabled
              ? AppColors.textTertiary
              : AppColors.primary,
          border: disabled ? AppColors.divider : AppColors.primary,
        );
      case AppButtonVariant.ghost:
        return _ButtonColors(
          background: Colors.transparent,
          foreground: disabled
              ? AppColors.textTertiary
              : AppColors.textSecondary,
        );
      case AppButtonVariant.destructive:
        return _ButtonColors(
          background:
              disabled ? AppColors.error.withOpacity(0.5) : AppColors.error,
          foreground: AppColors.textOnPrimary,
        );
    }
  }
}

class _ButtonColors {
  final Color background;
  final Color foreground;
  final Color? border;
  const _ButtonColors({
    required this.background,
    required this.foreground,
    this.border,
  });
}
