class RentalProviderModel {
  final String id;
  final String name;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final String distanceText;
  final String locationText;
  final String phoneNumber;
  final String openingHours;
  final bool isOpen;
  final bool isFavorite;
  final List<String> vehicleTypesAvailable;
  final Map<String, double> priceMatrix; // e.g. {"Hatchback": 799.0, "Sedan": 899.0, "SUV": 999.0}
  final bool deliveryAvailable;
  final int photoCount;
  final String etaText;
  final String closesAtText;

  final String? rentalCategory;
  final String workingDays;
  final String workingHours;
  final List<String> languagesKnown;

  const RentalProviderModel({
    required this.id,
    required this.name,
    required this.imagePath,
    this.rentalCategory,
    required this.rating,
    required this.reviewCount,
    required this.distanceText,
    required this.locationText,
    required this.phoneNumber,
    required this.openingHours,
    this.isOpen = true,
    this.isFavorite = false,
    required this.vehicleTypesAvailable,
    required this.priceMatrix,
    this.deliveryAvailable = true,
    this.photoCount = 10,
    this.etaText = '',
    this.closesAtText = '',
    this.workingDays = '',
    this.workingHours = '',
    this.languagesKnown = const [],
  });

  RentalProviderModel copyWith({
    String? id,
    String? name,
    String? imagePath,
    String? rentalCategory,
    double? rating,
    int? reviewCount,
    String? distanceText,
    String? locationText,
    String? phoneNumber,
    String? openingHours,
    bool? isOpen,
    bool? isFavorite,
    List<String>? vehicleTypesAvailable,
    Map<String, double>? priceMatrix,
    bool? deliveryAvailable,
    int? photoCount,
    String? etaText,
    String? closesAtText,
    String? workingDays,
    String? workingHours,
    List<String>? languagesKnown,
  }) {
    return RentalProviderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      rentalCategory: rentalCategory ?? this.rentalCategory,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceText: distanceText ?? this.distanceText,
      locationText: locationText ?? this.locationText,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      openingHours: openingHours ?? this.openingHours,
      isOpen: isOpen ?? this.isOpen,
      isFavorite: isFavorite ?? this.isFavorite,
      vehicleTypesAvailable: vehicleTypesAvailable ?? this.vehicleTypesAvailable,
      priceMatrix: priceMatrix ?? this.priceMatrix,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      photoCount: photoCount ?? this.photoCount,
      etaText: etaText ?? this.etaText,
      closesAtText: closesAtText ?? this.closesAtText,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      languagesKnown: languagesKnown ?? this.languagesKnown,
    );
  }
}

