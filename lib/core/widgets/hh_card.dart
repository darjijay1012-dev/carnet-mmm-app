import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'glass.dart';

/// The standard white card: 20px corners, a hairline edge and a whisper of
/// navy shadow. Tappable cards also scale down slightly under the finger.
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
    this.radius = AppRadius.xl,
    this.onTap,
    this.shadow,
  });

  static const List<BoxShadow> _defaultShadow = [
    BoxShadow(
      color: Color(0x0A1C2951),
      blurRadius: 16,
      offset: Offset(0, 4),
      spreadRadius: -4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);

    // Build using DecoratedBox + Padding (avoids Container's internal
    // padding+decoration interaction that can negative-pad inside
    // tight Flex/IntrinsicHeight layouts).
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: br,
        border: border ?? Border.all(color: AppColors.divider.withValues(alpha: 0.8)),
        boxShadow: shadow ?? _defaultShadow,
      ),
      child: ClipRRect(
        borderRadius: br,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(padding: padding, child: child),
                ),
              ),
      ),
    );

    if (onTap != null) {
      surface = PressableScale(pressedScale: 0.985, child: surface);
    }

    return margin == EdgeInsets.zero
        ? surface
        : Padding(padding: margin, child: surface);
  }
}
