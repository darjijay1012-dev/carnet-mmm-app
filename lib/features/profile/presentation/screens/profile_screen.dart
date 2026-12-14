import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/support_contact.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/ruled_paper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../home/data/notifications_repository.dart';
import '../providers/address_provider.dart';
import '../providers/support_provider.dart';
import '../providers/wishlist_provider.dart';

class _MenuItem {
  /// Position the row had in the original single menu list. The row's test
  /// key (`profile_menu_<slot>_row`) is derived from it, so it must not change
  /// when rows move between groups.
  final int slot;
  final IconData icon;
  final String label;

  /// Count shown at the end of the row; 0 shows nothing.
  final int count;

  /// Draws [count] as a gold badge (something unread) rather than a quiet
  /// number.
  final bool countHighlight;
  final String? route;

  /// Takes precedence over [route] when set — for rows that do something other
  /// than navigate (Delete Account opens the deletion page in a browser).
  final VoidCallback? onTap;

  /// Tints the row red. Used for the destructive row so it reads as such
  /// without being buried.
  final bool destructive;

  const _MenuItem({
    required this.slot,
    required this.icon,
    required this.label,
    this.count = 0,
    this.countHighlight = false,
    this.route,
    this.onTap,
    this.destructive = false,
  });
}

class _MenuGroup {
  final String header;
  final List<_MenuItem> items;
  const _MenuGroup(this.header, this.items);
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
            style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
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

Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text("You'll be signed out of Carnet on this device."),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'Log out',
            style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(authProvider.notifier).signOut();
  if (!context.mounted) return;
  // Guest-first: drop the user back on home, not the legacy phone-entry
  // screen.
  context.go(AppRoutes.home);
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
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

    final groups = <_MenuGroup>[
      _MenuGroup('Shopping', [
        const _MenuItem(
          slot: 0,
          icon: Icons.inventory_2_outlined,
          label: 'My orders',
          route: AppRoutes.orders,
        ),
        _MenuItem(
          slot: 1,
          icon: Icons.favorite_border_rounded,
          label: 'Wishlist',
          count: wishlistCount,
          route: AppRoutes.wishlist,
        ),
        _MenuItem(
          slot: 2,
          icon: Icons.location_on_outlined,
          label: 'Saved addresses',
          count: addressCount,
          route: AppRoutes.addresses,
        ),
        _MenuItem(
          slot: 3,
          icon: Icons.notifications_none_rounded,
          label: 'Notifications',
          count: unread,
          countHighlight: unread > 0,
          route: AppRoutes.notifications,
        ),
      ]),
      const _MenuGroup('For schools & offices', [
        _MenuItem(
          slot: 4,
          icon: Icons.inventory_outlined,
          label: 'Bulk order',
          route: AppRoutes.bulkOrder,
        ),
        _MenuItem(
          slot: 5,
          icon: Icons.receipt_long_outlined,
          label: 'My bulk requests',
          route: AppRoutes.bulkRequests,
        ),
      ]),
      _MenuGroup('Support', [
        const _MenuItem(
          slot: 7,
          icon: Icons.help_outline_rounded,
          label: 'Help & support',
          route: AppRoutes.help,
        ),
        _MenuItem(
          slot: 8,
          icon: Icons.confirmation_number_outlined,
          label: 'My tickets',
          // Badged when support has replied to something the customer has
          // not opened yet.
          count: supportUnread,
          countHighlight: supportUnread > 0,
          route: AppRoutes.tickets,
        ),
        const _MenuItem(
          slot: 9,
          icon: Icons.info_outline_rounded,
          label: 'About Carnet',
          route: AppRoutes.about,
        ),
      ]),
    ];

