import 'package:flutter/material.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_intercept_sheet.dart';
import '../../../checkout/presentation/providers/checkout_provider.dart';
import '../../domain/cart_models.dart';
import '../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'My Cart '),
              TextSpan(
                text: cart.maybeWhen(
                  data: (d) => '(${d.itemCount} items)',
                  orElse: () => '',
                ),
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 14,
                ),
              ),
            ],
            style: AppTextStyles.titleLg,
          ),
        ),
      ),
      body: HhNetworkAware(child: AsyncStateView<CartData>(
        value: cart,
        loading: (_) => const _CartShimmer(),
        onRetry: () => ref.read(cartProvider.notifier).refresh(),
        isEmpty: (d) => d.isEmpty,
        emptyIcon: Icons.shopping_cart_outlined,
        emptyTitle: 'Your cart is empty',
        emptyMessage: 'Browse the catalogue and add items to get started.',
        emptyAction: AppButton(
          label: 'Browse Products',
          fullWidth: false,
          onTap: () => context.go(AppRoutes.home),
        ),
        data: (data) => _CartBody(data: data),
      )),
    );
  }
}

class _CartShimmer extends StatelessWidget {
  const _CartShimmer();
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemBuilder: (_, __) => HhCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: const [
            HhShimmerBox(width: 76, height: 76),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HhShimmerBox(width: 80, height: 10),
                  SizedBox(height: 6),
                  HhShimmerBox(width: double.infinity, height: 14),
                  SizedBox(height: 6),
                  HhShimmerBox(width: 120, height: 12),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      HhShimmerBox(width: 60, height: 16),
                      Spacer(),
                      HhShimmerBox(width: 90, height: 28),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemCount: 3,
    );
  }
}

class _CartBody extends ConsumerWidget {
  final CartData data;
  const _CartBody({required this.data});

  Future<void> _onUpdate(
    WidgetRef ref,
    BuildContext context,
    String itemId,
    int qty,
  ) async {
    final res = await ref.read(cartProvider.notifier).updateQty(itemId, qty);
    res.fold((f) => _toast(context, f.message), (_) {});
  }

  /// Returns true when the line was removed.
  Future<bool> _onRemove(
    WidgetRef ref,
    BuildContext context,
    String itemId,
  ) async {
    final res = await ref.read(cartProvider.notifier).remove(itemId);
    return res.fold((f) {
      if (context.mounted) _toast(context, f.message);
      return false;
    }, (_) => true);
  }

