import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class _MenuItem {
  final IconData icon;
  final String label;
  final String? badge;
  final bool badgeHighlight;
  final String? route;
  final bool divider;
  const _MenuItem({
    this.icon = Icons.circle_outlined,
    this.label = '',
    this.badge,
    this.badgeHighlight = false,
    this.route,
    this.divider = false,
  });
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _menu = [
    _MenuItem(
        icon: Icons.inventory_2_outlined,
        label: 'My Orders',
        badge: '2 Active',
        badgeHighlight: true,
        route: AppRoutes.orders),
    _MenuItem(
        icon: Icons.favorite_border,
        label: 'Wishlist',
        badge: '7',
        route: AppRoutes.wishlist),
    _MenuItem(
        icon: Icons.location_on_outlined,
        label: 'Saved Addresses',
        badge: '2',
        route: AppRoutes.addresses),
    _MenuItem(
        icon: Icons.local_offer_outlined,
        label: 'My Coupons',
        badge: '3',
        route: AppRoutes.coupon),
    _MenuItem(
        icon: Icons.inventory_outlined,
        label: 'Bulk Order Inquiry',
        route: AppRoutes.bulkOrder),
    _MenuItem(divider: true),
    _MenuItem(
        icon: Icons.help_outline_rounded,
        label: 'Help & Support',
        route: AppRoutes.help),
    _MenuItem(
        icon: Icons.info_outline_rounded,
        label: 'About Huseni Hub',
        route: AppRoutes.about),
    _MenuItem(icon: Icons.star_outline_rounded, label: 'Rate the App'),
    _MenuItem(icon: Icons.share_outlined, label: 'Share App'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(authProvider).name ?? 'Salim Husain';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Gradient header
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                topInset + AppSpacing.huge,
                AppSpacing.lg,
                AppSpacing.giant + AppSpacing.lg,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                      border: Border.all(color: AppColors.surface, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x40000000),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials.isEmpty ? 'SH' : initials,
                      style: AppTextStyles.displayMd.copyWith(
                        fontSize: 28,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    name,
                    style: AppTextStyles.titleLg.copyWith(
                      fontSize: 18,
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+91 98765 43210',
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    onTap: () => context.push(AppRoutes.editProfile),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Edit Profile',
                            style: AppTextStyles.labelMd.copyWith(
                              fontSize: 12,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 14,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Stats card overlapping header
            Transform.translate(
              offset: const Offset(0, -36),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x141C2951),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  height: 78,
                  child: Row(
                    children: const [
                      Expanded(child: _StatCell(value: '12', label: 'Orders')),
                      _StatVDivider(),
                      Expanded(child: _StatCell(value: '7', label: 'Wishlist')),
                      _StatVDivider(),
                      Expanded(child: _StatCell(value: '2', label: 'Saved')),
                    ],
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A1C2951),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Column(
                      children: [
                        for (var i = 0; i < _menu.length; i++)
                          if (_menu[i].divider)
                            Container(height: 8, color: AppColors.background)
                          else
                            _MenuRow(
                              item: _menu[i],
                              showDivider: i < _menu.length - 1 &&
                                  !_menu[i + 1].divider,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Column(
                  children: [
                    Text(
                      'Log Out',
                      style: AppTextStyles.labelLg.copyWith(
                        fontSize: 14,
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Huseni Hub v1.0.0',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.displayMd.copyWith(
            fontSize: 22,
            letterSpacing: -0.3,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.bodySm.copyWith(
            fontSize: 11.5,
            color: AppColors.textTertiary,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _StatVDivider extends StatelessWidget {
  const _StatVDivider();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 1,
        height: 36,
        color: AppColors.divider,
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final _MenuItem item;
  final bool showDivider;
  const _MenuRow({required this.item, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.route != null ? () => context.push(item.route!) : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(item.icon, size: 18, color: AppColors.accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (item.badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: item.badgeHighlight
                          ? AppColors.accentSurface
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      item.badge!,
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11,
                        color: item.badgeHighlight
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
          if (showDivider)
            const Divider(
              color: Color(0xFFEFEEEA),
              height: 1,
              indent: 16,
              endIndent: 16,
            ),
        ],
      ),
    );
  }
}
