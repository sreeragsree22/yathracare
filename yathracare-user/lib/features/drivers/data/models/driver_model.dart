class DriverModel {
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
  final String priceStartsFromPeriod; // e.g. "hr" or "day"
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
  
  // Driver specific fields
  final String age;
  final String licenseNumber;
  final String licenseValidity;
  final String vehicleType;
  final String statusText; // Available / Busy
  final List<String> vehicleCategories;
  final String workingDays;
  final String workingHours;
  final List<String> supportedBrands;
  final String gender;
  final String availabilityType;

  const DriverModel({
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
    this.priceStartsFromPeriod = 'hr',
    required this.experience,
    required this.jobsCompleted,
    required this.workArea,
    required this.languages,
    required this.aboutText,
    this.isFavorite = false,
    this.photoCount = 10,
    this.etaText = '15-20 mins',
    this.closesAtText = '08:00 AM - 08:00 PM',
    this.workers = '10+Workers',
    this.isVerified = true,
    required this.age,
    this.licenseNumber = '',
    this.licenseValidity = '',
    required this.vehicleType,
    this.statusText = 'Available',
    this.vehicleCategories = const ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
    this.workingDays = 'Mon - Sat',
    this.workingHours = '08:00 AM - 08:00 PM',
    this.supportedBrands = const ['Suzuki', 'Tata', 'Toyota', 'Honda', 'Hyundai', 'Mahindra'],
    this.gender = 'Male',
    this.availabilityType = 'Full Time',
  });

  DriverModel copyWith({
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
    String? age,
    String? licenseNumber,
    String? licenseValidity,
    String? vehicleType,
    String? statusText,
    List<String>? vehicleCategories,
    String? workingDays,
    String? workingHours,
    List<String>? supportedBrands,
    String? gender,
    String? availabilityType,
  }) {
    return DriverModel(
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
      age: age ?? this.age,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseValidity: licenseValidity ?? this.licenseValidity,
      vehicleType: vehicleType ?? this.vehicleType,
      statusText: statusText ?? this.statusText,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      supportedBrands: supportedBrands ?? this.supportedBrands,
      gender: gender ?? this.gender,
      availabilityType: availabilityType ?? this.availabilityType,
    );
  }
}