    final media = MediaQuery.of(context);
    final bottomPad = media.padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Navy behind the top of the page, so pulling the list down past
            // its start reveals more header rather than bare canvas.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: media.padding.top + 220,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.headerGradient),
              ),
            ),
            SingleChildScrollView(
              child: RevealScope(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHeader(
                      name: user?.name,
                      email: user?.email,
                      phone: user?.phone,
                      signedIn: user != null,
                      cartCount: cartCount,
                      wishlistCount: wishlistCount,
                      addressCount: addressCount,
                    ),
                    ColoredBox(
                      color: AppColors.background,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          0,
                          AppSpacing.gutter,
                          bottomPad + AppSpacing.xxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                              child: const HhNetworkBanner(),
                            ),
                            for (var g = 0; g < groups.length; g++)
                              Reveal(
                                index: g,
                                child: HhListGroup(
                                  header: groups[g].header,
                                  margin: const EdgeInsets.only(
                                    top: AppSpacing.lg,
                                    bottom: AppSpacing.sm,
                                  ),
                                  children: [
                                    for (final item in groups[g].items)
                                      _MenuRow(
                                        key: Key('profile_menu_${item.slot}_row'),
                                        item: item,
                                      ),
                                  ],
                                ),
                              ),
                            Reveal(
                              index: groups.length,
                              child: HhListGroup(
                                header: 'Account',
                                margin: const EdgeInsets.only(
                                  top: AppSpacing.lg,
                                  bottom: AppSpacing.sm,
                                ),
                                children: [
                                  HhListRow(
                                    key: const Key('profile_logout_btn'),
                                    icon: Icons.logout_rounded,
                                    iconColor: AppColors.error,
                                    iconTint: AppColors.errorSurface,
                                    title: 'Log out',
                                    titleColor: AppColors.error,
                                    chevron: false,
                                    onTap: () => _confirmLogout(context, ref),
                                  ),
                                  _MenuRow(
                                    key: const Key('profile_menu_11_row'),
                                    item: _MenuItem(
                                      slot: 11,
                                      icon: Icons.person_remove_outlined,
                                      label: 'Delete account',
                                      destructive: true,
                                      onTap: () =>
                                          _confirmDeleteAccount(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            // Installed version (was a hardcoded "v1.0.0").
                            FutureBuilder<PackageInfo>(
                              future: PackageInfo.fromPlatform(),
                              builder: (_, snap) => Text(
                                snap.hasData
                                    ? 'Carnet v${snap.data!.version}'
                                    : 'Carnet',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodySm,
                              ),
                            ),
                          ],
                        ),
                      ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────

/// The navy hero: who is signed in, a way to edit it, and a few counts. Its
/// bottom edge is the paper sheet's rounded top, which the menu continues.
class _ProfileHeader extends StatelessWidget {
  final String? name;
  final String? email;
  final String? phone;
  final bool signedIn;
  final int cartCount;
  final int wishlistCount;
  final int addressCount;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.phone,
    required this.signedIn,
    required this.cartCount,
    required this.wishlistCount,
    required this.addressCount,
  });

  String get _initials => (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final canPop = GoRouter.of(context).canPop();
    final contact = [
      if ((email ?? '').isNotEmpty) email!,
      if ((phone ?? '').isNotEmpty) phone!,
    ];
    final faint = AppColors.textOnPrimary.withValues(alpha: 0.7);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Stack(
        children: [
          // Notebook ruling: the faint lines of a page, the brand's quiet motif.
          const Positioned.fill(child: RuledPaper()),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              top + AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.xxl + AppRadius.sheet,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      if (canPop) ...[
                        GlassIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          iconSize: 17,
                          size: 40,
                          tone: GlassTone.onNavy,
                          semanticLabel: 'Back',
                          onTap: () => context.pop(),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: Text(
                          'Profile',
                          style: AppTextStyles.titleLg.copyWith(
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                      ),
                      if (signedIn)
                        _HeaderPill(
                          key: const Key('profile_edit_profile_btn'),
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                          semanticLabel: 'Edit profile',
                          onTap: () => context.push(AppRoutes.editProfile),
                        )
                      else
                        _HeaderPill(
                          icon: Icons.login_rounded,
                          label: 'Sign in',
                          onTap: () => AuthInterceptSheet.show(
                            context,
                            heading: 'Sign in to view your profile',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    _Avatar(initials: _initials),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (name ?? '').trim().isNotEmpty
                                ? name!.trim()
                                : 'Welcome',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            // The customer's name is this screen's one serif
                            // headline, as the title is on the other tabs.
                            style: AppTextStyles.displayLg.copyWith(
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          if (signedIn)
                            for (final line in contact)
                              Text(
                                line,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMd.copyWith(
                                  fontSize: 13,
                                  color: faint,
                                ),
                              )
                          else
                            Text(
                              'Sign in to see your orders, wishlist and '
                              'saved addresses.',
                              style: AppTextStyles.bodyMd.copyWith(
                                fontSize: 13,
                                color: faint,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (signedIn) ...[
                  const SizedBox(height: AppSpacing.xl),
                  _StatsRow(
                    cart: cartCount,
                    wishlist: wishlistCount,
                    addresses: addressCount,
                  ),
                ],
              ],
            ),
          ),
          // The paper sheet's rounded top edge, overlapping the header.
          Positioned(
            left: 0,
            right: 0,
            bottom: -0.5,
            height: AppRadius.sheet + 0.5,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.sheet),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Initials in gold on a navy disc, inside a thin gold ring.
class _Avatar extends StatelessWidget {
  final String initials;
  const _Avatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.85),
          width: 1.5,
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryLight,
        ),
        alignment: Alignment.center,
        child: initials.isEmpty
            ? const Icon(
                Icons.person_rounded,
                size: 30,
                color: AppColors.accent,
              )
            : Text(
                initials,
                style: AppTextStyles.displayMd.copyWith(
                  color: AppColors.accent,
                  fontSize: 22,
                  letterSpacing: 0,
                ),
              ),
      ),
    );
  }
}

/// A frosted pill on the navy header ("Edit", "Sign in").
class _HeaderPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? semanticLabel;
  final VoidCallback onTap;

  const _HeaderPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.94,
        child: Glass(
          tone: GlassTone.onNavy,
          blur: 16,
          borderRadius: BorderRadius.circular(AppRadius.full),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: AppColors.accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 13,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three counts set straight on the navy, divided by faint rules.
class _StatsRow extends StatelessWidget {
  final int cart;
  final int wishlist;
  final int addresses;

  const _StatsRow({
    required this.cart,
    required this.wishlist,
    required this.addresses,
  });

  @override
  Widget build(BuildContext context) {
    final rule = Container(
      width: 1,
      height: 28,
      color: AppColors.textOnPrimary.withValues(alpha: 0.12),
    );
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.textOnPrimary.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _Stat(value: cart, label: 'In cart')),
          rule,
          Expanded(child: _Stat(value: wishlist, label: 'Wishlist')),
          rule,
          Expanded(child: _Stat(value: addresses, label: 'Addresses')),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: AppTextStyles.priceMd.copyWith(
            fontSize: 18,
            color: AppColors.textOnPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.bodySm.copyWith(
            fontSize: 11.5,
            color: AppColors.textOnPrimary.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Menu
// ─────────────────────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final _MenuItem item;
  const _MenuRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final count = item.count;
    final Widget? trailing = count <= 0
        ? null
        : item.countHighlight
            ? CountBadge(count: count)
            : Text(
                '$count',
                style: AppTextStyles.bodyMd.copyWith(
                  fontSize: 13.5,
                  color: AppColors.textTertiary,
                ),
              );
    return HhListRow(
      icon: item.icon,
      iconColor: item.destructive ? AppColors.error : null,
      iconTint: item.destructive ? AppColors.errorSurface : null,
      title: item.label,
      titleColor: item.destructive ? AppColors.error : null,
      trailing: trailing,
      chevron: !item.destructive,
      onTap: item.onTap ??
          (item.route != null ? () => context.push(item.route!) : null),
    );
  }
}
