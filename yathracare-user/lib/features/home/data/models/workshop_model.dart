class WorkshopModel {
  final String id;
  final String name;
  final String imagePath;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String servicesOffered;
  final String locationText;
  final String distanceText;
  final String etaText;
  final String phoneNumber;
  final List<String> vehicleCategories;
  final String workingDays;
  final String workingHours;

  const WorkshopModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.isVerified,
    required this.rating,
    required this.reviewCount,
    required this.isOpen,
    required this.servicesOffered,
    required this.locationText,
    required this.distanceText,
    required this.etaText,
    required this.phoneNumber,
    this.vehicleCategories = const ['Two Wheeler / Bike', 'Four Wheeler / Car'],
    this.workingDays = 'Mon - Sun',
    this.workingHours = '08:00 AM - 08:00 PM',
  });

  WorkshopModel copyWith({
    String? id,
    String? name,
    String? imagePath,
    bool? isVerified,
    double? rating,
    int? reviewCount,
    bool? isOpen,
    String? servicesOffered,
    String? locationText,
    String? distanceText,
    String? etaText,
    String? phoneNumber,
    List<String>? vehicleCategories,
    String? workingDays,
    String? workingHours,
  }) {
    return WorkshopModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOpen: isOpen ?? this.isOpen,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      locationText: locationText ?? this.locationText,
      distanceText: distanceText ?? this.distanceText,
      etaText: etaText ?? this.etaText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
    );
  }
}
