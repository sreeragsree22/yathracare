class EvChargingStationModel {
  final String id;
  final String name;
  final double rating;
  final int reviewCount;
  final String slotsText;
  final int? totalSlots;
  final int? availableSlots;
  final String locationText;
  final String distanceText;
  final String fullAddress;
  final String imagePath;
  final List<String> photos;
  final bool isOpen;
  final String timeAway;
  final List<String> amenities;
  final List<String> highlights;
  final String phoneNumber;
  final String whatsappNumber;
  final bool isFavorite;

  const EvChargingStationModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.slotsText,
    this.totalSlots,
    this.availableSlots,
    required this.locationText,
    required this.distanceText,
    required this.fullAddress,
    required this.imagePath,
    required this.photos,
    required this.isOpen,
    required this.timeAway,
    required this.amenities,
    required this.highlights,
    required this.phoneNumber,
    required this.whatsappNumber,
    this.isFavorite = false,
  });

  String get effectiveSlotsText {
    if (availableSlots != null && totalSlots != null) {
      return '$availableSlots Available / $totalSlots Total';
    } else if (availableSlots != null) {
      return '$availableSlots Slots Available';
    } else if (totalSlots != null) {
      return 'Total $totalSlots Slots';
    }
    return slotsText;
  }

  EvChargingStationModel copyWith({
    String? id,
    String? name,
    double? rating,
    int? reviewCount,
    String? slotsText,
    int? totalSlots,
    int? availableSlots,
    String? locationText,
    String? distanceText,
    String? fullAddress,
    String? imagePath,
    List<String>? photos,
    bool? isOpen,
    String? timeAway,
    List<String>? amenities,
    List<String>? highlights,
    String? phoneNumber,
    String? whatsappNumber,
    bool? isFavorite,
  }) {
    return EvChargingStationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      slotsText: slotsText ?? this.slotsText,
      totalSlots: totalSlots ?? this.totalSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      locationText: locationText ?? this.locationText,
      distanceText: distanceText ?? this.distanceText,
      fullAddress: fullAddress ?? this.fullAddress,
      imagePath: imagePath ?? this.imagePath,
      photos: photos ?? this.photos,
      isOpen: isOpen ?? this.isOpen,
      timeAway: timeAway ?? this.timeAway,
      amenities: amenities ?? this.amenities,
      highlights: highlights ?? this.highlights,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
