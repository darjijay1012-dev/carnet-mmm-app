import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class HhIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? background;
  final Color? color;
  final bool circle;
  final bool shadow;
  final double iconSize;

  const HhIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 36,
    this.background,
    this.color,
    this.circle = false,
    this.shadow = false,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? Colors.transparent,
      shape: circle
          ? const CircleBorder()
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
      child: Ink(
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(AppRadius.md),
          boxShadow: shadow
              ? const [
                  BoxShadow(
                    color: Color(0x141C2951),
                    blurRadius: 12,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: circle
              ? const CircleBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: iconSize,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Back button that always navigates somewhere:
/// 1. Pop the current route if possible.
/// 2. Otherwise navigate to [fallback] (defaults to Home).
class HhBackButton extends StatelessWidget {
  final bool circle;
  final Color? color;
  final Color? background;
  final String fallback;
  final VoidCallback? onPressed;

  const HhBackButton({
    super.key,
    this.circle = false,
    this.color,
    this.background,
    this.fallback = AppRoutes.home,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return HhIconButton(
      icon: Icons.arrow_back_rounded,
      circle: circle,
      color: color,
      background: background,
      shadow: circle,
      iconSize: 20,
      onTap: () {
        if (onPressed != null) {
          onPressed!();
          return;
        }
        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(fallback);
        }
      },
    );
  }
}
