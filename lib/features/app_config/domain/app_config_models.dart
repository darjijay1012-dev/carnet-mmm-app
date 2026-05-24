class AppLimits {
  final int codLimit;
  final int cartMaxItems;
  final int cartMaxQtyPerItem;
  final num minOrderValue;
  final num freeDeliveryAbove;

  const AppLimits({
    this.codLimit = 5000,
    this.cartMaxItems = 50,
    this.cartMaxQtyPerItem = 10,
    this.minOrderValue = 0,
    this.freeDeliveryAbove = 499,
  });

  factory AppLimits.fromJson(Map<String, dynamic> j) => AppLimits(
        codLimit: (j['codLimit'] as num?)?.toInt() ?? 5000,
        cartMaxItems: (j['cartMaxItems'] as num?)?.toInt() ?? 50,
        cartMaxQtyPerItem: (j['cartMaxQtyPerItem'] as num?)?.toInt() ?? 10,
        minOrderValue: (j['minOrderValue'] as num?) ?? 0,
        freeDeliveryAbove: (j['freeDeliveryAbove'] as num?) ?? 499,
      );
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
  const AppPolicies({required this.tos, required this.privacy, required this.refund});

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
  final AppStore store;
  final AppPolicies policies;

  const AppConfigData({
    required this.minSupportedVersion,
    required this.forceUpdate,
    required this.maintenance,
    required this.featureFlags,
    required this.limits,
    required this.store,
    required this.policies,
  });

  factory AppConfigData.fromJson(Map<String, dynamic> j) => AppConfigData(
        minSupportedVersion: j['minSupportedVersion']?.toString() ?? '1.0.0',
        forceUpdate: j['forceUpdate'] as bool? ?? false,
        maintenance: AppMaintenance.fromJson(
            (j['maintenance'] as Map?)?.cast<String, dynamic>() ?? const {}),
        featureFlags:
            (j['featureFlags'] as Map?)?.cast<String, dynamic>() ?? const {},
        limits: AppLimits.fromJson(
            (j['limits'] as Map?)?.cast<String, dynamic>() ?? const {}),
        store: AppStore.fromJson(
            (j['store'] as Map?)?.cast<String, dynamic>() ?? const {}),
        policies: AppPolicies.fromJson(
            (j['policies'] as Map?)?.cast<String, dynamic>() ?? const {}),
      );
}
