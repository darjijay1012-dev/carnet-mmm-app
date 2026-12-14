import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';
import 'hh_back_button.dart';

/// The top bar every pushed screen shares: a round back button, a left-set
/// title (with an optional one-line subtitle) and trailing actions.
///
/// The bar is canvas-tinted glass, so when a screen extends its body behind
/// it ([Scaffold.extendBodyBehindAppBar]) content frosts as it scrolls under;
/// otherwise it simply reads as part of the page.
class HhAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final String backFallback;
  final Widget? bottom;
  final double bottomHeight;
  final bool glass;
  final Color? backgroundColor;

  const HhAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.actions = const [],
    this.showBack = true,
    this.onBack,
    this.backFallback = AppRoutes.home,
    this.bottom,
    this.bottomHeight = 0,
    this.glass = true,
    this.backgroundColor,
  });

  static const double barHeight = 64;

  @override
  Size get preferredSize => Size.fromHeight(barHeight + bottomHeight);

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  if (showBack) ...[
                    HhBackButton(onPressed: onBack, fallback: backFallback),
                    const SizedBox(width: AppSpacing.md),
                  ] else
                    const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: titleWidget ??
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (title != null)
                              Text(
                                title!,
                                style: AppTextStyles.titleLg,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                style: AppTextStyles.bodySm.copyWith(
                                  fontSize: 11.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                  ),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    actions[i],
                  ],
                ],
              ),
            ),
          ),
          if (bottom != null) SizedBox(height: bottomHeight, child: bottom),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: glass
          ? Glass(
              tone: GlassTone.canvas,
              border: false,
              color: backgroundColor,
              child: content,
            )
          : ColoredBox(
              color: backgroundColor ?? AppColors.background,
              child: content,
            ),
    );
  }
}
