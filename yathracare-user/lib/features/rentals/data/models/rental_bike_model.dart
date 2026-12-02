import 'package:yathra_care/core/constants/app_images.dart';

class RentalBikeModel {
  final String id;
  final String name;
  final String brand;
  final String imagePath;
  final String category;
  final String fuelType;
  final double pricePerDay;
  final double rating;
  final int reviewCount;
  final String locationText;
  final bool isAvailable;

  const RentalBikeModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.imagePath,
    required this.category,
    required this.fuelType,
    required this.pricePerDay,
    this.rating = 4.8,
    this.reviewCount = 95,
    this.locationText = 'Trivandrum',
    this.isAvailable = true,
  });

  factory RentalBikeModel.fromJson(Map<String, dynamic> json) {
    return RentalBikeModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      imagePath: (json['image_path'] ?? json['image_url'])?.toString() ?? AppImages.bike,
      category: json['category']?.toString() ?? json['type']?.toString() ?? 'Bike',
      fuelType: json['fuel_type']?.toString() ?? 'Petrol',
      pricePerDay: (json['price_per_day'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          499.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 95,
      locationText: json['location_text']?.toString() ?? 'Trivandrum',
      isAvailable: json['is_available'] == true ||
          json['is_available'] == 1 ||
          json['is_available'] == 'true',
    );
  }
}
