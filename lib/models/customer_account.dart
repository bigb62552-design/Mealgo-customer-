class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.fullName,
    required this.phoneE164,
    this.email,
    this.preferredLanguage = 'sw',
  });

  final String id;
  final String fullName;
  final String phoneE164;
  final String? email;
  final String preferredLanguage;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) => CustomerProfile(
        id: '${json['id'] ?? ''}',
        fullName: '${json['fullName'] ?? ''}',
        phoneE164: '${json['phoneE164'] ?? ''}',
        email: json['email'] as String?,
        preferredLanguage: '${json['preferredLanguage'] ?? 'sw'}',
      );
}

class CustomerAddress {
  const CustomerAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.recipientPhone,
    required this.addressText,
    this.landmark,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String recipientName;
  final String recipientPhone;
  final String addressText;
  final String? landmark;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  factory CustomerAddress.fromJson(Map<String, dynamic> json) => CustomerAddress(
        id: '${json['id'] ?? ''}',
        label: '${json['label'] ?? ''}',
        recipientName: '${json['recipientName'] ?? ''}',
        recipientPhone: '${json['recipientPhone'] ?? ''}',
        addressText: '${json['addressText'] ?? ''}',
        landmark: json['landmark'] as String?,
        latitude: _asDouble(json['latitude']),
        longitude: _asDouble(json['longitude']),
        isDefault: json['isDefault'] == true,
      );

  static double? _asDouble(dynamic value) =>
      value == null ? null : (value is num ? value.toDouble() : double.tryParse('$value'));
}
