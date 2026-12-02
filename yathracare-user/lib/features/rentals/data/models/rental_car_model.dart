import 'package:yathra_care/core/constants/app_images.dart';

class RentalCarModel {
  final String id;
  final String name;
  final String imagePath;
  final String category; // e.g. "Hatchback", "Sedan", "SUV", "Scooter", "Sports Bike"
  final String fuelType; // e.g. "Petrol", "Diesel", "Electric"
  final double pricePerDay;

  const RentalCarModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.category,
    required this.fuelType,
    required this.pricePerDay,
  });

  factory RentalCarModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price_per_day'] ??
        json['rate_per_day'] ??
        json['price'] ??
        json['pricing'] ??
        json['rate'];
    final double parsedPrice;
    if (rawPrice is num) {
      parsedPrice = rawPrice.toDouble();
    } else if (rawPrice is String) {
      parsedPrice =
          double.tryParse(rawPrice.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
    } else {
      parsedPrice = 0.0;
    }

    return RentalCarModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imagePath: (json['image_path'] ??
                  json['image_url'] ??
                  json['photo'] ??
                  json['image'])
              ?.toString() ??
          AppImages.car,
      category: json['category']?.toString() ??
          json['vehicle_category']?.toString() ??
          json['type']?.toString() ??
          'Car',
      fuelType: json['fuel_type']?.toString() ??
          json['fuel']?.toString() ??
          '',
      pricePerDay: parsedPrice,
    );
  }
}
