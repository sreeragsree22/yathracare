class AddressModel {
  final String id;
  final String label; // Home, Work, Other
  final String addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;
  final String? mobileNumber;

  const AddressModel({
    required this.id,
    String? label,
    String? name,
    String? addressLine1,
    String? houseNo,
    String? addressLine2,
    String? area,
    this.landmark,
    this.city = 'Trivandrum',
    this.state = 'Kerala',
    this.pincode = '695001',
    this.latitude,
    this.longitude,
    this.isDefault = false,
    this.mobileNumber,
    String? fullAddress,
  })  : label = label ?? name ?? 'Home',
        addressLine1 = addressLine1 ?? houseNo ?? fullAddress ?? '',
        addressLine2 = addressLine2 ?? area;

  // Backward compatibility getters
  String get name => label.isNotEmpty ? label : 'Home';
  String? get houseNo => addressLine1;
  String? get area => addressLine2;

  String get fullAddress {
    final parts = [
      addressLine1,
      if (addressLine2 != null && addressLine2!.trim().isNotEmpty) addressLine2!.trim(),
      if (landmark != null && landmark!.trim().isNotEmpty) 'Near ${landmark!.trim()}',
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (pincode.isNotEmpty) pincode,
    ];
    return parts.where((p) => p.isNotEmpty).join(', ');
  }

  AddressModel copyWith({
    String? id,
    String? label,
    String? addressLine1,
    String? addressLine2,
    String? landmark,
    String? city,
    String? state,
    String? pincode,
    double? latitude,
    double? longitude,
    bool? isDefault,
    String? mobileNumber,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
      mobileNumber: mobileNumber ?? this.mobileNumber,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    final id = json['id']?.toString() ?? '';
    final label = json['label']?.toString() ?? json['name']?.toString() ?? 'Home';
    final line1 = json['address_line1']?.toString() ??
        json['full_address']?.toString() ??
        json['house_no']?.toString() ??
        '';
    final line2 = json['address_line2']?.toString() ?? json['area']?.toString();
    final landmark = json['landmark']?.toString();
    final city = json['city']?.toString() ?? 'Trivandrum';
    final state = json['state']?.toString() ?? 'Kerala';
    final pincode = json['pincode']?.toString() ?? '';
    final isDefault = json['is_default'] == true ||
        json['is_default'] == 1 ||
        json['is_default'] == '1';
    final lat = parseDouble(json['latitude'] ?? json['lat']);
    final lng = parseDouble(json['longitude'] ?? json['lng']);
    final mobile = json['mobile_number']?.toString() ?? json['mobile']?.toString();

    return AddressModel(
      id: id,
      label: label,
      addressLine1: line1,
      addressLine2: line2,
      landmark: landmark,
      city: city,
      state: state,
      pincode: pincode,
      latitude: lat,
      longitude: lng,
      isDefault: isDefault,
      mobileNumber: mobile,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'address_line1': addressLine1,
    'address_line2': addressLine2,
    'landmark': landmark,
    'city': city,
    'state': state,
    'pincode': pincode,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    'is_default': isDefault ? 1 : 0,
  };

  factory AddressModel.fromFullAddressString(String addressString) {
    final parts = addressString.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) {
      return const AddressModel(
        id: 'temp',
        label: 'Home',
        addressLine1: 'Venjaramoodu, Trivandrum',
        city: 'Trivandrum',
        state: 'Kerala',
        pincode: '695015',
      );
    }

    String line1 = parts[0];
    String? line2 = parts.length > 1 ? parts[1] : null;
    String city = 'Trivandrum';
    String state = 'Kerala';
    String pincode = '695015';

    for (final p in parts) {
      if (RegExp(r'^\d{6}$').hasMatch(p)) {
        pincode = p;
      } else if (p.toLowerCase().contains('kerala') || p.toLowerCase().contains('tamil nadu')) {
        state = p;
      } else if (p.toLowerCase().contains('trivandrum') || p.toLowerCase().contains('kochi')) {
        city = p;
      }
    }

    return AddressModel(
      id: 'current',
      label: 'Home',
      addressLine1: line1,
      addressLine2: line2,
      city: city,
      state: state,
      pincode: pincode,
    );
  }
}
