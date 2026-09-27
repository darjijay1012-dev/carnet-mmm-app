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

  static void applyPricing({
    required num deliveryFee,
    required num freeDeliveryAbove,
  }) {
    _deliveryFee = deliveryFee;
    _freeDeliveryAt = freeDeliveryAbove;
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
    // Threshold 0 means every order ships free (mirrors storeSettings.deliveryFor).
    final delivery =
        subtotal == 0 || _freeDeliveryAt == 0 || subtotal >= _freeDeliveryAt
        ? 0
        : _deliveryFee;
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
          'qty': i.qty,
        },
      )
      .toList(growable: false);
}
