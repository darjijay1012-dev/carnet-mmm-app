import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../orders/domain/order_models.dart';

/// Thin wrapper around the Razorpay Flutter SDK that surfaces the three
/// callbacks (success, failure, external wallet) as Dart `Future` resolutions.
class RazorpayService {
  Razorpay? _instance;
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onError;
  Function(ExternalWalletResponse)? _onWallet;

  Razorpay get _rzp {
    final existing = _instance;
    if (existing != null) return existing;
    final fresh = Razorpay();
    fresh.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      _onSuccess?.call(r);
    });
    fresh.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      _onError?.call(r);
    });
    fresh.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      _onWallet?.call(r);
    });
    _instance = fresh;
    return fresh;
  }

  void open(
    RazorpayCheckout checkout, {
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    Function(ExternalWalletResponse)? onWallet,
    String description = 'Carnet Order',
  }) {
    _onSuccess = onSuccess;
    _onError = onError;
    _onWallet = onWallet;
    _rzp.open({
      'key': checkout.keyId,
      'amount': checkout.amount, // already in paise (from createRzpOrder)
      'currency': checkout.currency,
      'order_id': checkout.orderId,
      // Backend-supplied branding, with the old values as the fallback.
      'name': (checkout.name?.isNotEmpty ?? false) ? checkout.name : 'Carnet',
      'description': (checkout.description?.isNotEmpty ?? false)
          ? checkout.description
          : description,
      if (checkout.image != null && checkout.image!.startsWith('https://'))
        'image': checkout.image,
      if (checkout.prefillName != null ||
          checkout.prefillContact != null ||
          checkout.prefillEmail != null)
        'prefill': {
          if (checkout.prefillName != null) 'name': checkout.prefillName,
          if (checkout.prefillContact != null) 'contact': checkout.prefillContact,
          if (checkout.prefillEmail != null) 'email': checkout.prefillEmail,
        },
      // Brand navy, matching the logo's disc and the app bar. The backend
      // sends the colour; this is only the fallback.
      'theme': {
        'color': checkout.themeColor ?? '#1C2951',
      },
      // Retry once, then surface failure.
      'retry': {'enabled': true, 'max_count': 1},
      'send_sms_hash': true,
    });
  }

  void dispose() {
    _instance?.clear();
    _instance = null;
  }
}

final razorpayServiceProvider = Provider<RazorpayService>((ref) {
  final svc = RazorpayService();
  ref.onDispose(svc.dispose);
  return svc;
});
