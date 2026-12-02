class ParkingSpotModel {
  final String id;
  final String name;
  final String locationText;
  final String distanceText;
  final String closesAtText;
  final String rating;
  final String reviewCount;
  final String imagePath;
  final int availableSlots;
  final int totalSlots;
  final bool isFavorite;
  final bool isVerified;
  final List<String> amenities;
  final List<String> vehicleSupported;
  final String phoneNumber;

  const ParkingSpotModel({
    required this.id,
    required this.name,
    required this.locationText,
    required this.distanceText,
    required this.closesAtText,
    required this.rating,
    required this.reviewCount,
    required this.imagePath,
    required this.availableSlots,
    required this.totalSlots,
    this.isFavorite = false,
    this.isVerified = true,
    required this.amenities,
    this.vehicleSupported = const ['Two Wheeler / Bike', 'Four Wheeler / Car', 'Commercial Vehicles'],
    this.phoneNumber = '',
  });

  ParkingSpotModel copyWith({
    bool? isFavorite,
    List<String>? vehicleSupported,
    String? phoneNumber,
  }) {
    return ParkingSpotModel(
      id: id,
      name: name,
      locationText: locationText,
      distanceText: distanceText,
      closesAtText: closesAtText,
      rating: rating,
      reviewCount: reviewCount,
      imagePath: imagePath,
      availableSlots: availableSlots,
      totalSlots: totalSlots,
      isFavorite: isFavorite ?? this.isFavorite,
      isVerified: isVerified,
      amenities: amenities,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
