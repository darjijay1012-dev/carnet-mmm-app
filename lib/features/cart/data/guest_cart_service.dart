import 'dart:math' as math;

import 'package:hive_flutter/hive_flutter.dart';

import '../domain/cart_models.dart';

/// Snapshot of one guest-cart line, persisted in Hive while the user is signed
/// out. Mirrors the minimal product info we need to render a cart tile without
/// re-fetching the catalogue (so the cart screen works offline).
class GuestCartItem {
  final String productId;
  final String? variantId;
  final String name;
  final String brand;
  final String? variantLabel;
  final String? thumbnail;
  final num unitPrice;
  final num mrp;
  final int qty;

  /// Per-unit shipping weight in kg; null = the store's default weight.
  final num? weightKg;

  const GuestCartItem({
    required this.productId,
    required this.name,
    required this.brand,
    required this.unitPrice,
    required this.mrp,
    required this.qty,
    this.variantId,
    this.variantLabel,
    this.thumbnail,
    this.weightKg,
  });

  String get _key => '$productId|${variantId ?? ''}';

  GuestCartItem copyWith({int? qty}) => GuestCartItem(
    productId: productId,
    variantId: variantId,
    name: name,
    brand: brand,
    variantLabel: variantLabel,
    thumbnail: thumbnail,
    unitPrice: unitPrice,
    mrp: mrp,
    qty: qty ?? this.qty,
    weightKg: weightKg,
  );

  num get lineTotal => unitPrice * qty;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    if (variantId != null) 'variantId': variantId,
    'name': name,
    'brand': brand,
    if (variantLabel != null) 'variantLabel': variantLabel,
    if (thumbnail != null) 'thumbnail': thumbnail,
    'unitPrice': unitPrice,
    'mrp': mrp,
    'qty': qty,
    if (weightKg != null) 'weightKg': weightKg,
  };

  factory GuestCartItem.fromJson(Map j) => GuestCartItem(
    productId: j['productId'].toString(),
    variantId: j['variantId']?.toString(),
    name: j['name']?.toString() ?? '',
    brand: j['brand']?.toString() ?? '',
    variantLabel: j['variantLabel']?.toString(),
    thumbnail: j['thumbnail']?.toString(),
    unitPrice: (j['unitPrice'] as num?) ?? 0,
    mrp: (j['mrp'] as num?) ?? 0,
    qty: (j['qty'] as num?)?.toInt() ?? 0,
    weightKg: j['weightKg'] as num?,
  );
}

/// Local-only cart for guests. Persists to Hive so the cart survives app
/// restarts; cleared when the items are merged into the user's server cart on
/// sign-in (`POST /v1/cart/merge`).
///
/// Delivery + total math here is a best-effort local estimate so the cart
/// screen can show a price card before the user signs in. The authoritative
/// total still comes from the backend once they're authenticated.
class GuestCartService {
  static const String _box = 'hh_guest_cart';
  // Admin Settings → Shipping, pushed in from GET /v1/config by
  // [applyPricing]. The literals are the server defaults, used until the
  // config has loaded (or if it fails).
  static num _deliveryFee = 40;
  static num _freeDeliveryAt = 500;
  static String _chargeMode = 'weight';
  static num _ratePerKg = 40;
  static num _weightSlabKg = 0.5;
  static num _defaultWeightKg = 0.5;

  static void applyPricing({
    required num deliveryFee,
    required num freeDeliveryAbove,
    required String chargeMode,
    required num ratePerKgInState,
    required num weightSlabKg,
    required num defaultProductWeightKg,
  }) {
    _deliveryFee = deliveryFee;
    _freeDeliveryAt = freeDeliveryAbove;
    _chargeMode = chargeMode;
    // A guest has no address yet, so the estimate uses the in-state rate.
    _ratePerKg = ratePerKgInState;
    _weightSlabKg = weightSlabKg;
    _defaultWeightKg = defaultProductWeightKg;
  }

