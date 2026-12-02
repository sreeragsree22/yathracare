import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class MarketplaceVehicleModel {
  final String id;
  final String name;
  final String imagePath;
  final String category;
  final String fuelType;

  const MarketplaceVehicleModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.category,
    required this.fuelType,
  });

  factory MarketplaceVehicleModel.fromApiJson(Map<String, dynamic> json, {String? defaultId}) {
    final name = json['model_name']?.toString() ??
        json['name']?.toString() ??
        json['vehicle_name']?.toString() ??
        'Vehicle';
    final category = json['body_type']?.toString() ??
        json['category']?.toString() ??
        json['type']?.toString() ??
        '';
    final fuelType = json['fuel_type']?.toString() ??
        json['fuel']?.toString() ??
        '';
    final img = json['image_url']?.toString() ??
        json['image']?.toString() ??
        json['image_path']?.toString() ??
        '';

    return MarketplaceVehicleModel(
      id: json['id']?.toString() ?? defaultId ?? '',
      name: name,
      imagePath: img.isNotEmpty ? ImageUrlNormalizer.normalize(img) : '',
      category: category,
      fuelType: fuelType,
    );
  }
}
