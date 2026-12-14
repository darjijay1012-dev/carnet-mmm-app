import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_list_group.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_stepper.dart';
import '../../../../core/widgets/reveal.dart';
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
    final count = cart.valueOrNull?.itemCount ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: 'Your cart',
        subtitle: count > 0 ? '$count ${count == 1 ? 'item' : 'items'}' : null,
        glass: false,
        // A tab root: back only when the cart was opened on top of something.
        showBack: GoRouter.of(context).canPop(),
      ),
      body: HhNetworkAware(
        child: AsyncStateView<CartData>(
          value: cart,
          loading: (_) => const _CartShimmer(),
          onRetry: () => ref.read(cartProvider.notifier).refresh(),
          isEmpty: (d) => d.isEmpty,
          emptyIcon: Icons.shopping_bag_outlined,
          emptyTitle: 'Your cart is empty',
          emptyMessage: 'Browse the catalogue and add items to get started.',
          emptyAction: AppButton(
            label: 'Browse products',
            fullWidth: false,
            trailingIcon: const Icon(Icons.arrow_forward_rounded),
            onTap: () => context.go(AppRoutes.home),
          ),
          data: (data) => _CartBody(data: data),
        ),
      ),
    );
  }
}

class _CartShimmer extends StatelessWidget {
  const _CartShimmer();
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      itemBuilder: (_, _) => const Row(
        children: [
          HhShimmerBox(
            width: 88,
            height: 88,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(width: 60, height: 10),
                SizedBox(height: 8),
                HhShimmerBox(width: double.infinity, height: 14),
                SizedBox(height: 16),
                Row(
                  children: [
                    HhShimmerBox(width: 64, height: 16),
                    Spacer(),
                    HhShimmerBox(
                      width: 96,
                      height: 34,
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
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
    final inset = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => ref.read(cartProvider.notifier).refresh(),
          child: RevealScope(
            child: ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                inset + 120,
              ),
              children: [
                for (var i = 0; i < data.items.length; i++) ...[
                  Reveal(
                    index: math.min(i, 6),
                    child: _CartTile(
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
                  ),
                  if (i < data.items.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(height: 1),
                    ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                const _CouponNoticeBanner(),
                Reveal(
                  index: math.min(data.items.length, 6),
                  child: _CouponRow(
                    appliedCode: data.summary.appliedCouponCode,
                    saved: data.summary.discount,
                    onRemove: () => _removeCoupon(ref, context),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Reveal(
                  index: math.min(data.items.length + 1, 7),
                  child: _PriceCard(summary: data.summary),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Secure checkout',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: inset + AppSpacing.sm,
          child: _CheckoutBar(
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
    final discounted = item.mrp > item.unitPrice;
    return Dismissible(
      key: ValueKey('cart_line_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.errorSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Remove',
              style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          ],
        ),
      ),
      // Remove on the server first; if that fails the line slides back
      // instead of vanishing while still being charged.
      confirmDismiss: (_) => onRemove(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.divider),
            ),
            child: HhProductPlaceholder(
              label: item.brand,
              imageUrl: item.thumbnail,
              width: 88,
              height: 88,
              borderRadius: BorderRadius.circular(AppRadius.lg - 1),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.brand.toUpperCase(),
                  style: AppTextStyles.eyebrow.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.name,
                  style: AppTextStyles.labelLg.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.variantLabel != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.variantLabel!,
                    style: AppTextStyles.bodySm.copyWith(fontSize: 12),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedSwitcher(
                            duration: AppMotion.base,
                            child: Text(
                              CurrencyFormatter.format(item.lineTotal),
                              key: ValueKey(item.lineTotal),
                              style: AppTextStyles.priceMd,
                            ),
                          ),
                          if (item.qty > 1 || discounted)
                            Text.rich(
                              TextSpan(
                                children: [
                                  if (item.qty > 1)
                                    TextSpan(
                                      text:
                                          '${CurrencyFormatter.format(item.unitPrice)} each ',
                                    ),
                                  if (discounted)
                                    TextSpan(
                                      text: CurrencyFormatter.format(item.mrp),
                                      style: const TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                ],
                              ),
                              style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                    HhStepper(
                      key: Key('cart_item_${index}_stepper'),
                      value: item.qty,
                      removeAtMin: true,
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
    return AnimatedSize(
      duration: AppMotion.base,
      curve: AppMotion.emphasized,
      child: notice == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                key: const Key('cart_coupon_notice'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningSurface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.warningDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${notice.code} was removed',
                            style: AppTextStyles.labelLg.copyWith(fontSize: 13.5),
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
            ),
    );
  }
}

/// "Promo code … Apply": opens the coupon list, or shows the applied code
/// with what it saved and a way to remove it.
class _CouponRow extends StatelessWidget {
  final String? appliedCode;
  final num saved;
  final VoidCallback onRemove;
  const _CouponRow({
    this.appliedCode,
    required this.saved,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final applied = appliedCode?.isNotEmpty == true;
    return Semantics(
      button: !applied,
      label: applied ? 'Coupon $appliedCode applied' : 'Apply a coupon',
      child: PressableScale(
        pressedScale: 0.985,
        onTap: applied ? null : () => context.push(AppRoutes.coupon),
        child: AnimatedContainer(
          key: const Key('cart_coupon_row'),
          duration: AppMotion.base,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: applied ? AppColors.successSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: applied
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.divider,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: applied ? AppColors.surface : AppColors.accentSurface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  applied ? Icons.check_rounded : Icons.local_offer_outlined,
                  color: applied ? AppColors.success : AppColors.accentDark,
                  size: 19,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applied ? '$appliedCode applied' : 'Promo code',
                      style: AppTextStyles.labelLg,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      applied
                          ? (saved > 0
                              ? 'You save ${CurrencyFormatter.format(saved)} on this order'
                              : 'Coupon added to this order')
                          : 'See offers available for your cart',
                      style: AppTextStyles.bodySm.copyWith(
                        fontSize: 12,
                        color: applied ? AppColors.success : AppColors.textTertiary,
                      ),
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
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Text(
                    'Apply',
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.accentDark,
                      fontSize: 13.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final CartSummary summary;
  const _PriceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HhKeyValueRow(
            label: 'Subtotal',
            value: CurrencyFormatter.format(summary.subtotal),
          ),
          HhKeyValueRow(
            label: 'Delivery',
            value: summary.delivery == 0
                ? 'Free'
                : CurrencyFormatter.format(summary.delivery),
            valueColor: summary.delivery == 0 ? AppColors.success : null,
          ),
          if (summary.discount > 0)
            HhKeyValueRow(
              label:
                  'Coupon${summary.appliedCouponCode != null ? ' (${summary.appliedCouponCode})' : ''}',
              value: '− ${CurrencyFormatter.format(summary.discount)}',
              valueColor: AppColors.success,
            ),
          // GST is inside the total, not added to it — so this reads as
          // information, in the muted style, not as another charge.
          if (summary.tax.isVisible)
            HhKeyValueRow(
              label: summary.tax.label,
              value: CurrencyFormatter.precise(summary.tax.amount),
              valueColor: AppColors.textTertiary,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Divider(height: 1),
          ),
          HhKeyValueRow(
            label: 'Total',
            value: CurrencyFormatter.format(summary.total),
            emphasize: true,
          ),
          // No "Estimated delivery" here: the backend sent a fixed
          // "Tomorrow by 8 PM" for every cart. The store sets each order's
          // delivery date from the admin panel; it shows on the order.
        ],
      ),
    );
  }
}

/// Floating frosted checkout bar, sitting just above the tab dock.
class _CheckoutBar extends StatelessWidget {
  final num total;
  final VoidCallback onCheckout;
  const _CheckoutBar({required this.total, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Glass(
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      color: AppColors.glassFillStrong,
      shadow: AppShadows.float,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm + 2,
        AppSpacing.sm + 2,
        AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
              ),
              AnimatedSwitcher(
                duration: AppMotion.base,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.35),
                      end: Offset.zero,
                    ).animate(a),
                    child: c,
                  ),
                ),
                child: Text(
                  CurrencyFormatter.format(total),
                  key: ValueKey(total),
                  style: AppTextStyles.priceLg.copyWith(fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppButton(
              key: const Key('cart_proceed_checkout_btn'),
              label: 'Checkout',
              trailingIcon: const Icon(Icons.arrow_forward_rounded),
              onTap: total > 0 ? onCheckout : null,
            ),
          ),
        ],
      ),
    );
  }
}
