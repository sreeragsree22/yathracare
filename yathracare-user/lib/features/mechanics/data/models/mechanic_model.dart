class MechanicModel {
  final String id;
  final String name;
  final double rating;
  final int reviewCount;
  final int experienceYears;
  final int jobsCompleted;
  final String specialization;
  final List<String> skillsList;
  final String etaText;
  final String distanceText;
  final bool isAvailable;
  final bool isFavorite;
  final String photoPath;
  final String workArea;
  final String languages;
  final String aboutText;
  final List<String> vehicleCategories;

  final String workingDays;
  final String workingHours;
  final String phoneNumber;

  const MechanicModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.experienceYears,
    required this.jobsCompleted,
    required this.specialization,
    required this.skillsList,
    this.etaText = '15-20 mins',
    required this.distanceText,
    required this.isAvailable,
    this.isFavorite = false,
    required this.photoPath,
    this.workArea = 'Venjaramoodu, Kerala',
    this.languages = 'Malayalam, English',
    this.workingDays = 'Monday - Saturday',
    this.workingHours = '08:30 AM - 07:00 PM',
    this.phoneNumber = '+91 9769843721',
    this.aboutText =
        'I am an experienced mechanic with over 8 years in automobile repair and maintenance. I specialize in engine repair and general servicing for all car brands. Customer satisfaction is my priority.',
    this.vehicleCategories = const [
      'Four Wheeler / Car',
      'Two Wheeler / Bike',
    ],
  });

  MechanicModel copyWith({
    String? id,
    String? name,
    double? rating,
    int? reviewCount,
    int? experienceYears,
    int? jobsCompleted,
    String? specialization,
    List<String>? skillsList,
    String? etaText,
    String? distanceText,
    bool? isAvailable,
    bool? isFavorite,
    String? photoPath,
    String? workArea,
    String? languages,
    String? aboutText,
    List<String>? vehicleCategories,
    String? workingDays,
    String? workingHours,
  }) {
    return MechanicModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      experienceYears: experienceYears ?? this.experienceYears,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      specialization: specialization ?? this.specialization,
      skillsList: skillsList ?? this.skillsList,
      etaText: etaText ?? this.etaText,
      distanceText: distanceText ?? this.distanceText,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
      photoPath: photoPath ?? this.photoPath,
      workArea: workArea ?? this.workArea,
      languages: languages ?? this.languages,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      aboutText: aboutText ?? this.aboutText,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
    );
  }
}
