import '../../../core/models/tax_line.dart';
class OrderListItem {
  final String id;
  final String orderNumber;
  final List<String> thumbnails;
  final int itemCount;
  final num total;
  final String status;
  final String statusLabel;
  final String paymentMethod;
  final DateTime? placedAt;
  final DateTime? expectedDelivery;
  final bool active;

  const OrderListItem({
    required this.id,
    required this.orderNumber,
    required this.thumbnails,
    required this.itemCount,
    required this.total,
    required this.status,
    required this.statusLabel,
    required this.paymentMethod,
    required this.active,
    this.placedAt,
    this.expectedDelivery,
  });

  factory OrderListItem.fromJson(Map<String, dynamic> j) => OrderListItem(
    id: (j['id'] ?? j['_id']).toString(),
    orderNumber: j['orderNumber']?.toString() ?? '',
    thumbnails:
        (j['thumbnail'] as List?)?.map((e) => e.toString()).toList() ??
        const [],
    itemCount: (j['items'] as num?)?.toInt() ?? 0,
    total: (j['total'] as num?) ?? 0,
    status: j['status']?.toString() ?? '',
    statusLabel: j['statusLabel']?.toString() ?? '',
    paymentMethod: j['paymentMethod']?.toString() ?? '',
    placedAt: j['placedAt'] != null
        ? DateTime.tryParse(j['placedAt'].toString())?.toLocal()
        : null,
    expectedDelivery: j['expectedDelivery'] != null
        ? DateTime.tryParse(j['expectedDelivery'].toString())?.toLocal()
        : null,
    active: j['active'] as bool? ?? false,
  );
}

class OrderItemLine {
  /// Order line id (`orderItemId` on the backend). Identifies this line for
  /// returns — a product can appear on two lines with different variants.
  final String id;
  final String productId;
  final String? variantId;
  final String name;
  final String? variantLabel;
  final String? brand;
  final String? thumbnail;
  final num unitPrice;
  final num mrp;
  final int qty;
  final num lineTotal;

  const OrderItemLine({
    required this.id,
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.mrp,
    required this.qty,
    required this.lineTotal,
    this.variantId,
    this.variantLabel,
    this.brand,
    this.thumbnail,
  });

  factory OrderItemLine.fromJson(Map<String, dynamic> j) => OrderItemLine(
    id: (j['id'] ?? j['_id'] ?? j['productId']).toString(),
    productId: j['productId'].toString(),
    variantId: j['variantId']?.toString(),
    name: j['name']?.toString() ?? '',
    variantLabel: j['variantLabel']?.toString(),
    brand: j['brand']?.toString(),
    thumbnail: j['thumbnail']?.toString(),
    unitPrice: (j['unitPrice'] as num?) ?? 0,
    mrp: (j['mrp'] as num?) ?? 0,
    qty: (j['qty'] as num?)?.toInt() ?? 0,
    lineTotal: (j['lineTotal'] as num?) ?? 0,
  );
}

class OrderTimelineStep {
  final String code;
  final String label;
  final DateTime? at;
  final bool done;
  final bool upcoming;

  const OrderTimelineStep({
    required this.code,
    required this.label,
    this.at,
    this.done = false,
    this.upcoming = false,
  });

  factory OrderTimelineStep.fromJson(Map<String, dynamic> j) =>
      OrderTimelineStep(
        code: j['code']?.toString() ?? '',
        label: j['label']?.toString() ?? '',
        at: j['at'] != null ? DateTime.tryParse(j['at'].toString())?.toLocal() : null,
        done: j['done'] as bool? ?? false,
        upcoming: j['upcoming'] as bool? ?? false,
      );

  /// Canonical happy-path order used to sort and de-duplicate the timeline.
  static const _order = [
    'placed',
    'confirmed',
    'packed',
    'dispatched',
    'out_for_delivery',
    'delivered',
  ];

  /// Collapses a raw timeline into one stable row per step.
  ///
  /// The backend historically appended a fresh `done` entry on each status
  /// change while leaving the original `upcoming` placeholder in place, so a
  /// step could appear twice — once as pending, once as completed, at the
  /// bottom. Rendering that verbatim made rows jump on every poll. Here we keep
  /// the most-advanced entry per `code` and sort by the canonical sequence so
  /// the rendered list stays fixed-length and ordered.
  static List<OrderTimelineStep> normalize(List<OrderTimelineStep> raw) {
    final byCode = <String, OrderTimelineStep>{};
    final extras =
        <OrderTimelineStep>[]; // codes outside the happy path (e.g. cancelled)
    for (final step in raw) {
      if (!_order.contains(step.code)) {
        extras.add(step);
        continue;
      }
      final existing = byCode[step.code];
      // Prefer the entry that has progressed furthest: done > has-timestamp > pending.
      final better =
          existing == null ||
          (step.done && !existing.done) ||
          (step.done == existing.done &&
              step.at != null &&
              existing.at == null);
      if (better) byCode[step.code] = step;
    }
    final ordered = [
      for (final code in _order)
        if (byCode.containsKey(code)) byCode[code]!,
    ];
    return [...ordered, ...extras];
  }
}

