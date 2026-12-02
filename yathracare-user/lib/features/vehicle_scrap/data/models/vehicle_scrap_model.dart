class VehicleScrapModel {
  final String id;
  final String name;
  final double rating;
  final int reviewCount;
  final String distanceText;
  final String locationText;
  final String fullAddress;
  final String imagePath;
  final bool isAvailable;
  final bool isVerified;
  final String phoneNumber;
  final List<String> badges;
  final String expertStaff;
  final String serviceArea;
  final String workingDays;
  final String workingHours;
  final int photoCount;
  final String aboutText;
  final List<String> vehicleCategories;
  final bool isPickupAvailable;

  const VehicleScrapModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.distanceText,
    required this.locationText,
    required this.fullAddress,
    required this.imagePath,
    required this.isAvailable,
    required this.isVerified,
    required this.phoneNumber,
    required this.badges,
    required this.expertStaff,
    this.serviceArea = '',
    this.workingDays = 'Monday - Saturday',
    this.workingHours = '09:00 AM - 07:00 PM',
    required this.photoCount,
    required this.aboutText,
    this.isPickupAvailable = true,
    this.vehicleCategories = const [
      'Two Wheeler / Bike',
      'Four Wheeler / Car',
      'Three Wheeler / Auto',
      'Commercial Vehicle',
      'Heavy Vehicle (Bus / Truck)',
    ],
  });

  VehicleScrapModel copyWith({
    String? id,
    String? name,
    double? rating,
    int? reviewCount,
    String? distanceText,
    String? locationText,
    String? fullAddress,
    String? imagePath,
    bool? isAvailable,
    bool? isVerified,
    String? phoneNumber,
    List<String>? badges,
    String? expertStaff,
    String? serviceArea,
    String? workingDays,
    String? workingHours,
    int? photoCount,
    String? aboutText,
    List<String>? vehicleCategories,
    bool? isPickupAvailable,
  }) {
    return VehicleScrapModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceText: distanceText ?? this.distanceText,
      locationText: locationText ?? this.locationText,
      fullAddress: fullAddress ?? this.fullAddress,
      imagePath: imagePath ?? this.imagePath,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      badges: badges ?? this.badges,
      expertStaff: expertStaff ?? this.expertStaff,
      serviceArea: serviceArea ?? this.serviceArea,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      photoCount: photoCount ?? this.photoCount,
      aboutText: aboutText ?? this.aboutText,
      isPickupAvailable: isPickupAvailable ?? this.isPickupAvailable,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
    );
  }
}