  Future<void> _removeCoupon(WidgetRef ref, BuildContext context) async {
    final res = await ref.read(cartProvider.notifier).removeCoupon();
    res.fold((f) => _toast(context, f.message), (_) {});
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.read(cartProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                for (var i = 0; i < data.items.length; i++) ...[
                  _CartTile(
                    key: Key('cart_item_${i}_tile'),
                    item: data.items[i],
                    index: i,
                    onInc: () => _onUpdate(
                      ref,
                      context,
                      data.items[i].id,
                      data.items[i].qty + 1,
                    ),
                    onDec: () {
                      // At qty 1 the minus button removes the line entirely
                      // (so the last item can empty the cart); otherwise it
                      // just decrements.
                      if (data.items[i].qty <= 1) {
                        _onRemove(ref, context, data.items[i].id);
                      } else {
                        _onUpdate(
                          ref,
                          context,
                          data.items[i].id,
                          data.items[i].qty - 1,
                        );
                      }
                    },
                    onRemove: () => _onRemove(ref, context, data.items[i].id),
                  ),
                  if (i < data.items.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
                const _CouponNoticeBanner(),
                _CouponRow(
                  appliedCode: data.summary.appliedCouponCode,
                  onRemove: () => _removeCoupon(ref, context),
                ),
                const SizedBox(height: AppSpacing.md),
                _PriceCard(summary: data.summary),
              ],
            ),
          ),
        ),
        _BottomBar(
          total: data.summary.total,
          onCheckout: () async {
            // Auth-gate the checkout (Rule 11). Guests get the intercept sheet;
            // after sign-in the merged cart loads automatically and we proceed.
            if (ref.read(authProvider).isGuest) {
              final ok = await AuthInterceptSheet.show(
                context,
                heading: 'Sign in to checkout',
              );
              if (!ok || !context.mounted) return;
            }
            ref.read(checkoutProvider.notifier).reset();
            if (!context.mounted) return;
            context.push(AppRoutes.addressSelect);
          },
        ),
      ],
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartLine item;
  final int index;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final Future<bool> Function() onRemove;
  const _CartTile({
    super.key,
    required this.item,
    required this.index,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('cart_line_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.errorSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      // Remove on the server first; if that fails the line slides back
      // instead of vanishing while still being charged.
      confirmDismiss: (_) => onRemove(),
      child: HhCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            HhProductPlaceholder(
              label: item.brand.toUpperCase(),
              imageUrl: item.thumbnail,
              width: 76,
              height: 76,
              labelFontSize: 8,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.brand.toUpperCase(),
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 10.5,
                      color: AppColors.textTertiary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.name,
                    style: AppTextStyles.labelMd.copyWith(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.variantLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.variantLabel!,
                      style: AppTextStyles.bodySm.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.format(item.lineTotal),
                        style: AppTextStyles.priceMd.copyWith(fontSize: 15),
                      ),
                      const Spacer(),
                      HhStepper(
                        key: Key('cart_item_${index}_stepper'),
                        value: item.qty,
                        size: 28,
                        onIncrement: onInc,
                        onDecrement: onDec,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when a coupon the customer had applied stopped qualifying (e.g. they
/// lowered a quantity below its minimum order) and the server removed it.
/// Stays until dismissed or another coupon is applied.
class _CouponNoticeBanner extends ConsumerWidget {
  const _CouponNoticeBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(couponNoticeProvider);
    if (notice == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        key: const Key('cart_coupon_notice'),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm + 2,
          AppSpacing.xs,
          AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.warningSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${notice.code} was removed',
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notice.message,
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
              onPressed: () =>
                  ref.read(cartProvider.notifier).dismissCouponNotice(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CouponRow extends StatelessWidget {
  final String? appliedCode;
  final VoidCallback onRemove;
  const _CouponRow({this.appliedCode, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final applied = appliedCode?.isNotEmpty == true;
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      border: Border.all(color: AppColors.accent, width: 1),
      shadow: const [],
      onTap: applied ? null : () => context.push(AppRoutes.coupon),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: AppColors.accent,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  applied ? '$appliedCode applied' : 'Apply Coupon',
                  style: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
                ),
                Text(
                  applied
                      ? 'Tap remove to clear this coupon'
                      : 'View all available offers',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          if (applied)
            TextButton(
              onPressed: onRemove,
              child: Text(
                'Remove',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.error,
                  fontSize: 12,
                ),
              ),
            )
          else
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final CartSummary summary;
  const _PriceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row('Subtotal', CurrencyFormatter.format(summary.subtotal)),
          _row(
            'Delivery',
            summary.delivery == 0
                ? 'FREE'
                : CurrencyFormatter.format(summary.delivery),
            color: summary.delivery == 0 ? AppColors.success : null,
          ),
          if (summary.discount > 0)
            _row(
              'Coupon${summary.appliedCouponCode != null ? ' (${summary.appliedCouponCode})' : ''}',
              '− ${CurrencyFormatter.format(summary.discount)}',
              color: AppColors.success,
            ),
            // GST is inside the total, not added to it — so this reads as
            // information, in the muted style, not as another charge.
            if (summary.tax.isVisible)
              _row(
                summary.tax.label,
                CurrencyFormatter.precise(summary.tax.amount),
                color: AppColors.textTertiary,
              ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(height: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Total',
                style: AppTextStyles.labelLg.copyWith(fontSize: 14),
              ),
              const Spacer(),
              Text(
                CurrencyFormatter.format(summary.total),
                style: AppTextStyles.priceMd.copyWith(
                  fontSize: 18,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          if (summary.estimatedDelivery != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 14,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Estimated delivery: ${summary.estimatedDelivery}',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 11.5,
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String k, String v, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(k, style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
        const Spacer(),
        Text(
          v,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 13,
            color: color ?? AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _BottomBar extends StatelessWidget {
  final num total;
  final VoidCallback onCheckout;
  const _BottomBar({required this.total, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total', style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
              Text(
                CurrencyFormatter.format(total),
                style: AppTextStyles.priceMd.copyWith(fontSize: 18),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppButton(
              key: const Key('cart_proceed_checkout_btn'),
              label: 'Proceed to Checkout →',
              onTap: total > 0 ? onCheckout : null,
            ),
          ),
        ],
      ),
    );
  }
}
