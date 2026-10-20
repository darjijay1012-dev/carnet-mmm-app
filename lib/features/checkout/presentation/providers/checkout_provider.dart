import '../../../../core/models/tax_line.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/domain/address_models.dart';

enum PaymentMethod { online, cod }

class CheckoutState {
  final Address? address;
  final String? couponCode;
  final PaymentMethod method;

  /// Server-side authoritative quote (subtotal, discount, delivery, total).
  /// Refreshed whenever address or coupon changes.
  final num subtotal;
  final num delivery;
  final num discount;

  /// GST already inside [total], from the server's quote.
  final TaxLine tax;
  final num total;
  final String? estimatedDelivery;

  /// True once a placeOrder call is in flight.
  final bool placing;

  /// Order id from the most recent placeOrder, used by the confirmation screen.
  final String? placedOrderId;

  /// Friendly message when the address or coupon is invalid for this cart.
  final String? error;

  const CheckoutState({
    this.address,
    this.couponCode,
    this.method = PaymentMethod.online,
    this.subtotal = 0,
    this.delivery = 0,
    this.discount = 0,
    this.tax = TaxLine.none,
    this.total = 0,
    this.estimatedDelivery,
    this.placing = false,
    this.placedOrderId,
    this.error,
  });

  CheckoutState copyWith({
    Address? address,
    String? couponCode,
    bool clearCoupon = false,
    PaymentMethod? method,
    num? subtotal,
    num? delivery,
    num? discount,
    TaxLine? tax,
    num? total,
    String? estimatedDelivery,
    bool? placing,
    String? placedOrderId,
    String? error,
    bool clearError = false,
  }) => CheckoutState(
    address: address ?? this.address,
    couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
    method: method ?? this.method,
    subtotal: subtotal ?? this.subtotal,
    delivery: delivery ?? this.delivery,
    discount: discount ?? this.discount,
    tax: tax ?? this.tax,
    total: total ?? this.total,
    estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
    placing: placing ?? this.placing,
    placedOrderId: placedOrderId ?? this.placedOrderId,
    error: clearError ? null : (error ?? this.error),
  );
}

class CheckoutNotifier extends Notifier<CheckoutState> {
  @override
  CheckoutState build() {
    // A checkout in progress belongs to the account that started it.
    ref.watch(sessionUserIdProvider);
    return const CheckoutState();
  }

  void selectAddress(Address addr) {
    state = state.copyWith(address: addr, clearError: true);
  }

  void selectMethod(PaymentMethod m) =>
      state = state.copyWith(method: m, clearError: true);

  void setCoupon(String? code) =>
      state = state.copyWith(couponCode: code, clearCoupon: code == null);

  void applyQuote(Map<String, dynamic> quote) {
    state = state.copyWith(
      subtotal: (quote['subtotal'] as num?) ?? state.subtotal,
      delivery: (quote['delivery'] as num?) ?? state.delivery,
      discount: (quote['discount'] as num?) ?? state.discount,
      tax: TaxLine.fromJson((quote['tax'] as Map?)?.cast<String, dynamic>()),
      total: (quote['total'] as num?) ?? state.total,
      estimatedDelivery:
          (quote['estimatedDelivery']?.toString()) ?? state.estimatedDelivery,
      couponCode: quote['couponCode']?.toString(),
      clearCoupon: quote['couponCode'] == null,
      clearError: true,
    );
  }

  void setPlacing(bool placing) =>
      state = state.copyWith(placing: placing, clearError: true);

  void setPlacedOrder(String orderId) {
    state = state.copyWith(placedOrderId: orderId, placing: false);
  }

  void setError(String msg) =>
      state = state.copyWith(error: msg, placing: false);

  void reset() => state = const CheckoutState();
}

final checkoutProvider = NotifierProvider<CheckoutNotifier, CheckoutState>(
  CheckoutNotifier.new,
);
