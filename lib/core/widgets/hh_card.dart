import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class HhCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? color;
  final BoxBorder? border;
  final double radius;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;

  const HhCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin = EdgeInsets.zero,
    this.color,
    this.border,
    this.radius = AppRadius.lg,
    this.onTap,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    final effectiveShadow = shadow ??
        const [
          BoxShadow(
            color: Color(0x0A1C2951),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ];

    // Build using DecoratedBox + Padding (avoids Container's internal
    // padding+decoration interaction that can negative-pad inside
    // tight Flex/IntrinsicHeight layouts).
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: br,
        border: border,
        boxShadow: effectiveShadow,
      ),
      child: ClipRRect(
        borderRadius: br,
        child: Padding(padding: padding, child: child),
      ),
    );

    if (onTap != null) {
      surface = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: br,
          child: surface,
        ),
      );
    }

    return margin == EdgeInsets.zero
        ? surface
        : Padding(padding: margin, child: surface);
  }
}
