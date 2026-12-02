class DoorstepServiceModel {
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
  final String experience;
  final String workers;
  final String aboutText;
  final String etaText;
  final String closesAtText;
  final bool isVerified;
  final List<String> supportedBrands;
  final List<String> vehicleSupported;
  final String serviceArea;
  final String workingDays;
  final String workingHours;

  const DoorstepServiceModel({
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
    required this.experience,
    required this.workers,
    required this.aboutText,
    this.etaText = '5 mins',
    this.closesAtText = '08:00 AM - 08:00 PM',
    this.isVerified = true,
    this.supportedBrands = const ['Suzuki', 'Tata', 'Honda', 'Toyota', 'BMW', 'Kia'],
    this.vehicleSupported = const [
      'Two Wheeler / Bike',
      'Four Wheeler / Car',
      'Commercial Vehicle',
    ],
    this.serviceArea = 'Within 25 km',
    this.workingDays = 'Monday - Saturday',
    this.workingHours = '08:00 AM - 08:00 PM',
  });

  DoorstepServiceModel copyWith({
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
    String? experience,
    String? workers,
    String? aboutText,
    String? etaText,
    String? closesAtText,
    bool? isVerified,
    List<String>? supportedBrands,
    List<String>? vehicleSupported,
    String? serviceArea,
    String? workingDays,
    String? workingHours,
  }) {
    return DoorstepServiceModel(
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
      experience: experience ?? this.experience,
      workers: workers ?? this.workers,
      aboutText: aboutText ?? this.aboutText,
      etaText: etaText ?? this.etaText,
      closesAtText: closesAtText ?? this.closesAtText,
      isVerified: isVerified ?? this.isVerified,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
      serviceArea: serviceArea ?? this.serviceArea,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
    );
  }
}

