import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/carnet_wordmark.dart';
import '../../../core/widgets/glass.dart';
import '../../cart/presentation/providers/cart_provider.dart';

class _Tab {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String location;
  const _Tab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.location,
  });
}

const List<_Tab> _tabs = [
  _Tab(
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    location: AppRoutes.home,
  ),
  _Tab(
    label: 'Categories',
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
    location: AppRoutes.categories,
  ),
  _Tab(
    label: 'Cart',
    icon: Icons.shopping_bag_outlined,
    activeIcon: Icons.shopping_bag_rounded,
    location: AppRoutes.cart,
  ),
  _Tab(
    label: 'Orders',
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
    location: AppRoutes.orders,
  ),
  _Tab(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    location: AppRoutes.profile,
  ),
];

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _indexFromLocation(String location) {
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].location)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexFromLocation(location);
    final useRail = !Responsive.isMobile(context);
    final cartCount = ref.watch(cartItemCountProvider);

    // Tabs switch with context.go(), which replaces the stack, so Android
    // back on Categories/Cart/Orders/Profile used to close the app. Send it to
    // Home instead; back on Home still exits. A tab that was pushed on top of
    // another screen keeps normal back behaviour.
    final interceptBack = currentIndex != 0 && !GoRouter.of(context).canPop();

    void select(int i) {
      if (i != currentIndex) HapticFeedback.selectionClick();
      context.go(_tabs[i].location);
    }

    return PopScope(
      canPop: !interceptBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && interceptBack) context.go(AppRoutes.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        // The dock floats over the page; content scrolls beneath the glass.
        // Scaffold adds the dock's height to the body's bottom padding.
        extendBody: !useRail,
        body: useRail
            ? Row(
                children: [
                  _SideNav(
                    currentIndex: currentIndex,
                    cartCount: cartCount,
                    onTap: select,
                  ),
                  Expanded(child: child),
                ],
              )
            : child,
        bottomNavigationBar: useRail
            ? null
            : _GlassDock(
                currentIndex: currentIndex,
                cartCount: cartCount,
                onTap: select,
              ),
      ),
    );
  }
}

/// Floating glass dock. Resting tabs are icons only; the active tab becomes
/// an ink pill that opens to show its name, so the bar stays quiet and the
/// current place is unmistakable. Switching tabs slides the pill across as
/// the old one closes and the new one opens.
class _GlassDock extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;
  const _GlassDock({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  static const double _height = 64;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        bottom > 0 ? bottom : AppSpacing.md,
      ),
      child: Glass(
        borderRadius: BorderRadius.circular(_height / 2),
        blur: 28,
        shadow: const [
          BoxShadow(
            color: Color(0x241C2951),
            blurRadius: 32,
            offset: Offset(0, 14),
            spreadRadius: -10,
          ),
          BoxShadow(
            color: Color(0x0D1C2951),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
        child: SizedBox(
          height: _height,
          child: LayoutBuilder(
            // Narrow phones (360 dp) tighten the resting tabs so the open
            // "Categories" pill still fits.
            builder: (context, c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    _DockItem(
                      key: Key('shell_nav_${_tabs[i].label.toLowerCase()}_tab'),
                      tab: _tabs[i],
                      selected: i == currentIndex,
                      compact: c.maxWidth < 350,
                      badge: i == 2 ? cartCount : 0,
                      onTap: () => onTap(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final _Tab tab;
  final bool selected;
  final bool compact;
  final int badge;
  final VoidCallback onTap;
  const _DockItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.compact,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.textOnPrimary : AppColors.textSecondary;
    final rest = compact ? 10.0 : 14.0;
    return Semantics(
      button: true,
      selected: selected,
      label: badge > 0 ? '${tab.label}, $badge items' : tab.label,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.9,
        child: AnimatedContainer(
          duration: AppMotion.slow,
          curve: AppMotion.emphasized,
          height: 48,
          constraints: BoxConstraints(minWidth: compact ? 42 : 52),
          padding: EdgeInsets.symmetric(horizontal: selected ? 15 : rest),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.inkButton : null,
            color: selected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x401C2951),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                      spreadRadius: -6,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: AppMotion.base,
                    switchInCurve: AppMotion.spring,
                    transitionBuilder: (child, a) =>
                        ScaleTransition(scale: a, child: child),
                    child: Icon(
                      selected ? tab.activeIcon : tab.icon,
                      key: ValueKey(selected),
                      color: fg,
                      size: 22,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(
                      top: -6,
                      right: -9,
                      child: CountBadge(count: badge),
                    ),
                ],
              ),
              AnimatedSize(
                duration: AppMotion.slow,
                curve: AppMotion.emphasized,
                alignment: Alignment.centerLeft,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          tab.label,
                          maxLines: 1,
                          style: AppTextStyles.labelMd.copyWith(
                            color: AppColors.textOnPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;
  const _SideNav({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isDesktop(context);
    return Container(
      width: wide ? 248 : 92,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xxl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: wide
                  ? const Align(
                      alignment: Alignment.centerLeft,
                      child: CarnetWordmark(size: 24, color: AppColors.primary),
                    )
                  : Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.headerGradient,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'C',
                          style: AppTextStyles.titleLg.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: _tabs.length,
                itemBuilder: (_, i) => _SideNavItem(
                  key: Key('shell_side_${_tabs[i].label.toLowerCase()}_item'),
                  tab: _tabs[i],
                  selected: i == currentIndex,
                  showLabel: wide,
                  badge: i == 2 ? cartCount : 0,
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final _Tab tab;
  final bool selected;
  final bool showLabel;
  final int badge;
  final VoidCallback onTap;
  const _SideNavItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.showLabel,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          selected ? tab.activeIcon : tab.icon,
          size: 23,
          color: selected ? AppColors.textOnPrimary : AppColors.textSecondary,
        ),
        if (badge > 0)
          Positioned(top: -6, right: -10, child: CountBadge(count: badge)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Semantics(
        button: true,
        selected: selected,
        label: tab.label,
        child: PressableScale(
          onTap: onTap,
          pressedScale: 0.96,
          child: AnimatedContainer(
            duration: AppMotion.base,
            curve: AppMotion.emphasized,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: showLabel
                ? Row(
                    children: [
                      icon,
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        tab.label,
                        style: AppTextStyles.labelLg.copyWith(
                          color: selected
                              ? AppColors.textOnPrimary
                              : AppColors.textSecondary,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Center(child: icon),
          ),
        ),
      ),
    );
  }
}