class OrderAddress {
  final String name;
  final String phone;
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String pincode;

  const OrderAddress({
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.state,
    required this.pincode,
    this.line2,
  });

  factory OrderAddress.fromJson(Map<String, dynamic> j) => OrderAddress(
    name: j['name']?.toString() ?? '',
    phone: j['phone']?.toString() ?? '',
    line1: j['line1']?.toString() ?? '',
    line2: j['line2']?.toString(),
    city: j['city']?.toString() ?? '',
    state: j['state']?.toString() ?? '',
    pincode: j['pincode']?.toString() ?? '',
  );
}

class OrderPayment {
  final String method;
  final String status;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final DateTime? paidAt;
  final DateTime? refundedAt;

  const OrderPayment({
    required this.method,
    required this.status,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paidAt,
    this.refundedAt,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> j) => OrderPayment(
    method: j['method']?.toString() ?? '',
    status: j['status']?.toString() ?? '',
    razorpayOrderId: j['razorpayOrderId']?.toString(),
    razorpayPaymentId: j['razorpayPaymentId']?.toString(),
    paidAt: j['paidAt'] != null
        ? DateTime.tryParse(j['paidAt'].toString())?.toLocal()
        : null,
    refundedAt: j['refundedAt'] != null
        ? DateTime.tryParse(j['refundedAt'].toString())?.toLocal()
        : null,
  );
}

class OrderDetail {
  final String id;
  final String orderNumber;
  final String status;
  final String statusLabel;
  final List<OrderItemLine> items;
  final num subtotal;
  final num delivery;
  final num discount;

  /// GST already contained in [total], as the backend computed it.
  final TaxLine tax;
  final String? couponCode;
  final num total;
  final String currency;
  final OrderAddress address;
  final OrderPayment payment;
  final List<OrderTimelineStep> timeline;

  /// `delivery` or `return`. While a return is open the backend sends the
  /// return pickup's AWB/courier here instead of the (finished) delivery's.
  final String trackingFor;
  final String? awb;
  final String? courier;

  /// Display name for [courier] (e.g. "Shree Maruti Courier"), supplied by the
  /// backend so the app never has to map internal courier keys to labels.
  final String? courierLabel;

  /// Public tracking page for this shipment, or null when the courier has no
  /// linkable page or nothing has shipped yet. Never construct this in the app:
  /// the URL shape differs per courier and a wrong link reads to the customer
  /// as a lost parcel.
  final String? trackingUrl;
  final String? invoiceUrl;

  /// False until the order is confirmed AND paid (and for cancelled orders);
  /// the invoice endpoint answers 409 in that state.
  final bool invoiceAvailable;

  /// Why the invoice is locked: `NOT_CONFIRMED`, `PAYMENT_PENDING` or
  /// `CANCELLED`. Null when [invoiceAvailable].
  final String? invoiceUnavailableReason;
  final OrderReturnSummary? returnRequest;
  final DateTime? placedAt;
  final DateTime? expectedDelivery;

  /// Server-computed: the order can still be cancelled (up to Packed). Null
  /// from older backends — [canCancel] then falls back to the status rule.
  final bool? canCancelFlag;

  /// Latest refund on the order (cancellation or return), as the backend maps
  /// Razorpay's state. Null when nothing has been refunded.
  final OrderRefundInfo? refund;

  static const _cancellableStatuses = {
    'pending_payment',
    'placed',
    'confirmed',
    'packed',
  };

  bool get canCancel => canCancelFlag ?? _cancellableStatuses.contains(status);

