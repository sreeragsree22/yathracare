class MarketplaceItemModel {
  final String id;
  final String name;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String locationText;
  final String distanceText;
  final String phoneNumber;
  final String whatsappNumber;
  final String openingHours;
  final String sundayHours;
  final bool isOpen;
  final bool isFavorite;
  final String etaText;
  final List<String> vehicleTypesAvailable;
  final int photoCount;
  final String aboutText;
  final bool homeDeliveryAvailable;
  final List<String> supportedBrands;
  final String workingDays;
  final String workingHours;
  final String languagesKnown;

  const MarketplaceItemModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.locationText,
    required this.distanceText,
    required this.phoneNumber,
    this.whatsappNumber = '+919876543210',
    required this.openingHours,
    this.sundayHours = '08:00 AM - 08:00 PM',
    this.isOpen = true,
    this.isFavorite = false,
    this.etaText = '5 mins',
    required this.vehicleTypesAvailable,
    this.photoCount = 10,
    required this.aboutText,
    this.homeDeliveryAvailable = true,
    this.supportedBrands = const ['Suzuki', 'Tata', 'Toyota', 'Honda', 'Hyundai', 'Mahindra'],
    this.workingDays = 'Mon - Sat',
    this.workingHours = '08:00 AM - 08:00 PM',
    this.languagesKnown = 'Malayalam, English, Hindi',
  });

  MarketplaceItemModel copyWith({
    String? id,
    String? name,
    String? imagePath,
    double? rating,
    int? reviewCount,
    String? locationText,
    String? distanceText,
    String? phoneNumber,
    String? whatsappNumber,
    String? openingHours,
    String? sundayHours,
    bool? isOpen,
    bool? isFavorite,
    String? etaText,
    List<String>? vehicleTypesAvailable,
    int? photoCount,
    String? aboutText,
    bool? homeDeliveryAvailable,
    List<String>? supportedBrands,
    String? workingDays,
    String? workingHours,
    String? languagesKnown,
  }) {
    return MarketplaceItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      locationText: locationText ?? this.locationText,
      distanceText: distanceText ?? this.distanceText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      openingHours: openingHours ?? this.openingHours,
      sundayHours: sundayHours ?? this.sundayHours,
      isOpen: isOpen ?? this.isOpen,
      isFavorite: isFavorite ?? this.isFavorite,
      etaText: etaText ?? this.etaText,
      vehicleTypesAvailable: vehicleTypesAvailable ?? this.vehicleTypesAvailable,
      photoCount: photoCount ?? this.photoCount,
      aboutText: aboutText ?? this.aboutText,
      homeDeliveryAvailable: homeDeliveryAvailable ?? this.homeDeliveryAvailable,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      languagesKnown: languagesKnown ?? this.languagesKnown,
    );
  }
}
