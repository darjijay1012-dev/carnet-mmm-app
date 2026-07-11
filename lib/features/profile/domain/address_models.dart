/// The backend stores address type as a lowercase enum: `home | work | other`.
/// The UI uses friendly labels: `Home | Office | Other`. These helpers translate
/// between the two so we never send `Home` (which the API rejects with
/// "Invalid enum value. Expected 'home' | 'work' | 'other'").
const Map<String, String> _typeLabelToApi = {
  'Home': 'home',
  'Office': 'work',
  'Other': 'other',
};
const Map<String, String> _typeApiToLabel = {
  'home': 'Home',
  'work': 'Office',
  'other': 'Other',
};

String addressTypeToApi(String label) =>
    _typeLabelToApi[label] ?? label.toLowerCase();

String addressTypeFromApi(String? api) =>
    _typeApiToLabel[(api ?? '').toLowerCase()] ?? 'Home';

class Address {
  final String id;
  final String name;
  final String phone;
  final String line1;
  final String? line2;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final String type; // 'Home' | 'Office' | 'Other'
  final bool isDefault;
  final double? latitude;
  final double? longitude;
  final String? estimatedDelivery;

  const Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.state,
    required this.pincode,
    this.line2,
    this.landmark,
    this.country = 'IN',
    this.type = 'Home',
    this.isDefault = false,
    this.latitude,
    this.longitude,
    this.estimatedDelivery,
  });

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        id: (j['id'] ?? j['_id']).toString(),
        name: j['name']?.toString() ?? '',
        phone: j['phone']?.toString() ?? '',
        line1: j['line1']?.toString() ?? '',
        line2: j['line2']?.toString(),
        landmark: j['landmark']?.toString(),
        city: j['city']?.toString() ?? '',
        state: j['state']?.toString() ?? '',
        pincode: j['pincode']?.toString() ?? '',
        country: j['country']?.toString() ?? 'IN',
        type: addressTypeFromApi(j['type']?.toString()),
        isDefault: j['isDefault'] as bool? ?? false,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        estimatedDelivery: (j['estimatedDelivery'] as Map?)?['label']?.toString(),
      );
}

class AddressDraft {
  final String name;
  final String phone;
  final String line1;
  final String? line2;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;
  final String type;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  const AddressDraft({
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.state,
    required this.pincode,
    this.line2,
    this.landmark,
    this.type = 'Home',
    this.isDefault = false,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'line1': line1,
        if (line2 != null && line2!.isNotEmpty) 'line2': line2,
        if (landmark != null && landmark!.isNotEmpty) 'landmark': landmark,
        'city': city,
        'state': state,
        'pincode': pincode,
        'type': addressTypeToApi(type),
        'isDefault': isDefault,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
