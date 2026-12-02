class TyreServiceModel {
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
  final String priceStartsFromPeriod; // e.g. "job"
  final String experience;
  final String jobsCompleted;
  final String workArea;
  final String languages;
  final String workingDays;
  final String workingHours;
  final String aboutText;
  final bool isFavorite;
  final int photoCount;
  final String etaText;
  final String closesAtText;
  final String workers;
  final bool isVerified;
  final List<String> supportedBrands;

  const TyreServiceModel({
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
    this.priceStartsFromPeriod = 'job',
    required this.experience,
    required this.jobsCompleted,
    required this.workArea,
    required this.languages,
    this.workingDays = 'Monday - Saturday',
    this.workingHours = '08:00 AM - 08:00 PM',
    required this.aboutText,
    this.isFavorite = false,
    this.photoCount = 10,
    this.etaText = '5 mins',
    this.closesAtText = '08:00 AM - 08:00 PM',
    this.workers = '10+Workers',
    this.isVerified = true,
    this.supportedBrands = const ['MRF', 'Apollo', 'CEAT', 'Michelin', 'Bridgestone', 'Goodyear'],
  });

  TyreServiceModel copyWith({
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
    String? workingDays,
    String? workingHours,
    String? aboutText,
    bool? isFavorite,
    int? photoCount,
    String? etaText,
    String? closesAtText,
    String? workers,
    bool? isVerified,
    List<String>? supportedBrands,
  }) {
    return TyreServiceModel(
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
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      aboutText: aboutText ?? this.aboutText,
      isFavorite: isFavorite ?? this.isFavorite,
      photoCount: photoCount ?? this.photoCount,
      etaText: etaText ?? this.etaText,
      closesAtText: closesAtText ?? this.closesAtText,
      workers: workers ?? this.workers,
      isVerified: isVerified ?? this.isVerified,
      supportedBrands: supportedBrands ?? this.supportedBrands,
    );
  }
}

