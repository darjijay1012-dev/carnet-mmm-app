import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_checkout_stepper.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../cart/domain/cart_models.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../orders/data/orders_repository.dart';
import '../../../profile/domain/address_models.dart';
import '../../../profile/presentation/providers/address_provider.dart';
import '../providers/checkout_provider.dart';

/// True while the quote request is in flight. The first request after the
/// server sleeps can take up to a minute; without this, repeat taps each push
/// another Payment screen.
final _quotingProvider = StateProvider.autoDispose<bool>((_) => false);

class AddressSelectScreen extends ConsumerWidget {
  const AddressSelectScreen({super.key});

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    if (ref.read(_quotingProvider)) return;
    final addr = ref.read(checkoutProvider).address;
    if (addr == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an address')));
      return;
    }
    // Fetch a fresh quote against the selected address.
    ref.read(_quotingProvider.notifier).state = true;
    final quoteRes = await ref
        .read(ordersRepositoryProvider)
        .quote(
          addressId: addr.id,
          couponCode: ref.read(checkoutProvider).couponCode,
        );
    if (!context.mounted) return;
    ref.read(_quotingProvider.notifier).state = false;
    quoteRes.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (q) {
        ref.read(checkoutProvider.notifier).applyQuote(q);
        // A coupon that no longer applies is removed by the server rather than
        // blocking checkout (it used to fail here with "Minimum order ₹499
        // required"). Say so, and re-sync the cart, which lost it too.
        final notice = CouponNotice.fromJson(q['couponNotice']);
        if (notice != null) {
          ref.read(couponNoticeProvider.notifier).state = notice;
          // invalidate (not refresh) keeps the current cart visible while it
          // reloads, so the payment screen never flashes an empty cart.
          ref.invalidate(cartProvider);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('${notice.code} removed: ${notice.message}'),
              ),
            );
        }
        context.push(AppRoutes.payment);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);
    final selected = ref.watch(checkoutProvider).address?.id;
    // Content scrolls under the frosted action bar; leave room to clear it.
    final bottomPad = MediaQuery.paddingOf(context).bottom + 96;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      appBar: const HhAppBar(title: 'Delivery address'),
      bottomNavigationBar: HhStickyBar(
        child: AppButton(
          key: const Key('address_select_deliver_btn'),
          label: 'Deliver to this address',
          isLoading: ref.watch(_quotingProvider),
          onTap: selected == null ? null : () => _continue(context, ref),
        ),
      ),
      body: Column(
        children: [
          const HhCheckoutStepper(activeIndex: 0),
          Expanded(
            child: AsyncStateView<List<Address>>(
              value: addresses,
              onRetry: () => ref.read(addressesProvider.notifier).refresh(),
              isEmpty: (l) => l.isEmpty,
              emptyIcon: Icons.location_off_outlined,
              emptyTitle: 'No saved addresses',
              emptyMessage: 'Add an address to continue checkout.',
              emptyAction: AppButton(
                label: 'Add address',
                fullWidth: false,
                size: AppButtonSize.medium,
                leadingIcon: const Icon(Icons.add_rounded),
                onTap: () => context.push(AppRoutes.addAddress),
              ),
              loading: (_) => ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                ),
                itemCount: 2,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, _) => const _AddressSkeleton(),
              ),
              data: (list) {
                // Auto-pick default if nothing chosen yet.
                if (selected == null) {
                  final def = list.firstWhere(
                    (a) => a.isDefault,
                    orElse: () => list.first,
                  );
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) =>
                        ref.read(checkoutProvider.notifier).selectAddress(def),
                  );
                }
                return RevealScope(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.sm,
                      AppSpacing.gutter,
                      bottomPad,
                    ),
                    children: [
                      Reveal(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            4,
                            0,
                            0,
                            AppSpacing.md,
                          ),
                          child: Text(
                            'Saved addresses',
                            style: AppTextStyles.titleLg.copyWith(
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                      for (var i = 0; i < list.length; i++) ...[
                        Reveal(
                          index: i + 1 > 8 ? 8 : i + 1,
                          child: _AddressTile(
                            key: Key('address_select_item_${i}_tile'),
                            a: list[i],
                            selected: list[i].id == selected,
                            onTap: () => ref
                                .read(checkoutProvider.notifier)
                                .selectAddress(list[i]),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Reveal(
                        index: list.length + 1 > 8 ? 8 : list.length + 1,
                        child: _AddNewCard(
                          onTap: () => context.push(AppRoutes.addAddress),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A saved address as a selectable white card. Selected: navy edge, a navy
/// radio and a faint navy tint.
class _AddressTile extends StatelessWidget {
  final Address a;
  final bool selected;
  final VoidCallback onTap;
  const _AddressTile({
    super.key,
    required this.a,
    required this.selected,
    required this.onTap,
  });

  String get _fullAddress {
    final parts = [
      a.line1,
      if (a.line2 != null) a.line2,
      '${a.city} – ${a.pincode}',
      a.state,
    ].where((e) => (e ?? '').isNotEmpty).join(', ');
    return parts;
  }

  IconData get _typeIcon => switch (a.type) {
        'Office' => Icons.work_outline_rounded,
        'Other' => Icons.place_outlined,
        _ => Icons.home_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xl);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: PressableScale(
        pressedScale: 0.985,
        child: AnimatedContainer(
          duration: AppMotion.base,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(
                    AppColors.primarySurface.withValues(alpha: 0.5),
                    AppColors.surface,
                  )
                : AppColors.surface,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected ? null : AppShadows.soft,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _TypeTag(icon: _typeIcon, label: a.type),
                              if (a.isDefault) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Default',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.accentDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                              // No per-address "Delivers Tomorrow" chip: it
                              // was the same fixed text for every pincode.
                              // Delivery dates are set per order by the store
                              // (admin panel).
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            a.name,
                            style: AppTextStyles.labelLg.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _fullAddress,
                            style: AppTextStyles.bodyMd.copyWith(
                              fontSize: 13.5,
                            ),
                          ),
                          if (a.phone.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.call_outlined,
                                  size: 14,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  a.phone,
                                  style: AppTextStyles.bodySm.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _Radio(selected: selected),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Address type ("Home", "Office") with its glyph, as a small quiet pill.
class _TypeTag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TypeTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  final bool selected;
  const _Radio({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.stroke,
          width: selected ? 1.8 : 1.5,
        ),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: AppMotion.base,
        curve: AppMotion.spring,
        child: Center(
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Add new address" as a dashed outline — a slot waiting to be filled.
class _AddNewCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AddNewCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xl);
    return Semantics(
      button: true,
      label: 'Add new address',
      excludeSemantics: true,
      child: PressableScale(
        pressedScale: 0.985,
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(radius: AppRadius.xl),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const Key('address_select_add_new_btn'),
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lg + 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'Add new address',
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final double radius;
  const _DashedBorderPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 6.0;
    const gap = 5.0;
    final paint = Paint()
      ..color = AppColors.stroke
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.7),
      Radius.circular(radius),
    );
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.radius != radius;
}

/// Loading placeholder shaped like an address card.
class _AddressSkeleton extends StatelessWidget {
  const _AddressSkeleton();

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(
                  width: 70,
                  height: 24,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                const SizedBox(height: AppSpacing.md),
                const HhShimmerBox(width: 140, height: 15),
                const SizedBox(height: 8),
                const HhShimmerBox(height: 12),
                const SizedBox(height: 6),
                const HhShimmerBox(width: 180, height: 12),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          HhShimmerBox(
            width: 22,
            height: 22,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ],
      ),
    );
  }
}