  /// Mirrors storeSettings.priceDelivery on the backend.
  static num _deliveryFor(num subtotal, num weightKg) {
    if (subtotal <= 0) return 0;
    if (_freeDeliveryAt > 0 && subtotal >= _freeDeliveryAt) return 0;
    if (_chargeMode == 'flat') return _deliveryFee;
    num r3(num n) => (n * 1000).round() / 1000;
    final w = r3(weightKg);
    final chargeable = _weightSlabKg > 0
        ? r3(math.max(1, (r3(w / _weightSlabKg)).ceil()) * _weightSlabKg)
        : w;
    return (chargeable * _ratePerKg).round();
  }

  static Box<dynamic>? _cached;

  static Future<void> init() async {
    _cached ??= await Hive.openBox<dynamic>(_box);
  }

  static Box<dynamic> get _b {
    final b = _cached;
    if (b == null) {
      throw StateError('GuestCartService.init() must be called before use');
    }
    return b;
  }

  List<GuestCartItem> getAll() {
    return _b.values
        .whereType<Map>()
        .map((m) => GuestCartItem.fromJson(m))
        .toList(growable: false);
  }

  bool get isEmpty => _b.isEmpty;

  int get itemCount => getAll().fold(0, (s, l) => s + l.qty);

  Future<void> add(GuestCartItem item) async {
    final existing = _b.get(item._key);
    if (existing is Map) {
      final cur = GuestCartItem.fromJson(existing);
      final merged = cur.copyWith(qty: cur.qty + item.qty);
      await _b.put(item._key, merged.toJson());
    } else {
      await _b.put(item._key, item.toJson());
    }
  }

  Future<void> updateQty(String productId, String? variantId, int qty) async {
    final key = '$productId|${variantId ?? ''}';
    if (qty <= 0) {
      await _b.delete(key);
      return;
    }
    final existing = _b.get(key);
    if (existing is Map) {
      final cur = GuestCartItem.fromJson(existing);
      await _b.put(key, cur.copyWith(qty: qty.clamp(1, 99)).toJson());
    }
  }

  Future<void> remove(String productId, String? variantId) =>
      _b.delete('$productId|${variantId ?? ''}');

  Future<void> clear() => _b.clear();

  /// Builds a [CartData] view of the guest cart so the cart screen can reuse
  /// the same UI it uses for authenticated users.
  CartData asCartData() {
    final items = getAll();
    if (items.isEmpty) return CartData.empty();
    final lines = items
        .map(
          (g) => CartLine(
            id: '${g.productId}|${g.variantId ?? ''}',
            productId: g.productId,
            variantId: g.variantId,
            name: g.name,
            brand: g.brand,
            variantLabel: g.variantLabel,
            thumbnail: g.thumbnail,
            unitPrice: g.unitPrice,
            mrp: g.mrp,
            qty: g.qty,
            lineTotal: g.lineTotal,
            stock: 99,
          ),
        )
        .toList(growable: false);
    final subtotal = lines.fold<num>(0, (s, l) => s + l.lineTotal);
    final weightKg = items.fold<num>(
      0,
      (s, g) => s + (g.weightKg != null && g.weightKg! > 0 ? g.weightKg! : _defaultWeightKg) * g.qty,
    );
    final delivery = _deliveryFor(subtotal, weightKg);
    return CartData(
      items: lines,
      summary: CartSummary(
        subtotal: subtotal,
        delivery: delivery,
        discount: 0,
        total: subtotal + delivery,
      ),
    );
  }

  /// Payload format expected by `POST /v1/cart/merge`.
  List<Map<String, dynamic>> toMergePayload() => getAll()
      .map(
        (i) => {
          'productId': i.productId,
          if (i.variantId != null) 'variantId': i.variantId,
          // The merge endpoint rejects the whole request if any line is over
          // 99 (cart.validation.js), which would strand every guest item.
          'qty': i.qty.clamp(1, 99),
        },
      )
      .toList(growable: false);
}
