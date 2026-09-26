import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_checkout_stepper.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../app_config/domain/app_config_models.dart';
import '../../../app_config/presentation/providers/app_config_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../orders/data/orders_repository.dart';
import '../../../orders/domain/order_models.dart';
import '../../data/razorpay_service.dart';
import '../providers/checkout_provider.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _placing = false;
  String? _errorMessage;
  RazorpayCheckout? _pendingCheckout;
  String? _pendingOrderId;

  /// Move the selection off a method the store no longer accepts.
  ///
  /// The checkout provider defaults to online, so a COD-only store would
  /// otherwise open this screen with an invisible method selected and the
  /// customer would hit a server rejection on a card they never saw.
  void _reconcileSelection(PaymentConfig pay, num total) {
    final selected = ref.read(checkoutProvider).method;
    final codOk = !pay.codHidden && pay.codAllowedFor(total);
    final onlineOk = !pay.onlineHidden && pay.onlineEnabled;

    PaymentMethod? target;
    if (selected == PaymentMethod.cod && !codOk && onlineOk) {
      target = PaymentMethod.online;
    } else if (selected == PaymentMethod.online && !onlineOk && codOk) {
      target = PaymentMethod.cod;
    }
    if (target == null) return;

    // Deferred: this runs during build, and the provider notifies listeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(checkoutProvider.notifier).selectMethod(target!);
    });
  }

  Future<void> _placeOrder() async {
    final checkout = ref.read(checkoutProvider);
    final address = checkout.address;
    if (address == null) {
      setState(() => _errorMessage = 'Select a delivery address first');
      return;
    }
    final cart = ref.read(cartProvider).valueOrNull;
    if (cart == null || cart.isEmpty) {
      setState(() => _errorMessage = 'Your cart is empty');
      return;
    }
    final cfg = ref.read(appConfigProvider).valueOrNull;
    final pay = cfg?.payments;
    if (pay != null) {
      if (checkout.method == PaymentMethod.cod &&
          !pay.codAllowedFor(cart.summary.total)) {
        setState(() => _errorMessage = pay.codReasonFor(cart.summary.total));
        return;
      }
      if (checkout.method == PaymentMethod.online && !pay.onlineEnabled) {
        setState(() => _errorMessage = pay.onlineDisabledMessage ??
            'Online payment is unavailable right now.');
        return;
      }
    }
    setState(() {
      _placing = true;
      _errorMessage = null;
    });
    ref.read(checkoutProvider.notifier).setPlacing(true);
    final res = await ref.read(ordersRepositoryProvider).placeOrder(
          PlaceOrderRequest(
            addressId: address.id,
            couponCode: checkout.couponCode,
            paymentMethod: checkout.method == PaymentMethod.cod ? 'cod' : 'online',
          ),
        );
    if (!mounted) return;
    res.fold(
      (f) {
        setState(() {
          _placing = false;
          _errorMessage = f.message;
        });
        ref.read(checkoutProvider.notifier).setError(f.message);
        // The store owner can flip payment modes between this screen loading
        // and the order being submitted. Re-read /config so the cards reflect
        // what the server just enforced instead of showing a stale option.
        if (f.code == 'COD_UNAVAILABLE' || f.code == 'ONLINE_PAYMENT_UNAVAILABLE') {
          ref.invalidate(appConfigProvider);
        }
      },
      (placed) {
        if (placed.razorpay != null) {
          _pendingCheckout = placed.razorpay;
          _pendingOrderId = placed.order.id;
          _openRazorpay(placed.razorpay!, placed.order.id);
        } else {
          // COD path — cart is already cleared server-side.
          ref.read(cartProvider.notifier).refresh();
          ref.read(checkoutProvider.notifier).setPlacedOrder(placed.order.id);
          context.go('${AppRoutes.codConfirm}?orderId=${placed.order.id}');
        }
      },
    );
  }

  void _openRazorpay(RazorpayCheckout co, String orderId) {
    final svc = ref.read(razorpayServiceProvider);
    svc.open(
      co,
      onSuccess: (resp) => _onRzpSuccess(resp, orderId),
      onError: _onRzpError,
      onWallet: _onRzpWallet,
      description: 'Order $orderId',
    );
    // Show processing screen with order id while Razorpay is open
    context.push('${AppRoutes.processing}?orderId=$orderId');
  }

  void _onRzpSuccess(PaymentSuccessResponse resp, String orderId) {
    if (!mounted) return;
    ref.read(cartProvider.notifier).refresh();
    ref.read(checkoutProvider.notifier).setPlacedOrder(orderId);
    setState(() => _placing = false);
    // Navigate to confirmation; processing screen will be replaced.
    context.go('${AppRoutes.confirmation}?orderId=$orderId');
  }

  void _onRzpError(PaymentFailureResponse resp) {
    if (!mounted) return;
    setState(() {
      _placing = false;
      _errorMessage = resp.message ?? 'Payment failed. Please try again.';
    });
    ref.read(checkoutProvider.notifier).setError(_errorMessage!);
    // Pop the processing screen and remain on payment screen for retry.
    if (context.canPop()) context.pop();
  }

  void _onRzpWallet(ExternalWalletResponse resp) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${resp.walletName ?? 'wallet'}…')),
    );
  }

  void _retryRazorpay() {
    final co = _pendingCheckout;
    final id = _pendingOrderId;
    if (co == null || id == null) return;
    setState(() {
      _placing = true;
      _errorMessage = null;
    });
    _openRazorpay(co, id);
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider).valueOrNull;
    final checkout = ref.watch(checkoutProvider);
    final cfg = ref.watch(appConfigProvider).valueOrNull;
    final addr = checkout.address;
    final total = cart?.summary.total ?? 0;

    // Absent config = both methods offered. A failed /config must never leave
    // the customer unable to order.
    final pay = cfg?.payments ?? const PaymentConfig();
    final codAllowed = pay.codAllowedFor(total);
    final codReason = pay.codReasonFor(total);
    // Hidden vs disabled: a store-wide mode switch removes the card entirely,
    // because a permanently greyed-out option reads as a bug. An order-value
    // limit leaves it visible-but-disabled with the reason, since the customer
    // can act on that by changing the basket.
    final showCod = !pay.codHidden;
    final showOnline = !pay.onlineHidden && pay.onlineEnabled;
    _reconcileSelection(pay, total);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Payment', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.errorSurface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.error, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              if (_pendingCheckout != null && _errorMessage != null) ...[
                AppButton(
                  key: const Key('payment_retry_btn'),
                  label: 'Retry Payment',
                  variant: AppButtonVariant.secondary,
                  onTap: _retryRazorpay,
                ),
                const SizedBox(height: 6),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline_rounded,
                      size: 12, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('Secure Checkout',
                      style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                key: const Key('payment_place_order_btn'),
                label: _placing
                    ? 'Placing…'
                    : 'Place Order — ${CurrencyFormatter.format(total)}',
                onTap: (_placing || addr == null || total <= 0)
                    ? null
                    : _placeOrder,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          const HhCheckoutStepper(activeIndex: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (addr != null)
                  HhCard(
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'DELIVERING TO',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 11,
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => context.pop(),
                              child: Text('Change',
                                  style: AppTextStyles.labelMd.copyWith(
                                    fontSize: 12,
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${addr.name} · ${addr.type}',
                            style: AppTextStyles.labelMd.copyWith(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          [addr.line1, addr.city, addr.pincode, addr.state]
                              .where((e) => e.isNotEmpty)
                              .join(', '),
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm + 2),
                if (cart != null)
                  HhCard(
                    padding: const EdgeInsets.all(AppSpacing.md + 2),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 100,
                              height: 40,
                              child: Stack(
                                children: [
                                  for (var i = 0;
                                      i < cart.items.length.clamp(0, 3);
                                      i++)
                                    Positioned(
                                      left: i * 30.0,
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: AppColors.surface,
                                              width: 2),
                                          borderRadius: BorderRadius.circular(
                                              AppRadius.sm),
                                        ),
                                        child: HhProductPlaceholder(
                                          label: cart.items[i].brand,
                                          imageUrl: cart.items[i].thumbnail,
                                          labelFontSize: 6,
                                          borderRadius: BorderRadius.circular(
                                              AppRadius.sm - 2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Text('${cart.itemCount} item(s)',
                                style: AppTextStyles.labelMd
                                    .copyWith(fontSize: 12)),
                          ],
                        ),
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Divider(height: 1),
                        ),
                        _line('Subtotal',
                            CurrencyFormatter.format(cart.summary.subtotal)),
                        _line(
                          'Delivery',
                          cart.summary.delivery == 0
                              ? 'FREE'
                              : CurrencyFormatter.format(cart.summary.delivery),
                          color: cart.summary.delivery == 0
                              ? AppColors.success
                              : null,
                        ),
                        if (cart.summary.discount > 0)
                          _line(
                            'Coupon${cart.summary.appliedCouponCode != null ? ' (${cart.summary.appliedCouponCode})' : ''}',
                            '− ${CurrencyFormatter.format(cart.summary.discount)}',
                            color: AppColors.success,
                          ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xs + 2),
                          child: Divider(height: 1),
                        ),
                        Row(
                          children: [
                            Text('Total',
                                style: AppTextStyles.labelLg
                                    .copyWith(fontSize: 14)),
                            const Spacer(),
                            Text(CurrencyFormatter.format(cart.summary.total),
                                style: AppTextStyles.priceMd
                                    .copyWith(fontSize: 17)),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                    showCod && showOnline
                        ? 'Select Payment Method'
                        : 'Payment Method',
                    style: AppTextStyles.titleMd.copyWith(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                if (!showOnline && pay.onlineDisabledMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(pay.onlineDisabledMessage!,
                      style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                ],
                if (!showCod && pay.codDisabledMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(pay.codDisabledMessage!,
                      style: AppTextStyles.bodyMd.copyWith(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                ],
                const SizedBox(height: AppSpacing.sm + 2),
                if (showOnline)
                  _PaymentOption(
                  key: const Key('payment_online_option'),
                  selected: checkout.method == PaymentMethod.online,
                  onTap: () => ref
                      .read(checkoutProvider.notifier)
                      .selectMethod(PaymentMethod.online),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Online Payment',
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.successSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              'SECURE & FAST',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 9.5,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('UPI, Cards, Net Banking, Wallets',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5)),
                      const SizedBox(height: AppSpacing.sm + 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final m in ['UPI', 'VISA', 'Mastercard', 'RuPay', 'Wallet'])
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                m,
                                style: AppTextStyles.mono.copyWith(
                                  fontSize: 9,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (showOnline && showCod)
                  const SizedBox(height: AppSpacing.sm + 2),
                if (showCod)
                  _PaymentOption(
                  key: const Key('payment_cod_option'),
                  selected: checkout.method == PaymentMethod.cod,
                  onTap: codAllowed
                      ? () => ref
                          .read(checkoutProvider.notifier)
                          .selectMethod(PaymentMethod.cod)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined,
                              size: 16, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text('Cash on Delivery',
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                          'Pay ${CurrencyFormatter.format(total)} when your order arrives',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5)),
                      const SizedBox(height: 6),
                      Text(
                          codAllowed
                              ? '✓ Available for this order'
                              : '✗ ${codReason ?? 'Not available for this order'}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
                            color:
                                codAllowed ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w500,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(k, style: AppTextStyles.bodyMd.copyWith(fontSize: 12.5)),
            const Spacer(),
            Text(v,
                style: AppTextStyles.labelMd.copyWith(
                  fontSize: 12.5,
                  color: color ?? AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      );
}

class _PaymentOption extends StatelessWidget {
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  const _PaymentOption({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.6 : 1,
      child: HhCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        border:
            selected ? Border.all(color: AppColors.primary, width: 2) : null,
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
                alignment: Alignment.center,
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
