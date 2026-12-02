class ServiceStationModel {
  final String id;
  final String name;
  final String logoPath;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String distanceText;
  final String locationText;
  final String phoneNumber;
  final List<String> servicesOffered;
  final bool isOpen;
  final String openingHours;
  final double priceStartsFrom;
  final Map<String, double> priceMatrix;
  final List<String> amenities;
  final List<String> highlights;
  final bool isFavorite;
  final int photoCount;
  final List<String> trustBadges;
  final String aboutText;
  final String etaText;
  final String closesAtText;
  final bool isVerified;
  final List<String> supportedBrands;
  final List<String> vehicleSupported;

  const ServiceStationModel({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.distanceText,
    required this.locationText,
    required this.phoneNumber,
    required this.servicesOffered,
    this.isOpen = true,
    required this.openingHours,
    required this.priceStartsFrom,
    required this.priceMatrix,
    required this.amenities,
    required this.highlights,
    this.isFavorite = false,
    this.photoCount = 10,
    this.trustBadges = const ['24/7 Live Support', 'Cash/Card/UPI', 'No Hidden Charges'],
    required this.aboutText,
    this.etaText = '5 mins',
    this.closesAtText = 'Closes at 08:00 PM',
    this.isVerified = true,
    this.supportedBrands = const ['Suzuki', 'Tata', 'Honda', 'Toyota', 'BMW', 'Kia'],
    this.vehicleSupported = const ['Two Wheeler / Bike', 'Four Wheeler / Car', 'Commercial Vehicles'],
  });

  ServiceStationModel copyWith({
    String? id,
    String? name,
    String? logoPath,
    String? imagePath,
    double? rating,
    int? reviewCount,
    String? distanceText,
    String? locationText,
    String? phoneNumber,
    List<String>? servicesOffered,
    bool? isOpen,
    String? openingHours,
    double? priceStartsFrom,
    Map<String, double>? priceMatrix,
    List<String>? amenities,
    List<String>? highlights,
    bool? isFavorite,
    int? photoCount,
    List<String>? trustBadges,
    String? aboutText,
    String? etaText,
    String? closesAtText,
    bool? isVerified,
    List<String>? supportedBrands,
    List<String>? vehicleSupported,
  }) {
    return ServiceStationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoPath: logoPath ?? this.logoPath,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceText: distanceText ?? this.distanceText,
      locationText: locationText ?? this.locationText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      isOpen: isOpen ?? this.isOpen,
      openingHours: openingHours ?? this.openingHours,
      priceStartsFrom: priceStartsFrom ?? this.priceStartsFrom,
      priceMatrix: priceMatrix ?? this.priceMatrix,
      amenities: amenities ?? this.amenities,
      highlights: highlights ?? this.highlights,
      isFavorite: isFavorite ?? this.isFavorite,
      photoCount: photoCount ?? this.photoCount,
      trustBadges: trustBadges ?? this.trustBadges,
      aboutText: aboutText ?? this.aboutText,
      etaText: etaText ?? this.etaText,
      closesAtText: closesAtText ?? this.closesAtText,
      isVerified: isVerified ?? this.isVerified,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
    );
  }
}

