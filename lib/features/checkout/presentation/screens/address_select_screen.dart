import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_checkout_stepper.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Select Delivery Address', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            key: const Key('address_select_deliver_btn'),
            label: 'Deliver to Selected Address',
            isLoading: ref.watch(_quotingProvider),
            onTap: selected == null ? null : () => _continue(context, ref),
          ),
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
                label: 'Add Address',
                fullWidth: false,
                onTap: () => context.push(AppRoutes.addAddress),
              ),
              loading: (_) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: 2,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, __) => const HhShimmerBox(height: 130),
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
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    for (var i = 0; i < list.length; i++) ...[
                      _AddressTile(
                        key: Key('address_select_item_${i}_tile'),
                        a: list[i],
                        selected: list[i].id == selected,
                        onTap: () => ref
                            .read(checkoutProvider.notifier)
                            .selectAddress(list[i]),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                    ],
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const Key('address_select_add_new_btn'),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: () => context.push(AppRoutes.addAddress),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md + 2),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                size: 20,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Add New Address',
                                style: AppTextStyles.labelLg.copyWith(
                                  fontSize: 14,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      onTap: onTap,
      border: selected
          ? const Border(left: BorderSide(color: AppColors.primary, width: 3))
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.stroke,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 2,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        a.type,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 10,
                          color: selected
                              ? AppColors.textOnPrimary
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (a.estimatedDelivery != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSurface,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 10,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              a.estimatedDelivery!,
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 10,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: a.name,
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: '   •  ${a.phone}',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _fullAddress,
                  style: AppTextStyles.bodyMd.copyWith(
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
