class AccessoryShopModel {
  final String id;
  final String name;
  final String locationText;
  final String distanceText;
  final String closesAtText;
  final String rating;
  final String reviewCount;
  final String imagePath;
  final bool isOpen;
  final bool isFavorite;
  final List<String> servicesOffered;
  final String workingDays;
  final String workingHours;
  final List<String> vehicleSupported;
  final String phoneNumber;

  const AccessoryShopModel({
    required this.id,
    required this.name,
    required this.locationText,
    required this.distanceText,
    required this.closesAtText,
    required this.rating,
    required this.reviewCount,
    required this.imagePath,
    this.isOpen = true,
    this.isFavorite = false,
    required this.servicesOffered,
    this.workingDays = 'Mon - Sat',
    this.workingHours = '08:00 AM - 08:00 PM',
    this.vehicleSupported = const ['Two Wheeler / Bike', 'Four Wheeler / Car'],
    this.phoneNumber = '',
  });

  AccessoryShopModel copyWith({
    bool? isFavorite,
    String? workingDays,
    String? workingHours,
    List<String>? vehicleSupported,
    String? phoneNumber,
  }) {
    return AccessoryShopModel(
      id: id,
      name: name,
      locationText: locationText,
      distanceText: distanceText,
      closesAtText: closesAtText,
      rating: rating,
      reviewCount: reviewCount,
      imagePath: imagePath,
      isOpen: isOpen,
      isFavorite: isFavorite ?? this.isFavorite,
      servicesOffered: servicesOffered,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
