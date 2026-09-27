class AppLimits {
  /// DEPRECATED — read `AppConfigData.payments.codMaxOrder` instead.
  ///
  /// The server still sends this so builds older than the payment-policy
  /// release keep working, and it now mirrors the admin setting rather than the
  /// stale AppConfig value it used to carry. Nothing in this build gates on it.
  final int codLimit;
  final int cartMaxItems;
  final int cartMaxQtyPerItem;
  final num minOrderValue;
  final num freeDeliveryAbove;
  final num deliveryFee;

  /// `weight` | `flat` (Settings → Shipping).
  final String deliveryChargeMode;
  final num ratePerKgInState;
  final num ratePerKgOutOfState;
  final num weightSlabKg;
  final num defaultProductWeightKg;

  const AppLimits({
    this.codLimit = 5000,
    this.cartMaxItems = 50,
    this.cartMaxQtyPerItem = 10,
    this.minOrderValue = 0,
    this.freeDeliveryAbove = 500,
    this.deliveryFee = 40,
    this.deliveryChargeMode = 'weight',
    this.ratePerKgInState = 40,
    this.ratePerKgOutOfState = 60,
    this.weightSlabKg = 0.5,
    this.defaultProductWeightKg = 0.5,
  });

  factory AppLimits.fromJson(Map<String, dynamic> j) => AppLimits(
    codLimit: (j['codLimit'] as num?)?.toInt() ?? 5000,
    cartMaxItems: (j['cartMaxItems'] as num?)?.toInt() ?? 50,
    cartMaxQtyPerItem: (j['cartMaxQtyPerItem'] as num?)?.toInt() ?? 10,
    minOrderValue: (j['minOrderValue'] as num?) ?? 0,
    freeDeliveryAbove: (j['freeDeliveryAbove'] as num?) ?? 500,
    deliveryFee: (j['deliveryFee'] as num?) ?? 40,
    deliveryChargeMode: j['deliveryChargeMode']?.toString() ?? 'weight',
    ratePerKgInState: (j['ratePerKgInState'] as num?) ?? 40,
    ratePerKgOutOfState: (j['ratePerKgOutOfState'] as num?) ?? 60,
    weightSlabKg: (j['weightSlabKg'] as num?) ?? 0.5,
    defaultProductWeightKg: (j['defaultProductWeightKg'] as num?) ?? 0.5,
  );
}

/// Which payment methods the store currently accepts, set by the admin panel
/// and served by `GET /v1/config`.
///
/// Every default here is permissive on purpose. If `/config` fails or returns
/// an old response without this block, checkout must still work — a config
/// hiccup that silently makes the app unorderable is far worse than briefly
/// offering a method the server will reject with a clear message anyway.
class PaymentConfig {
  /// `both` | `cod_only` | `prepaid_only`
  final String mode;
  final bool codEnabled;
  final bool onlineEnabled;
  final num codMinOrder;

  /// 0 means no ceiling.
  final num codMaxOrder;
  final String? codDisabledMessage;
  final String? onlineDisabledMessage;

  const PaymentConfig({
    this.mode = 'both',
    this.codEnabled = true,
    this.onlineEnabled = true,
    this.codMinOrder = 0,
    this.codMaxOrder = 0,
    this.codDisabledMessage,
    this.onlineDisabledMessage,
  });

  factory PaymentConfig.fromJson(Map<String, dynamic> j) => PaymentConfig(
    mode: j['mode']?.toString() ?? 'both',
    codEnabled: j['codEnabled'] as bool? ?? true,
    onlineEnabled: j['onlineEnabled'] as bool? ?? true,
    codMinOrder: (j['codMinOrder'] as num?) ?? 0,
    codMaxOrder: (j['codMaxOrder'] as num?) ?? 0,
    codDisabledMessage: j['codDisabledMessage']?.toString(),
    onlineDisabledMessage: j['onlineDisabledMessage']?.toString(),
  );

