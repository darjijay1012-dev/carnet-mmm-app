import '../../../../core/models/tax_line.dart';
import '../../../../core/widgets/hh_network_banner.dart';
import 'dart:convert';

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
import '../../../cart/domain/cart_models.dart';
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
  bool _verifying = false;
  String? _errorMessage;

  /// Set once an online order exists server-side but isn't paid yet. From
  /// then on the order is retried, never placed again: placing emptied the
  /// server cart, so a second "Place order" could only fail with CART_EMPTY.
  RazorpayCheckout? _pendingCheckout;
  String? _pendingOrderId;

  /// True once Razorpay reported success for [_pendingOrderId].
  bool _paid = false;

  // Captured up front: they're used from dispose(), where `ref` is gone.
  late final OrdersRepository _orders;
  late final CartNotifier _cart;

  @override
  void initState() {
    super.initState();
    _orders = ref.read(ordersRepositoryProvider);
    _cart = ref.read(cartProvider.notifier);
  }

  @override
  void dispose() {
    // Leaving checkout with an unpaid online order (back button, or the
    // Razorpay sheet dismissed and the customer walked away): cancel it now so
    // its stock and coupon are released and the items return to the cart,
    // instead of sitting in "Pending payment" until the 30-minute expiry job.
    final orderId = _pendingOrderId;
    if (orderId != null && !_paid) {
      _orders
          .cancelPayment(orderId, reason: 'Customer left checkout')
          .then((_) => _cart.refresh());
    }
    super.dispose();
  }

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
    final total = _totals(checkout, cart).total;
    final cfg = ref.read(appConfigProvider).valueOrNull;
    final pay = cfg?.payments;
    if (pay != null) {
      if (checkout.method == PaymentMethod.cod && !pay.codAllowedFor(total)) {
        setState(() => _errorMessage = pay.codReasonFor(total));
        return;
      }
      if (checkout.method == PaymentMethod.online && !pay.onlineEnabled) {
        setState(
          () => _errorMessage =
              pay.onlineDisabledMessage ??
              'Online payment is unavailable right now.',
        );
        return;
      }
    }
    setState(() {
      _placing = true;
      _errorMessage = null;
    });
    ref.read(checkoutProvider.notifier).setPlacing(true);
    final res = await ref
        .read(ordersRepositoryProvider)
        .placeOrder(
          PlaceOrderRequest(
            addressId: address.id,
            couponCode: checkout.couponCode,
            paymentMethod: checkout.method == PaymentMethod.cod
                ? 'cod'
                : 'online',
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
        if (f.code == 'COD_UNAVAILABLE' ||
            f.code == 'ONLINE_PAYMENT_UNAVAILABLE') {
          ref.invalidate(appConfigProvider);
        }
      },
      (placed) {
        if (placed.razorpay != null) {
          setState(() {
            _pendingCheckout = placed.razorpay;
            _pendingOrderId = placed.order.id;
          });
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
    if (co.keyId.isEmpty) {
      setState(() {
        _placing = false;
        _errorMessage =
            "Online payment isn't set up correctly right now. Please try again later.";
      });
      return;
    }
    final svc = ref.read(razorpayServiceProvider);
    try {
      svc.open(
        co,
        onSuccess: (resp) => _onRzpSuccess(resp, orderId),
        onError: _onRzpError,
        onWallet: _onRzpWallet,
        description: 'Order $orderId',
      );
    } catch (_) {
      setState(() {
        _placing = false;
        _errorMessage =
            "Couldn't open the payment page. Tap Retry payment to try again.";
      });
      return;
    }
    // Show processing screen with order id while Razorpay is open
    _processingShown = true;
    context
        .push('${AppRoutes.processing}?orderId=$orderId')
        .whenComplete(() {
          _processingShown = false;
          // Returned via "Back to payment" with no callback: re-enable
          // Retry payment / cancel.
          if (mounted && !_paid && !_verifying && _placing) {
            setState(() => _placing = false);
          }
        });
  }

  /// True while the processing screen is on top of this one. The customer can
  /// now leave it themselves ("Check order status"), so a late Razorpay
  /// callback must not pop again — that would pop *this* screen, and its
  /// dispose() cancels the pending order.
  bool _processingShown = false;

  void _popProcessing() {
    if (_processingShown && context.canPop()) context.pop();
  }

  Future<void> _onRzpSuccess(
    PaymentSuccessResponse resp,
    String orderId,
  ) async {
    // Razorpay has taken the money; from here the order must never be
    // cancelled by this screen, whatever happens with verification.
    _paid = true;
    if (!mounted) return;
    setState(() => _verifying = true);

    // Tell the backend. It checks Razorpay's signature and marks the order
    // paid — previously nothing did, unless the webhook was configured.
    final res = await _orders.verifyPayment(
      orderId: orderId,
      razorpayOrderId: resp.orderId ?? _pendingCheckout?.orderId ?? '',
      razorpayPaymentId: resp.paymentId ?? '',
      razorpaySignature: resp.signature ?? '',
    );
    if (!mounted) return;

    final failure = res.fold((f) => f, (_) => null);
    if (failure?.code == 'INVALID_SIGNATURE' ||
        failure?.code == 'INVALID_ORDER') {
      // The response did not come from Razorpay for this order. Don't show a
      // success screen for a payment the server refuses to trust.
      setState(() {
        _verifying = false;
        _placing = false;
        _errorMessage =
            'We couldn\'t confirm this payment. If money was deducted, it will be '
            'confirmed or refunded automatically. Contact support if it isn\'t.';
      });
      _popProcessing();
      return;
    }
    // Any other failure (usually the network) is not fatal: the payment went
    // through at Razorpay, the webhook settles it server-side, and the
    // confirmation screen polls the order until it shows as paid.

    _cart.refresh();
    ref.read(checkoutProvider.notifier).setPlacedOrder(orderId);
    setState(() {
      _placing = false;
      _verifying = false;
    });
    // Replaces the whole stack, including the processing screen.
    context.go('${AppRoutes.confirmation}?orderId=$orderId');
  }

  void _onRzpError(PaymentFailureResponse resp) {
    if (!mounted) return;
    setState(() {
      _placing = false;
      _errorMessage = _paymentErrorMessage(resp);
    });
    ref.read(checkoutProvider.notifier).setError(_errorMessage!);
    // Pop the processing screen and remain on payment screen for retry.
    _popProcessing();
  }

  /// Razorpay's failure `message` is often a raw JSON error body; turn it
  /// into a sentence a customer can act on.
  String _paymentErrorMessage(PaymentFailureResponse resp) {
    if (resp.code == Razorpay.PAYMENT_CANCELLED) {
      return 'Payment cancelled. Your order is saved for a few minutes — '
          'tap Retry payment to pay, or cancel to return the items to your cart.';
    }
    if (resp.code == Razorpay.NETWORK_ERROR) {
      return 'The payment couldn\'t reach the bank. Check your connection and '
          'tap Retry payment.';
    }
    String? detail;
    final raw = resp.message;
    if (raw != null && raw.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        final err = decoded is Map ? decoded['error'] : null;
        if (err is Map) detail = err['description']?.toString();
      } catch (_) {}
    } else if (raw != null && raw.trim().isNotEmpty) {
      detail = raw.trim();
    }
    return detail == null || detail.isEmpty
        ? 'Payment failed. No money was taken — tap Retry payment to try again.'
        : '$detail Tap Retry payment to try again.';
  }

  /// Explicit "cancel and return to cart": releases the order right away and
  /// shows the restored cart.
  Future<void> _abandonPendingOrder() async {
    final orderId = _pendingOrderId;
    if (orderId == null) return;
    setState(() => _placing = true);
    final res = await _orders.cancelPayment(
      orderId,
      reason: 'Customer cancelled payment',
    );
    if (!mounted) return;
    final cancelFailure = res.fold((f) => f, (_) => null);
    if (cancelFailure != null) {
      // The order is still awaiting payment on the server. Keep it here so
      // Retry / Cancel stay available, rather than claiming it was cancelled.
      setState(() {
        _placing = false;
        _errorMessage =
            "Couldn't cancel the order: ${cancelFailure.message} Please try again.";
      });
      return;
    }
    // Handled here, so dispose() must not cancel again.
    _pendingOrderId = null;
    _pendingCheckout = null;
    await _cart.refresh();
    if (!mounted) return;
    setState(() => _placing = false);
    final paidMeanwhile = res.fold(
      (_) => false,
      (d) => (d['order'] as Map?)?['paymentStatus'] == 'paid',
    );
    if (paidMeanwhile) {
      // The payment completed after all (e.g. confirmed by the webhook).
      context.go('${AppRoutes.confirmation}?orderId=$orderId');
      return;
    }
    context.go(AppRoutes.cart);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Order cancelled. Your items are back in your cart.'),
        ),
      );
  }

  void _onRzpWallet(ExternalWalletResponse resp) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${resp.walletName ?? 'wallet'}…')),
    );
  }

  /// Totals to show and charge. The address-specific quote wins: delivery is
  /// priced by the delivery state, so the cart's default-address estimate can
  /// differ from what the order will actually cost.
  ({num subtotal, num delivery, num discount, num total, String? coupon, TaxLine tax})
  _totals(CheckoutState checkout, CartData? cart) {
    final hasQuote = checkout.total > 0 || checkout.subtotal > 0;
    if (hasQuote || cart == null) {
      return (
        subtotal: checkout.subtotal,
        delivery: checkout.delivery,
        discount: checkout.discount,
        total: checkout.total,
        coupon: checkout.couponCode,
        tax: checkout.tax,
      );
    }
    return (
      subtotal: cart.summary.subtotal,
      delivery: cart.summary.delivery,
      discount: cart.summary.discount,
      total: cart.summary.total,
      coupon: cart.summary.appliedCouponCode,
      tax: cart.summary.tax,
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
    final totals = _totals(checkout, cart);
    final total = totals.total;
    final hasPendingOrder = _pendingCheckout != null && !_paid;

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
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Payment', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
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
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 12,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    // Online payments are taken by Razorpay (PCI-DSS); the
                    // card number never reaches this app or our server.
                    'Secure checkout · Payments by Razorpay',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (hasPendingOrder) ...[
                AppButton(
                  key: const Key('payment_retry_btn'),
                  label: 'Retry payment — ${CurrencyFormatter.format(total)}',
                  isLoading: _placing || _verifying,
                  onTap: (_placing || _verifying) ? null : _retryRazorpay,
                ),
                TextButton(
                  key: const Key('payment_cancel_pending_btn'),
                  onPressed: (_placing || _verifying)
                      ? null
                      : _abandonPendingOrder,
                  child: Text(
                    'Cancel and return to cart',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ] else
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
      body: HhNetworkAware(child: Column(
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
                              child: Text(
                                'Change',
                                style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${addr.name} · ${addr.type}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            addr.line1,
                            addr.city,
                            addr.pincode,
                            addr.state,
                          ].where((e) => e.isNotEmpty).join(', '),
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
                                  for (
                                    var i = 0;
                                    i < cart.items.length.clamp(0, 3);
                                    i++
                                  )
                                    Positioned(
                                      left: i * 30.0,
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.surface,
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm,
                                          ),
                                        ),
                                        child: HhProductPlaceholder(
                                          label: cart.items[i].brand,
                                          imageUrl: cart.items[i].thumbnail,
                                          labelFontSize: 6,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.sm - 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Text(
                              '${cart.itemCount} item(s)',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Divider(height: 1),
                        ),
                        _line(
                          'Subtotal',
                          CurrencyFormatter.format(totals.subtotal),
                        ),
                        _line(
                          'Delivery',
                          totals.delivery == 0
                              ? 'FREE'
                              : CurrencyFormatter.format(totals.delivery),
                          color: totals.delivery == 0
                              ? AppColors.success
                              : null,
                        ),
                        if (totals.discount > 0)
                          _line(
                            'Coupon${totals.coupon != null ? ' (${totals.coupon})' : ''}',
                            '− ${CurrencyFormatter.format(totals.discount)}',
                            color: AppColors.success,
                          ),
                          // Inside the total, not added to it — the figure the
                          // invoice will print and the amount Razorpay charges.
                          if (totals.tax.isVisible)
                            _line(
                              totals.tax.label,
                              CurrencyFormatter.precise(totals.tax.amount),
                              color: AppColors.textTertiary,
                            ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.xs + 2,
                          ),
                          child: Divider(height: 1),
                        ),
                        Row(
                          children: [
                            Text(
                              'Total',
                              style: AppTextStyles.labelLg.copyWith(
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              CurrencyFormatter.format(totals.total),
                              style: AppTextStyles.priceMd.copyWith(
                                fontSize: 17,
                              ),
                            ),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!showOnline && pay.onlineDisabledMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    pay.onlineDisabledMessage!,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (!showCod && pay.codDisabledMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    pay.codDisabledMessage!,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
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
                            const Icon(
                              Icons.credit_card_rounded,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online Payment',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successSurface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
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
                        Text(
                          'UPI, Cards, Net Banking, Wallets',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5),
                        ),
                        const SizedBox(height: AppSpacing.sm + 2),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: const [
                            _MethodChip(Icons.qr_code_2_rounded, 'UPI'),
                            _MethodChip(Icons.credit_card_rounded, 'Cards'),
                            _MethodChip(
                              Icons.account_balance_outlined,
                              'Net Banking',
                            ),
                            _MethodChip(
                              Icons.account_balance_wallet_outlined,
                              'Wallets',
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
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Cash on Delivery',
                              style: AppTextStyles.labelMd.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pay ${CurrencyFormatter.format(total)} when your order arrives',
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 11.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          codAllowed
                              ? '✓ Available for this order'
                              : '✗ ${codReason ?? 'Not available for this order'}',
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
                            color: codAllowed
                                ? AppColors.success
                                : AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      )),
    );
  }

  Widget _line(String k, String v, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(k, style: AppTextStyles.bodyMd.copyWith(fontSize: 12.5)),
        const Spacer(),
        Text(
          v,
          style: AppTextStyles.labelMd.copyWith(
            fontSize: 12.5,
            color: color ?? AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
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
        border: selected
            ? Border.all(color: AppColors.primary, width: 2)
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

/// One accepted payment method on the online-payment card.
class _MethodChip extends StatelessWidget {
  const _MethodChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 10.5,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
}
