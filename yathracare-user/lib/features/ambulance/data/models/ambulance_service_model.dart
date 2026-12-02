class AmbulanceServiceModel {
  final String id;
  final String name;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String distanceText;
  final String locationText;
  final String phoneNumber;
  final List<String> servicesOffered;
  final bool isAvailable;
  final bool isFavorite;
  final String etaText;

  const AmbulanceServiceModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.distanceText,
    required this.locationText,
    required this.phoneNumber,
    required this.servicesOffered,
    this.isAvailable = true,
    this.isFavorite = false,
    this.etaText = '5 mins',
  });

  AmbulanceServiceModel copyWith({
    String? id,
    String? name,
    String? imagePath,
    double? rating,
    int? reviewCount,
    String? distanceText,
    String? locationText,
    String? phoneNumber,
    List<String>? servicesOffered,
    bool? isAvailable,
    bool? isFavorite,
    String? etaText,
  }) {
    return AmbulanceServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceText: distanceText ?? this.distanceText,
      locationText: locationText ?? this.locationText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
      etaText: etaText ?? this.etaText,
    );
  }
}

