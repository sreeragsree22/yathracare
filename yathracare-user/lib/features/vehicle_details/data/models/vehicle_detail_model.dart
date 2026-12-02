class VehicleDetailModel {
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
  final String priceStartsFromPeriod; // e.g. "month"
  final String experience;
  final String jobsCompleted;
  final String workArea;
  final String languages;
  final String aboutText;
  final bool isFavorite;
  final int photoCount;
  final String etaText;
  final String closesAtText;
  final String workers;
  final bool isVerified;
  final List<String> vehicleSupported;
  final List<String> supportedBrands;
  final String workingDays;
  final String workingHours;

  const VehicleDetailModel({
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
    this.priceStartsFromPeriod = 'month',
    required this.experience,
    required this.jobsCompleted,
    required this.workArea,
    required this.languages,
    required this.aboutText,
    this.isFavorite = false,
    this.photoCount = 10,
    this.etaText = '5 mins',
    this.closesAtText = '08:00 AM - 08:00 PM',
    this.workers = '10+Workers',
    this.isVerified = true,
    this.vehicleSupported = const [
      'Two Wheeler / Bike',
      'Four Wheeler / Car',
      'Commercial Vehicle',
    ],
    this.supportedBrands = const [
      'Suzuki',
      'Tata',
      'Honda',
      'Toyota',
      'BMW',
      'Kia',
    ],
    this.workingDays = 'Monday - Saturday',
    this.workingHours = '08:30 AM - 07:30 PM',
  });

  VehicleDetailModel copyWith({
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
    String? priceStartsFromPeriod,
    String? experience,
    String? jobsCompleted,
    String? workArea,
    String? languages,
    String? aboutText,
    bool? isFavorite,
    int? photoCount,
    String? etaText,
    String? closesAtText,
    String? workers,
    bool? isVerified,
    List<String>? vehicleSupported,
    List<String>? supportedBrands,
    String? workingDays,
    String? workingHours,
  }) {
    return VehicleDetailModel(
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
      priceStartsFromPeriod: priceStartsFromPeriod ?? this.priceStartsFromPeriod,
      experience: experience ?? this.experience,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      workArea: workArea ?? this.workArea,
      languages: languages ?? this.languages,
      aboutText: aboutText ?? this.aboutText,
      isFavorite: isFavorite ?? this.isFavorite,
      photoCount: photoCount ?? this.photoCount,
      etaText: etaText ?? this.etaText,
      closesAtText: closesAtText ?? this.closesAtText,
      workers: workers ?? this.workers,
      isVerified: isVerified ?? this.isVerified,
      vehicleSupported: vehicleSupported ?? this.vehicleSupported,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
    );
  }
}
