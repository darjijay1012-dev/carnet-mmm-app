import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'glass.dart';

/// Icon-only button. By default a white circle with a hairline edge — the
/// shape every toolbar action in the app shares.
class HhIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? background;
  final Color? color;
  final bool circle;
  final bool shadow;
  final double iconSize;
  final bool outlined;

  const HhIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 40,
    this.background,
    this.color,
    this.circle = true,
    this.shadow = false,
    this.iconSize = 20,
    this.outlined = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = background ?? AppColors.surface;
    final transparent = bg.a == 0;
    final shape = circle
        ? const CircleBorder()
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));
    return PressableScale(
      pressedScale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(AppRadius.md),
          border: outlined && !transparent
              ? Border.all(color: AppColors.divider)
              : null,
          boxShadow: shadow ? AppShadows.float : null,
        ),
        child: Material(
          color: bg,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Center(
              child: Icon(
                icon,
                size: iconSize,
                color: color ?? AppColors.textPrimary,
              ),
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

  /// Frosted variant for use over photos and navy surfaces.
  final bool glass;

  /// The frost used when [glass] is on.
  final GlassTone glassTone;

  const HhBackButton({
    super.key,
    this.circle = true,
    this.color,
    this.background,
    this.fallback = AppRoutes.home,
    this.onPressed,
    this.glass = false,
    this.glassTone = GlassTone.light,
  });

  void _go(BuildContext context) {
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
  }

  @override
  Widget build(BuildContext context) {
    const icon = Icons.arrow_back_ios_new_rounded;
    if (glass) {
      return GlassIconButton(
        icon: icon,
        tone: glassTone,
        size: 40,
        iconSize: 17,
        semanticLabel: 'Back',
        iconColor: color,
        onTap: () => _go(context),
      );
    }
    return Semantics(
      label: 'Back',
      button: true,
      child: HhIconButton(
        icon: icon,
        circle: circle,
        color: color,
        background: background,
        iconSize: 17,
        onTap: () => _go(context),
      ),
    );
  }
}
