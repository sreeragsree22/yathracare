import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class UserVehicleModel {
  final String id;
  final String vehicleType;
  final String brand;
  final String model;
  final String? variant;
  final String fuelType;
  final String registrationNumber;
  final int? year;
  final String? color;
  final String? imageUrl;
  final String? vehicleImage;
  final bool isActive;

  const UserVehicleModel({
    required this.id,
    required this.vehicleType,
    required this.brand,
    required this.model,
    this.variant,
    this.fuelType = 'Petrol',
    required this.registrationNumber,
    this.year,
    this.color,
    this.imageUrl,
    this.vehicleImage,
    this.isActive = false,
  });

  String? get effectiveImageUrl {
    final direct = (imageUrl != null && imageUrl!.trim().isNotEmpty)
        ? imageUrl!.trim()
        : ((vehicleImage != null && vehicleImage!.trim().isNotEmpty) ? vehicleImage!.trim() : null);
    return normalizeImageUrl(direct);
  }

  String get displayName {
    if (model.isNotEmpty) return model;
    if (brand.isNotEmpty) return brand;
    return 'Vehicle';
  }

  String get specsSummary {
    final parts = [
      if (fuelType.isNotEmpty && fuelType.toLowerCase() != 'null') fuelType,
      if (variant != null && variant!.trim().isNotEmpty && variant!.toLowerCase() != 'null') variant!.trim(),
      if (year != null && year! > 0) year.toString(),
      if (color != null && color!.trim().isNotEmpty && color!.toLowerCase() != 'null') color!.trim(),
    ];
    return parts.join(' • ');
  }

  UserVehicleModel copyWith({
    String? id,
    String? vehicleType,
    String? brand,
    String? model,
    String? variant,
    String? fuelType,
    String? registrationNumber,
    int? year,
    String? color,
    String? imageUrl,
    String? vehicleImage,
    bool? isActive,
  }) {
    return UserVehicleModel(
      id: id ?? this.id,
      vehicleType: vehicleType ?? this.vehicleType,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      variant: variant ?? this.variant,
      fuelType: fuelType ?? this.fuelType,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      year: year ?? this.year,
      color: color ?? this.color,
      imageUrl: imageUrl ?? this.imageUrl,
      vehicleImage: vehicleImage ?? this.vehicleImage,
      isActive: isActive ?? this.isActive,
    );
  }

  factory UserVehicleModel.fromJson(Map<String, dynamic> json) {
    int? parseYear(dynamic val) {
      if (val == null) return null;
      if (val is int) return val;
      return int.tryParse(val.toString());
    }

    final rawImageUrl = json['image_url']?.toString();
    final rawVehicleImage = json['vehicle_image']?.toString() ?? json['image']?.toString();

    return UserVehicleModel(
      id: json['id']?.toString() ?? '',
      vehicleType: json['vehicle_type']?.toString() ?? 'car',
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? json['name']?.toString() ?? '',
      variant: json['variant']?.toString(),
      fuelType: json['fuel_type']?.toString() ?? 'Petrol',
      registrationNumber: json['registration_number']?.toString() ??
          json['reg_number']?.toString() ??
          '',
      year: parseYear(json['year']),
      color: json['color']?.toString(),
      imageUrl: (rawImageUrl != null && rawImageUrl.trim().isNotEmpty) ? rawImageUrl.trim() : null,
      vehicleImage: (rawVehicleImage != null && rawVehicleImage.trim().isNotEmpty) ? rawVehicleImage.trim() : null,
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == '1',
    );
  }

  Map<String, dynamic> toJson() => {
    'vehicle_type': vehicleType,
    'brand': brand,
    'model': model,
    if (variant != null && variant!.isNotEmpty) 'variant': variant,
    'fuel_type': fuelType,
    'registration_number': registrationNumber,
    if (year != null) 'year': year,
    if (color != null && color!.isNotEmpty) 'color': color,
    if (imageUrl != null && imageUrl!.isNotEmpty) 'image_url': imageUrl,
    if (vehicleImage != null && vehicleImage!.isNotEmpty) 'vehicle_image': vehicleImage,
    'is_active': isActive ? 1 : 0,
  };
}