  /// True when the admin has switched the whole store to one method. Used to
  /// decide between hiding a card outright and showing it disabled: a mode
  /// switch is permanent-until-changed, so a greyed-out card just looks broken,
  /// whereas an order-value limit is something the customer can act on.
  bool get codHidden => mode == 'prepaid_only';
  bool get onlineHidden => mode == 'cod_only';

  /// Whether COD is allowed for this particular basket.
  bool codAllowedFor(num total) {
    if (!codEnabled) return false;
    if (codMinOrder > 0 && total < codMinOrder) return false;
    if (codMaxOrder > 0 && total > codMaxOrder) return false;
    return true;
  }

  /// Why COD isn't available for this basket, or null when it is.
  String? codReasonFor(num total) {
    if (!codEnabled) {
      return codDisabledMessage ??
          'Cash on Delivery is not available right now.';
    }
    if (codMinOrder > 0 && total < codMinOrder) {
      return 'Cash on Delivery needs a minimum order of ₹$codMinOrder.';
    }
    if (codMaxOrder > 0 && total > codMaxOrder) {
      return 'Cash on Delivery is not available above ₹$codMaxOrder.';
    }
    return null;
  }
}

class AppMaintenance {
  final bool active;
  final String? message;
  const AppMaintenance({required this.active, this.message});

  factory AppMaintenance.fromJson(Map<String, dynamic> j) => AppMaintenance(
    active: j['active'] as bool? ?? false,
    message: j['message']?.toString(),
  );
}

class AppStore {
  final String name;
  final String address;
  final String phone;
  final String hours;
  final double lat;
  final double lng;
  final String? directionsUrl;

  const AppStore({
    required this.name,
    required this.address,
    required this.phone,
    required this.hours,
    required this.lat,
    required this.lng,
    this.directionsUrl,
  });

  factory AppStore.fromJson(Map<String, dynamic> j) => AppStore(
    name: j['name']?.toString() ?? '',
    address: j['address']?.toString() ?? '',
    phone: j['phone']?.toString() ?? '',
    hours: j['hours']?.toString() ?? '',
    lat: (j['lat'] as num?)?.toDouble() ?? 0,
    lng: (j['lng'] as num?)?.toDouble() ?? 0,
    directionsUrl: j['directionsUrl']?.toString(),
  );
}

class AppPolicies {
  final String tos;
  final String privacy;
  final String refund;
  const AppPolicies({
    required this.tos,
    required this.privacy,
    required this.refund,
  });

  factory AppPolicies.fromJson(Map<String, dynamic> j) => AppPolicies(
    tos: j['tos']?.toString() ?? '',
    privacy: j['privacy']?.toString() ?? '',
    refund: j['refund']?.toString() ?? '',
  );
}

class AppConfigData {
  final String minSupportedVersion;
  final bool forceUpdate;
  final AppMaintenance maintenance;
  final Map<String, dynamic> featureFlags;
  final AppLimits limits;
  final PaymentConfig payments;
  final AppStore store;
  final AppPolicies policies;

  const AppConfigData({
    required this.minSupportedVersion,
    required this.forceUpdate,
    required this.maintenance,
    required this.featureFlags,
    required this.limits,
    required this.payments,
    required this.store,
    required this.policies,
  });

  factory AppConfigData.fromJson(Map<String, dynamic> j) => AppConfigData(
    minSupportedVersion: j['minSupportedVersion']?.toString() ?? '1.0.0',
    forceUpdate: j['forceUpdate'] as bool? ?? false,
    maintenance: AppMaintenance.fromJson(
      (j['maintenance'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    featureFlags:
        (j['featureFlags'] as Map?)?.cast<String, dynamic>() ?? const {},
    limits: AppLimits.fromJson(
      (j['limits'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    payments: PaymentConfig.fromJson(
      (j['payments'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    store: AppStore.fromJson(
      (j['store'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    policies: AppPolicies.fromJson(
      (j['policies'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
  );
}
