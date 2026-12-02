class TowingServiceModel {
  final String id;
  final String name;
  final String logoPath;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String distanceText;
  final String locationText;
  final String etaText;
  final String phoneNumber;
  final List<String> servicesOffered;
  final bool isAvailable;
  final bool isFavorite;
  final int photoCount;
  final double startingPrice;
  final Map<String, double> vehiclePrices;
  final bool is24x7;
  final bool isTruck;
  final bool isCar;
  final String licenseAndInsured;
  final String expertStaff;
  final String serviceArea;
  final List<String> trustBadges;
  final List<String> highlights;
  final List<String> vehicleSupported;
  final String workingDays;
  final String workingHours;

  const TowingServiceModel({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.distanceText,
    required this.locationText,
    this.etaText = '',
    required this.phoneNumber,
    required this.servicesOffered,
    this.isAvailable = true,
    this.isFavorite = false,
    this.photoCount = 4,
    required this.startingPrice,
    required this.vehiclePrices,
    this.is24x7 = true,
    this.isTruck = true,
    this.isCar = true,
    this.licenseAndInsured = 'Licensed & Insured',
    this.expertStaff = '10+ people',
    this.serviceArea = '15km',
    this.trustBadges = const ['24/7 Live Support', 'Cash/Card/UPI', 'No Hidden Charges'],
    this.highlights = const ['Certified Drivers', 'GPS Tracking', 'Transparent Pricing'],
    this.vehicleSupported = const [
      'Two Wheeler / Bike',
      'Four Wheeler / Car',
      'Commercial Vehicle',
      'Heavy Vehicle (Bus / Truck)',
    ],
    this.workingDays = 'Monday - Sunday',
    this.workingHours = '24 Hours (Emergency Towing)',
  });

  TowingServiceModel copyWith({
    String? id,
    String? name,
    String? logoPath,
    String? imagePath,
    double? rating,
    int? reviewCount,
    String? distanceText,
    String? locationText,
    String? etaText,
    String? phoneNumber,
    List<String>? servicesOffered,
    bool? isAvailable,
    bool? isFavorite,
    int? photoCount,
    double? startingPrice,
    Map<String, double>? vehiclePrices,
    bool? is24x7,
    bool? isTruck,
    bool? isCar,
    String? licenseAndInsured,
    String? expertStaff,
    String? serviceArea,
    List<String>? trustBadges,
    List<String>? highlights,
    List<String>? vehicleSupported,
    String? workingDays,
    String? workingHours,
  }) {
    return TowingServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoPath: logoPath ?? this.logoPath,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceText: distanceText ?? this.distanceText,
      locationText: locationText ?? this.locationText,
      etaText: etaText ?? this.etaText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
      photoCount: photoCount ?? this.photoCount,
      startingPrice: startingPrice ?? this.startingPrice,
      vehiclePrices: vehiclePrices ?? this.vehiclePrices,
      is24x7: is24x7 ?? this.is24x7,
      isTruck: isTruck ?? this.isTruck,
      isCar: isCar ?? this.isCar,
      licenseAndInsured: licenseAndInsured ?? this.licenseAndInsured,
      expertStaff: expertStaff ?? this.expertStaff,
      serviceArea: serviceArea ?? this.serviceArea,
      trustBadges: trustBadges ?? this.trustBadges,
      highlights: highlights ?? this.highlights,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
    );
  }
}
