import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'glass.dart';

/// Frosted action bar pinned to the bottom of a screen (Add to cart, Pay,
/// Checkout). Content scrolling beneath it blurs through the glass.
///
/// Use as [Scaffold.bottomNavigationBar] with `extendBody: true`, or position
/// it at the bottom of a [Stack].
class HhStickyBar extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  /// Whether to add the bottom safe-area inset (home indicator) under the
  /// content. Turn off when the bar already sits above another bar.
  final bool safeArea;

  const HhStickyBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.md,
      AppSpacing.gutter,
      AppSpacing.md,
    ),
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final inset = safeArea ? MediaQuery.paddingOf(context).bottom : 0.0;
    return Glass(
      tone: GlassTone.light,
      color: AppColors.glassFillStrong,
      border: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Padding(
          padding: padding.copyWith(bottom: padding.bottom + inset),
          child: child,
        ),
      ),
    );
  }
}
