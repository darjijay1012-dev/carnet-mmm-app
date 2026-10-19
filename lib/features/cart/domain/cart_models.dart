import '../../../core/models/tax_line.dart';

class CartLine {
  final String id;
  final String productId;
  final String? variantId;
  final String name;
  final String brand;
  final String? variantLabel;
  final String? thumbnail;
  final num unitPrice;
  final num mrp;
  final int qty;
  final num lineTotal;
  final int stock;

  const CartLine({
    required this.id,
    required this.productId,
    required this.name,
    required this.brand,
    required this.unitPrice,
    required this.mrp,
    required this.qty,
    required this.lineTotal,
    required this.stock,
    this.variantId,
    this.variantLabel,
    this.thumbnail,
  });

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
    id: j['id'].toString(),
    productId: j['productId'].toString(),
    variantId: j['variantId']?.toString(),
    name: j['name']?.toString() ?? '',
    brand: j['brand']?.toString() ?? '',
    variantLabel: j['variantLabel']?.toString(),
    thumbnail: j['thumbnail']?.toString(),
    unitPrice: (j['unitPrice'] as num?) ?? 0,
    mrp: (j['mrp'] as num?) ?? 0,
    qty: (j['qty'] as num?)?.toInt() ?? 0,
    lineTotal: (j['lineTotal'] as num?) ?? 0,
    stock: (j['stock'] as num?)?.toInt() ?? 0,
  );
}

/// Why a coupon that was applied to the cart has just been removed — e.g. the
/// customer lowered a quantity and the cart fell below the coupon's minimum.
/// The server sends it once, on the response in which the coupon stopped
/// qualifying.
class CouponNotice {
  final String code;
  final String? reason; // backend error code, e.g. COUPON_MIN_ORDER
  final String message;

  const CouponNotice({required this.code, this.reason, required this.message});

  static CouponNotice? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final code = raw['code']?.toString();
    if (code == null || code.isEmpty) return null;
    return CouponNotice(
      code: code,
      reason: raw['reason']?.toString(),
      message: raw['message']?.toString() ?? 'This coupon no longer applies.',
    );
  }
}

class CartSummary {
  final num subtotal;
  final num delivery;
  final num discount;

  /// GST already contained in [total], as the backend computed it.
  final TaxLine tax;
  final String? appliedCouponCode;
  final num total;
  final String currency;
  final String? estimatedDelivery;
  final CouponNotice? couponNotice;

  const CartSummary({
    required this.subtotal,
    required this.delivery,
    required this.discount,
    this.tax = TaxLine.none,
    required this.total,
    this.appliedCouponCode,
    this.currency = 'INR',
    this.estimatedDelivery,
    this.couponNotice,
  });

  factory CartSummary.fromJson(Map<String, dynamic> j) => CartSummary(
    subtotal: (j['subtotal'] as num?) ?? 0,
    delivery: (j['delivery'] as num?) ?? 0,
    discount: (j['discount'] as num?) ?? 0,
    tax: TaxLine.fromJson((j['tax'] as Map?)?.cast<String, dynamic>()),
    appliedCouponCode: j['appliedCouponCode']?.toString(),
    total: (j['total'] as num?) ?? 0,
    currency: j['currency']?.toString() ?? 'INR',
    estimatedDelivery: j['estimatedDelivery']?.toString(),
    couponNotice: CouponNotice.fromJson(j['couponNotice']),
  );
}

class CartData {
  final String? cartId;
  final List<CartLine> items;
  final CartSummary summary;

  const CartData({this.cartId, this.items = const [], required this.summary});

  bool get isEmpty => items.isEmpty;

  int get itemCount => items.fold(0, (s, l) => s + l.qty);

  factory CartData.fromJson(Map<String, dynamic> j) => CartData(
    cartId: j['cartId']?.toString(),
    items:
        (j['items'] as List?)
            ?.map((e) => CartLine.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    summary: CartSummary.fromJson(
      (j['summary'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
  );

  factory CartData.empty() => const CartData(
    summary: CartSummary(subtotal: 0, delivery: 0, discount: 0, total: 0),
  );
}
