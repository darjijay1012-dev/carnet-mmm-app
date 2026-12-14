import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'glass.dart';
import 'hh_back_button.dart';
import 'ruled_paper.dart';

/// The frame every tab root shares (Categories, Cart, Orders): a navy cover
/// with the page's title set large in the editorial serif, and a paper sheet
/// with a rounded top edge that the content scrolls inside — the same cover
/// and page Home opens with, so moving between tabs feels like turning pages
/// of one notebook.
///
/// The cover is fixed; only the sheet scrolls. [headerBottom] sits on the
/// navy under the title (filter chips, a segmented control).
class HhTabScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Widget? headerBottom;
  final Widget? bottomNavigationBar;

  /// Show a back button before the title — for when a tab root was pushed on
  /// top of another screen (the cart opened from a product page).
  final bool showBack;

  /// Sheet colour. Paper by default; white where the content is a list of
  /// white-on-white rows that want no canvas between them.
  final Color sheetColor;

  const HhTabScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.headerBottom,
    this.bottomNavigationBar,
    this.showBack = false,
    this.sheetColor = AppColors.background,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primaryDeep,
        extendBody: true,
        bottomNavigationBar: bottomNavigationBar,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: RuledPaper()),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      showBack ? AppSpacing.lg : AppSpacing.gutter,
                      top + AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl + (headerBottom == null ? 6 : 0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (showBack) ...[
                              const HhBackButton(
                                glass: true,
                                glassTone: GlassTone.onNavy,
                              ),
                              const SizedBox(width: AppSpacing.md),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.displayXl.copyWith(
                                      color: AppColors.textOnPrimary,
                                      fontSize: 28,
                                    ),
                                  ),
                                  if (subtitle != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      subtitle!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodySm.copyWith(
                                        color: AppColors.textOnPrimaryMuted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            for (var i = 0; i < actions.length; i++) ...[
                              const SizedBox(width: AppSpacing.sm),
                              actions[i],
                            ],
                          ],
                        ),
                        if (headerBottom != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          headerBottom!,
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Transform.translate(
                // The sheet's rounded edge overlaps the cover slightly, so the
                // corners show navy behind them rather than a seam.
                offset: const Offset(0, -1),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.sheet),
                  ),
                  child: ColoredBox(
                    color: sheetColor,
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: body,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
