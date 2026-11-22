import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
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
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart_rounded,
    location: AppRoutes.cart,
  ),
  _Tab(
    label: 'Orders',
    icon: Icons.inventory_2_outlined,
    activeIcon: Icons.inventory_2_rounded,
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

    return PopScope(
      canPop: !interceptBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && interceptBack) context.go(AppRoutes.home);
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: useRail
          ? SafeArea(
              child: Row(
                children: [
                  _SideNav(
                    currentIndex: currentIndex,
                    onTap: (i) => context.go(_tabs[i].location),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: child),
                ],
              ),
            )
          : child,
      bottomNavigationBar: useRail
          ? null
          : _BottomNav(
              currentIndex: currentIndex,
              cartCount: cartCount,
              onTap: (i) => context.go(_tabs[i].location),
            ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;
  const _BottomNav({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final selected = i == currentIndex;
              final tab = _tabs[i];
              return Expanded(
                child: InkWell(
                  key: Key('shell_nav_${tab.label.toLowerCase()}_tab'),
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            selected ? tab.activeIcon : tab.icon,
                            color: selected
                                ? AppColors.accent
                                : AppColors.textTertiary,
                            size: 22,
                          ),
                          if (i == 2 && cartCount > 0)
                            Positioned(
                              top: -4,
                              right: -8,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$cartCount',
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.textOnPrimary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 10.5,
                          color: selected
                              ? AppColors.accent
                              : AppColors.textTertiary,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _SideNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isDesktop(context);
    return Container(
      width: wide ? 240 : 88,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'H',
                    style: AppTextStyles.titleLg.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (wide) ...[
                  const SizedBox(width: AppSpacing.md),
                  Text('Carnet', style: AppTextStyles.titleMd),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Expanded(
            child: ListView.builder(
              itemCount: _tabs.length,
              itemBuilder: (_, i) => _SideNavItem(
                key: Key('shell_side_${_tabs[i].label.toLowerCase()}_item'),
                tab: _tabs[i],
                selected: i == currentIndex,
                showLabel: wide,
                onTap: () => onTap(i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final _Tab tab;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;
  const _SideNavItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      child: Material(
        color: selected ? AppColors.accentLight : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(
                  selected ? tab.activeIcon : tab.icon,
                  size: 22,
                  color: selected ? AppColors.accent : AppColors.textSecondary,
                ),
                if (showLabel) ...[
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    tab.label,
                    style: AppTextStyles.labelLg.copyWith(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
