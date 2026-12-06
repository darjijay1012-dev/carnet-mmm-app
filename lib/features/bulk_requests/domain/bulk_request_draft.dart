import '../../../core/utils/phone.dart';

/// The limits the API enforces on `POST /bulk-requests`. Checked in the app
/// first so the customer is told before sending.
class BulkLimits {
  BulkLimits._();

  static const int minQty = 1;
  static const int maxQty = 100000;
  static const int maxLines = 50;
  static const int nameMin = 2;
  static const int nameMax = 120;
  static const int notesMax = 1000;
}

/// Form validators for the Bulk order screen. Each returns null when valid,
/// or the message to show under the field.
class BulkValidators {
  BulkValidators._();

  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? businessName(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your business name';
    if (s.length < BulkLimits.nameMin || s.length > BulkLimits.nameMax) {
      return 'Business name must be ${BulkLimits.nameMin}–${BulkLimits.nameMax} characters';
    }
    return null;
  }

  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(s)) return 'Enter a valid email address';
    return null;
  }

  /// Optional: empty is fine, anything typed must be a number we can dial.
  static String? phone(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    return toE164India(v) == null ? 'Enter a valid 10-digit mobile number' : null;
  }

  static String? customName(String? v) {
    final s = (v ?? '').trim();
    if (s.length < BulkLimits.nameMin) return 'Describe the item';
    if (s.length > BulkLimits.nameMax) {
      return 'Keep it under ${BulkLimits.nameMax} characters';
    }
    return null;
  }

  static String? notes(String? v) {
    if ((v ?? '').trim().length > BulkLimits.notesMax) {
      return 'Keep notes under ${BulkLimits.notesMax} characters';
    }
    return null;
  }

  static bool detailsValid({
    required String businessName,
    required String email,
    required String phone,
  }) =>
      BulkValidators.businessName(businessName) == null &&
      BulkValidators.email(email) == null &&
      BulkValidators.phone(phone) == null;
}

int clampBulkQty(int qty) =>
    qty.clamp(BulkLimits.minQty, BulkLimits.maxQty).toInt();

/// A line the customer is putting together, before it is sent: a catalogue
/// product, a whole category, or a free-text item.
class BulkDraftLine {
  /// Stable identity: `prod:<productId>`, `cat:<categoryId>` or
  /// `custom:<lower-cased name>`.
  final String key;
  final String? productId;
  final String? categoryId;
  final String? customName;
  final String name;

  /// Product lines only.
  final String? brand;
  final String? icon;
  final String? imageUrl;
  final String? tint;
  final int qty;

  const BulkDraftLine._({
    required this.key,
    required this.name,
    required this.qty,
    this.productId,
    this.categoryId,
    this.customName,
    this.brand,
    this.icon,
    this.imageUrl,
    this.tint,
  });

  factory BulkDraftLine.product({
    required String productId,
    required String name,
    String? brand,
    String? imageUrl,
    int qty = BulkLimits.minQty,
  }) {
    final b = brand?.trim();
    return BulkDraftLine._(
      key: 'prod:$productId',
      productId: productId,
      name: name.trim(),
      brand: (b == null || b.isEmpty) ? null : b,
      imageUrl: imageUrl,
      qty: clampBulkQty(qty),
    );
  }

  factory BulkDraftLine.category({
    required String categoryId,
    required String name,
    String? icon,
    String? imageUrl,
    String? tint,
    int qty = BulkLimits.minQty,
  }) =>
      BulkDraftLine._(
        key: 'cat:$categoryId',
        categoryId: categoryId,
        name: name,
        icon: icon,
        imageUrl: imageUrl,
        tint: tint,
        qty: clampBulkQty(qty),
      );

  factory BulkDraftLine.custom(String name, {int qty = BulkLimits.minQty}) {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return BulkDraftLine._(
      key: 'custom:${clean.toLowerCase()}',
      customName: clean,
      name: clean,
      qty: clampBulkQty(qty),
    );
  }

  bool get isProduct => productId != null;
  bool get isCategory => !isProduct && categoryId != null;
  bool get isCustom => !isProduct && categoryId == null;

  /// "Product" / "Category" / "Custom item" — or the product's brand.
  String get subtitle => isProduct
      ? (brand ?? 'Product')
      : isCategory
          ? 'Category'
          : 'Custom item';

  BulkDraftLine withQty(int qty) => BulkDraftLine._(
        key: key,
        productId: productId,
        categoryId: categoryId,
        customName: customName,
        name: name,
        brand: brand,
        icon: icon,
        imageUrl: imageUrl,
        tint: tint,
        qty: clampBulkQty(qty),
      );

  /// Exactly one of `productId` / `categoryId` / `customName`, as the API
  /// requires.
  Map<String, dynamic> toJson() => {
        if (productId != null)
          'productId': productId
        else if (categoryId != null)
          'categoryId': categoryId
        else
          'customName': customName,
        'qty': qty,
      };
}

/// The list of lines on a request. Immutable: every change returns a new list,
/// which keeps the screen's state handling trivial and the rules testable.
class BulkLineList {
  final List<BulkDraftLine> lines;
  const BulkLineList([this.lines = const []]);

  bool get isEmpty => lines.isEmpty;
  bool get isFull => lines.length >= BulkLimits.maxLines;
  int get length => lines.length;
  int get totalQty => lines.fold(0, (sum, l) => sum + l.qty);

  BulkDraftLine? byKey(String key) {
    for (final l in lines) {
      if (l.key == key) return l;
    }
    return null;
  }

  /// Adds [line]; when the same product, the same category (or the same custom
  /// text) is already on the list its quantity is bumped instead of adding a
  /// duplicate line.
  /// Ignored once the list holds [BulkLimits.maxLines] lines.
  BulkLineList add(BulkDraftLine line) {
    final existing = byKey(line.key);
    if (existing != null) {
      return setQty(line.key, existing.qty + line.qty);
    }
    if (isFull) return this;
    return BulkLineList([...lines, line]);
  }

  BulkLineList setQty(String key, int qty) => BulkLineList([
        for (final l in lines) l.key == key ? l.withQty(qty) : l,
      ]);

  BulkLineList increment(String key) {
    final l = byKey(key);
    return l == null ? this : setQty(key, l.qty + 1);
  }

  BulkLineList decrement(String key) {
    final l = byKey(key);
    return l == null ? this : setQty(key, l.qty - 1);
  }

  BulkLineList remove(String key) =>
      BulkLineList([for (final l in lines) if (l.key != key) l]);
}

/// Body of `POST /bulk-requests`.
class BulkRequestDraft {
  final String businessName;
  final String email;
  final String? phone;
  final List<BulkDraftLine> lines;
  final String? notes;

  const BulkRequestDraft({
    required this.businessName,
    required this.email,
    required this.lines,
    this.phone,
    this.notes,
  });

  /// Builds the body from raw form input: trims everything, normalises the
  /// phone to `+91XXXXXXXXXX` and leaves out empty optional fields.
  factory BulkRequestDraft.fromForm({
    required String businessName,
    required String email,
    required String phone,
    required BulkLineList lines,
    String notes = '',
  }) {
    final n = notes.trim();
    return BulkRequestDraft(
      businessName: businessName.trim(),
      email: email.trim(),
      phone: toE164India(phone),
      lines: lines.lines,
      notes: n.isEmpty ? null : n,
    );
  }

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'email': email,
        if (phone != null) 'phone': phone,
        'items': [for (final l in lines) l.toJson()],
        if (notes != null) 'notes': notes,
      };
}
