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
        type: j['type']?.toString() ?? 'Home',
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
        'type': type,
        'isDefault': isDefault,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}
