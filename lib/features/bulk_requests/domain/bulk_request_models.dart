/// Bulk requests: the customer asks for items in bulk, the team prices the
/// request, issues the invoice and takes payment outside the app. The app only
/// sends requests and lets the customer follow them.
///
/// Parsing is deliberately forgiving — a field missing or of the wrong type
/// falls back to a neutral value instead of failing the whole screen.
library;

String? _text(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

num? _num(dynamic v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim());
  return null;
}

DateTime? _date(dynamic v) {
  final s = _text(v);
  return s == null ? null : DateTime.tryParse(s)?.toLocal();
}

Map<String, dynamic>? _map(dynamic v) =>
    v is Map ? v.map((k, val) => MapEntry(k.toString(), val)) : null;

List<Map<String, dynamic>> _maps(dynamic v) => v is List
    ? v.map(_map).whereType<Map<String, dynamic>>().toList()
    : const [];

/// Customer-facing labels for the statuses the backend sends. Used only when a
/// payload arrives without its own `statusLabel`.
const Map<String, String> bulkStatusLabels = {
  'received': 'Received',
  'in_review': 'In review',
  'quoted': 'Quoted',
  'invoiced': 'Invoiced',
  'paid': 'Paid',
  'completed': 'Completed',
  'cancelled': 'Cancelled',
};

const Map<String, String> bulkPaymentLabels = {
  'unpaid': 'Unpaid',
  'partial': 'Partly paid',
  'paid': 'Paid',
};

/// One requested line: a catalogue product, a store category or a free-text
/// item. A product line's name / brand / image are what the product looked like
/// when the request was sent.
class BulkRequestItem {
  final String id;

  /// `product` | `category` | `custom`.
  final String kind;
  final String? productId;
  final String? categoryId;
  final String name;

  /// Product lines only.
  final String? brand;
  final String? icon;
  final String? imageUrl;
  final int qty;

  const BulkRequestItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.qty,
    this.productId,
    this.categoryId,
    this.brand,
    this.icon,
    this.imageUrl,
  });

  bool get isProduct => kind == 'product';
  bool get isCustom => kind == 'custom';

  /// "Category" / "Custom item" — or the product's brand ("Product" without one).
  String get subtitle => isProduct
      ? (brand ?? 'Product')
      : isCustom
          ? 'Custom item'
          : 'Category';

  factory BulkRequestItem.fromJson(Map<String, dynamic> j) {
    final productId = _text(j['productId']);
    final categoryId = _text(j['categoryId']);
    return BulkRequestItem(
      id: _text(j['id'] ?? j['_id']) ?? '',
      kind: _text(j['kind']) ??
          (productId != null
              ? 'product'
              : categoryId != null
                  ? 'category'
                  : 'custom'),
      productId: productId,
      categoryId: categoryId,
      name: _text(j['name'] ?? j['customName']) ?? 'Item',
      brand: _text(j['brand']),
      icon: _text(j['icon']),
      imageUrl: _text(j['imageUrl']),
      qty: _num(j['qty'])?.toInt() ?? 0,
    );
  }
}

class BulkQuoteLine {
  final String name;
  final int qty;
  final num unitPrice;
  final num lineTotal;

  const BulkQuoteLine({
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory BulkQuoteLine.fromJson(Map<String, dynamic> j) {
    final qty = _num(j['qty'])?.toInt() ?? 0;
    final unit = _num(j['unitPrice']) ?? 0;
    return BulkQuoteLine(
      name: _text(j['name']) ?? 'Item',
      qty: qty,
      unitPrice: unit,
      lineTotal: _num(j['lineTotal']) ?? unit * qty,
    );
  }
}

/// The team's price for a request. Read-only in the app.
class BulkQuote {
  final List<BulkQuoteLine> lines;
  final num subtotal;
  final num discount;
  final num delivery;
  final num total;
  final String? notes;
  final DateTime? validUntil;

  const BulkQuote({
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.delivery,
    required this.total,
    this.notes,
    this.validUntil,
  });

  static BulkQuote? tryParse(dynamic raw) {
    final j = _map(raw);
    if (j == null) return null;
    final lines = _maps(j['lines']).map(BulkQuoteLine.fromJson).toList();
    final subtotal = _num(j['subtotal']) ??
        lines.fold<num>(0, (sum, l) => sum + l.lineTotal);
    final discount = _num(j['discount']) ?? 0;
    final delivery = _num(j['delivery']) ?? 0;
    return BulkQuote(
      lines: lines,
      subtotal: subtotal,
      discount: discount,
      delivery: delivery,
      total: _num(j['total']) ?? subtotal - discount + delivery,
      notes: _text(j['notes']),
      validUntil: _date(j['validUntil']),
    );
  }
}

class BulkInvoice {
  final String number;
  final DateTime? issuedAt;
  final num? total;

  const BulkInvoice({required this.number, this.issuedAt, this.total});

  static BulkInvoice? tryParse(dynamic raw) {
    final j = _map(raw);
    if (j == null) return null;
    return BulkInvoice(
      number: _text(j['number']) ?? '',
      issuedAt: _date(j['issuedAt']),
      total: _num(j['total']),
    );
  }
}

class BulkRequest {
  final String id;
  final String requestNumber;
  final String businessName;
  final String? email;
  final String? phone;

  /// `received` | `in_review` | `quoted` | `invoiced` | `paid` | `completed`
  /// | `cancelled`. Unknown values are kept and shown with their label.
  final String status;
  final String statusLabel;
  final List<BulkRequestItem> items;
  final String? notes;
  final BulkQuote? quote;
  final BulkInvoice? invoice;

  /// `unpaid` | `partial` | `paid`.
  final String paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BulkRequest({
    required this.id,
    required this.requestNumber,
    required this.businessName,
    required this.status,
    required this.statusLabel,
    required this.items,
    required this.paymentStatus,
    this.email,
    this.phone,
    this.notes,
    this.quote,
    this.invoice,
    this.createdAt,
    this.updatedAt,
  });

  int get totalQty => items.fold(0, (sum, i) => sum + i.qty);

  String get paymentLabel =>
      bulkPaymentLabels[paymentStatus] ?? _humanise(paymentStatus);

  factory BulkRequest.fromJson(Map<String, dynamic> j) {
    final status = _text(j['status']) ?? 'received';
    final payment = j['payment'];
    final paymentStatus = payment is Map
        ? _text(payment['status'])
        : _text(payment) ?? _text(j['paymentStatus']);
    return BulkRequest(
      id: _text(j['id'] ?? j['_id']) ?? '',
      requestNumber: _text(j['requestNumber']) ?? '',
      businessName: _text(j['businessName']) ?? '',
      email: _text(j['email']),
      phone: _text(j['phone']),
      status: status,
      statusLabel: _text(j['statusLabel']) ??
          bulkStatusLabels[status] ??
          _humanise(status),
      items: _maps(j['items']).map(BulkRequestItem.fromJson).toList(),
      notes: _text(j['notes']),
      quote: BulkQuote.tryParse(j['quote']),
      invoice: BulkInvoice.tryParse(j['invoice']),
      paymentStatus: paymentStatus ?? 'unpaid',
      createdAt: _date(j['createdAt']),
      updatedAt: _date(j['updatedAt']),
    );
  }
}

String _humanise(String raw) {
  final s = raw.replaceAll('_', ' ').trim();
  return s.isEmpty ? '' : '${s[0].toUpperCase()}${s.substring(1)}';
}