  const OrderDetail({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.statusLabel,
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.discount,
    this.tax = TaxLine.none,
    required this.total,
    required this.address,
    required this.payment,
    required this.timeline,
    this.couponCode,
    this.currency = 'INR',
    this.trackingFor = 'delivery',
    this.awb,
    this.courier,
    this.courierLabel,
    this.trackingUrl,
    this.invoiceUrl,
    this.invoiceAvailable = false,
    this.invoiceUnavailableReason,
    this.returnRequest,
    this.placedAt,
    this.expectedDelivery,
    this.canCancelFlag,
    this.refund,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> j) => OrderDetail(
    id: (j['id'] ?? j['_id']).toString(),
    orderNumber: j['orderNumber']?.toString() ?? '',
    status: j['status']?.toString() ?? '',
    statusLabel: j['statusLabel']?.toString() ?? '',
    items:
        (j['items'] as List?)
            ?.map((e) => OrderItemLine.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    subtotal: (j['subtotal'] as num?) ?? 0,
    delivery: (j['delivery'] as num?) ?? 0,
    discount: (j['discount'] as num?) ?? 0,
    tax: TaxLine.fromJson((j['tax'] as Map?)?.cast<String, dynamic>()),
    couponCode: j['couponCode']?.toString(),
    total: (j['total'] as num?) ?? 0,
    currency: j['currency']?.toString() ?? 'INR',
    address: OrderAddress.fromJson(
      (j['address'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    payment: OrderPayment.fromJson(
      (j['payment'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    timeline: OrderTimelineStep.normalize(
      (j['timeline'] as List?)
              ?.map(
                (e) => OrderTimelineStep.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    ),
    trackingFor: j['trackingFor']?.toString() ?? 'delivery',
    awb: j['awb']?.toString(),
    courier: j['courier']?.toString(),
    courierLabel: j['courierLabel']?.toString(),
    trackingUrl: j['trackingUrl']?.toString(),
    invoiceUrl: j['invoiceUrl']?.toString(),
    // Older backends omit the flag; fall back to the same rule: confirmed
    // (not pending/placed/cancelled) and paid.
    invoiceAvailable:
        j['invoiceAvailable'] as bool? ??
        (!const {
              'pending_payment',
              'placed',
              'cancelled',
            }.contains(j['status']?.toString()) &&
            const {'paid', 'refunded'}.contains(
              (j['payment'] as Map?)?['status']?.toString(),
            )),
    invoiceUnavailableReason: j['invoiceUnavailableReason']?.toString(),
    returnRequest: j['returnRequest'] is Map
        ? OrderReturnSummary.fromJson(
            (j['returnRequest'] as Map).cast<String, dynamic>(),
          )
        : null,
    placedAt: j['placedAt'] != null
        ? DateTime.tryParse(j['placedAt'].toString())?.toLocal()
        : null,
    expectedDelivery: j['expectedDelivery'] != null
        ? DateTime.tryParse(j['expectedDelivery'].toString())?.toLocal()
        : null,
    canCancelFlag: j['canCancel'] as bool?,
    refund: j['refund'] is Map
        ? OrderRefundInfo.fromJson((j['refund'] as Map).cast<String, dynamic>())
        : null,
  );
}

/// A refund as the backend maps Razorpay's state: `initiated` (Razorpay is
/// processing it), `processed` (Razorpay has sent it — the bank credits it in
/// 5–7 working days) or `failed`. "Processed" never means the money has
/// reached the customer's account, so the app must not say so.
class OrderRefundInfo {
  final String status;
  final String label;
  final num amount;
  final String? method;
  final DateTime? initiatedAt;
  final DateTime? processedAt;
  final DateTime? expectedBy;

  /// Bank reference (RRN/ARN) from Razorpay once known — what the customer's
  /// bank can trace the refund with.
  final String? bankReference;

  const OrderRefundInfo({
    required this.status,
    required this.label,
    required this.amount,
    this.method,
    this.initiatedAt,
    this.processedAt,
    this.expectedBy,
    this.bankReference,
  });

  factory OrderRefundInfo.fromJson(Map<String, dynamic> j) => OrderRefundInfo(
    status: j['status']?.toString() ?? '',
    label: j['label']?.toString() ?? '',
    amount: (j['amount'] as num?) ?? 0,
    method: j['method']?.toString(),
    initiatedAt: _date(j['initiatedAt']),
    processedAt: _date(j['processedAt']),
    expectedBy: _date(j['expectedBy']),
    bankReference: j['bankReference']?.toString(),
  );
}

DateTime? _date(dynamic v) =>
    v != null ? DateTime.tryParse(v.toString())?.toLocal() : null;

/// The courier collecting a return. Its AWB is a new tracking number, not the
/// one the order was delivered with.
class ReturnPickup {
  final String awb;
  final String? courierLabel;
  final String? trackingUrl;
  final DateTime? scheduledAt;
  final DateTime? pickedAt;
  final DateTime? deliveredAt;

  const ReturnPickup({
    required this.awb,
    this.courierLabel,
    this.trackingUrl,
    this.scheduledAt,
    this.pickedAt,
    this.deliveredAt,
  });

  factory ReturnPickup.fromJson(Map<String, dynamic> j) => ReturnPickup(
    awb: j['awb']?.toString() ?? '',
    courierLabel: j['courierLabel']?.toString(),
    trackingUrl: j['trackingUrl']?.toString(),
    scheduledAt: _date(j['scheduledAt']),
    pickedAt: _date(j['pickedAt']),
    deliveredAt: _date(j['deliveredAt']),
  );
}

class ReturnRefund {
  final num amount;

  /// `razorpay` (back to the original payment) | `manual` (UPI / bank).
  final String method;

  /// `pending` | `processed` | `failed`
  final String status;
  final DateTime? expectedBy;
  final DateTime? processedAt;

  const ReturnRefund({
    required this.amount,
    required this.method,
    required this.status,
    this.expectedBy,
    this.processedAt,
  });

  factory ReturnRefund.fromJson(Map<String, dynamic> j) => ReturnRefund(
    amount: (j['amount'] as num?) ?? 0,
    method: j['method']?.toString() ?? '',
    status: j['status']?.toString() ?? '',
    expectedBy: _date(j['expectedBy']),
    processedAt: _date(j['processedAt']),
  );
}

/// The latest return raised against an order.
class OrderReturnSummary {
  final String id;

  /// requested | approved | picked | item_received | received | refunded | rejected
  final String status;
  final String statusLabel;
  final String reason;
  final String? notes;
  final DateTime? requestedAt;
  final ReturnPickup? pickup;
  final ReturnRefund? refund;

  const OrderReturnSummary({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.reason,
    this.notes,
    this.requestedAt,
    this.pickup,
    this.refund,
  });

  bool get isRejected => status == 'rejected';

  factory OrderReturnSummary.fromJson(
    Map<String, dynamic> j,
  ) => OrderReturnSummary(
    id: j['id']?.toString() ?? '',
    status: j['status']?.toString() ?? '',
    statusLabel: j['statusLabel']?.toString() ?? '',
    reason: j['reason']?.toString() ?? '',
    notes: j['notes']?.toString(),
    requestedAt: _date(j['requestedAt']),
    pickup: j['pickup'] is Map
        ? ReturnPickup.fromJson((j['pickup'] as Map).cast<String, dynamic>())
        : null,
    refund: j['refund'] is Map
        ? ReturnRefund.fromJson((j['refund'] as Map).cast<String, dynamic>())
        : null,
  );
}

class OrderPage {
  final List<OrderListItem> items;
  final String? cursor;
  final bool hasMore;

  const OrderPage({required this.items, this.cursor, this.hasMore = false});
}

class PlaceOrderRequest {
  final String addressId;
  final String? couponCode;
  final String paymentMethod; // 'online' | 'cod'

  const PlaceOrderRequest({
    required this.addressId,
    required this.paymentMethod,
    this.couponCode,
  });

  Map<String, dynamic> toJson() => {
    'addressId': addressId,
    if (couponCode != null) 'couponCode': couponCode,
    'payment': {'method': paymentMethod},
  };
}

class RazorpayCheckout {
  final String orderId;
  final num amount;
  final String currency;
  final String keyId;
  final String? prefillName;
  final String? prefillContact;
  final String? prefillEmail;
  final String? themeColor;

  /// Branding for the Razorpay sheet, sent by the backend: merchant name
  /// ("Carnet MMM"), a line like "Order #CN-123456", and the logo URL.
  final String? name;
  final String? description;
  final String? image;

  const RazorpayCheckout({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
    this.prefillName,
    this.prefillContact,
    this.prefillEmail,
    this.themeColor,
    this.name,
    this.description,
    this.image,
  });

  factory RazorpayCheckout.fromJson(Map<String, dynamic> j) {
    final prefill = (j['prefill'] as Map?)?.cast<String, dynamic>() ?? const {};
    final theme = (j['theme'] as Map?)?.cast<String, dynamic>() ?? const {};
    return RazorpayCheckout(
      orderId: j['orderId'].toString(),
      amount: (j['amount'] as num?) ?? 0,
      currency: j['currency']?.toString() ?? 'INR',
      keyId: j['keyId']?.toString() ?? '',
      prefillName: prefill['name']?.toString(),
      prefillContact: prefill['contact']?.toString(),
      prefillEmail: prefill['email']?.toString(),
      themeColor: theme['color']?.toString(),
      name: j['name']?.toString(),
      description: j['description']?.toString(),
      image: j['image']?.toString(),
    );
  }
}

class PlaceOrderResponse {
  final OrderDetail order;
  final RazorpayCheckout? razorpay;

  const PlaceOrderResponse({required this.order, this.razorpay});

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> j) =>
      PlaceOrderResponse(
        order: OrderDetail.fromJson(j['order'] as Map<String, dynamic>),
        razorpay: j['razorpay'] != null
            ? RazorpayCheckout.fromJson(j['razorpay'] as Map<String, dynamic>)
            : null,
      );
}
