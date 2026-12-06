import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../home/data/notifications_repository.dart';
import '../providers/address_provider.dart';
import '../providers/support_provider.dart';
import '../providers/wishlist_provider.dart';

class _MenuItem {
  final IconData icon;
  final String label;
  final String? badge;
  final bool badgeHighlight;
  final String? route;
  final bool divider;

  /// Takes precedence over [route] when set — for rows that do something other
  /// than navigate (Delete Account opens the deletion page in a browser).
  final VoidCallback? onTap;

  /// Tints the row red. Used for the destructive row so it reads as such
  /// without being buried.
  final bool destructive;

  const _MenuItem({
    this.icon = Icons.circle_outlined,
    this.label = '',
    this.badge,
    this.badgeHighlight = false,
    this.route,
    this.divider = false,
    this.onTap,
    this.destructive = false,
  });
}

/// Google Play requires an in-app path to account deletion for any app that
/// lets users create an account. A full in-app flow is preferred but not
/// mandatory — a link to the deletion web resource satisfies the policy, and
/// is what this does. See:
/// https://support.google.com/googleplay/android-developer/answer/13327111
Future<void> _confirmDeleteAccount(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete your account?'),
      content: const Text(
        'This removes your Carnet account and the personal data linked to it '
        '— your name, email, phone, and saved addresses.\n\n'
        'Past orders are kept for 72 months because Indian GST law requires '
        'it. They are detached from your account and cannot be used to sign '
        'in.\n\n'
        'You will be taken to our deletion page to confirm the request from '
        'your registered email address.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'Continue',
            style: AppTextStyles.labelMd.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  if (go != true) return;

  final fallback = SnackBar(
    content: Text(
      "Couldn't open the deletion page. Email ${SupportContact.email} instead.",
    ),
  );
  try {
    final ok = await launchUrl(
      Uri.parse(SupportContact.deleteAccountUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) messenger.showSnackBar(fallback);
  } catch (_) {
    messenger.showSnackBar(fallback);
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final name = user?.name ?? 'Welcome';
    final phone = user?.phone ?? '';
    final wishlistCount = ref
        .watch(wishlistProvider)
        .maybeWhen(data: (l) => l.length, orElse: () => 0);
    final addressCount = ref
        .watch(addressesProvider)
        .maybeWhen(data: (l) => l.length, orElse: () => 0);
    final cartCount = ref.watch(cartItemCountProvider);
    final unread = ref.watch(unreadNotificationCountProvider);
    final supportUnread =
        ref.watch(supportUnreadCountProvider).valueOrNull ?? 0;

    final menu = <_MenuItem>[
      _MenuItem(
        icon: Icons.inventory_2_outlined,
        label: 'My Orders',
        route: AppRoutes.orders,
      ),
      _MenuItem(
        icon: Icons.favorite_border,
        label: 'Wishlist',
        badge: wishlistCount > 0 ? '$wishlistCount' : null,
        route: AppRoutes.wishlist,
      ),
      _MenuItem(
        icon: Icons.location_on_outlined,
        label: 'Saved Addresses',
        badge: addressCount > 0 ? '$addressCount' : null,
        route: AppRoutes.addresses,
      ),
      _MenuItem(
        icon: Icons.notifications_outlined,
        label: 'Notifications',
        badge: unread > 0 ? '$unread' : null,
        badgeHighlight: unread > 0,
        route: AppRoutes.notifications,
      ),
      _MenuItem(
        icon: Icons.inventory_outlined,
        label: 'Bulk order',
        route: AppRoutes.bulkOrder,
      ),
      _MenuItem(
        icon: Icons.receipt_long_outlined,
        label: 'My bulk requests',
        route: AppRoutes.bulkRequests,
      ),
      const _MenuItem(divider: true),
      const _MenuItem(
        icon: Icons.help_outline_rounded,
        label: 'Help & Support',
        route: AppRoutes.help,
      ),
      _MenuItem(
        icon: Icons.confirmation_number_outlined,
        label: 'My Tickets',
        // Badged when support has replied to something the customer has
        // not opened yet.
        badge: supportUnread > 0 ? '$supportUnread' : null,
        badgeHighlight: supportUnread > 0,
        route: AppRoutes.tickets,
      ),
      const _MenuItem(
        icon: Icons.info_outline_rounded,
        label: 'About Carnet',
        route: AppRoutes.about,
      ),
      const _MenuItem(divider: true),
      _MenuItem(
        icon: Icons.person_remove_outlined,
        label: 'Delete Account',
        destructive: true,
        onTap: () => _confirmDeleteAccount(context),
      ),
    ];

    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: HhNetworkAware(child: SingleChildScrollView(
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
                    phone,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppColors.textOnPrimary.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  InkWell(
                    key: const Key('profile_edit_profile_btn'),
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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                    children: [
                      Expanded(
                        child: _StatCell(value: '$cartCount', label: 'In Cart'),
                      ),
                      const _StatVDivider(),
                      Expanded(
                        child: _StatCell(
                          value: '$wishlistCount',
                          label: 'Wishlist',
                        ),
                      ),
                      const _StatVDivider(),
                      Expanded(
                        child: _StatCell(
                          value: '$addressCount',
                          label: 'Saved',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                        for (var i = 0; i < menu.length; i++)
                          if (menu[i].divider)
                            Container(height: 8, color: AppColors.background)
                          else
                            _MenuRow(
                              key: Key('profile_menu_${i}_row'),
                              item: menu[i],
                              showDivider:
                                  i < menu.length - 1 && !menu[i + 1].divider,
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
                    TextButton(
                      key: const Key('profile_logout_btn'),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Log out?'),
                            content: const Text(
                              "You'll be signed out of Carnet on this device.",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: Text(
                                  'Log Out',
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (ok != true) return;
                        await ref.read(authProvider.notifier).signOut();
                        if (!context.mounted) return;
                        // Guest-first: drop the user back on home, not the
                        // legacy phone-entry screen.
                        context.go(AppRoutes.home);
                      },
                      child: Text(
                        'Log Out',
                        style: AppTextStyles.labelLg.copyWith(
                          fontSize: 14,
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Installed version (was a hardcoded "v1.0.0").
                    FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (_, snap) => Text(
                        snap.hasData ? 'Carnet v${snap.data!.version}' : 'Carnet',
                        style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      )),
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
      child: Container(width: 1, height: 36, color: AppColors.divider),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final _MenuItem item;
  final bool showDivider;
  const _MenuRow({super.key, required this.item, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    final tint = item.destructive ? AppColors.error : AppColors.accent;
    return InkWell(
      onTap:
          item.onTap ??
          (item.route != null ? () => context.push(item.route!) : null),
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
                    color: item.destructive
                        ? AppColors.errorSurface
                        : AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(item.icon, size: 18, color: tint),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: item.destructive ? AppColors.error : null,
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
