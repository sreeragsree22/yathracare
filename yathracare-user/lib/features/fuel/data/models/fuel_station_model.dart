class FuelStationModel {
  final String id;
  final String name;
  final String logoPath;
  final String imagePath;
  final double rating;
  final int reviewCount;
  final bool isOpen;
  final String isOpenText;
  final String distanceText;
  final String etaText;
  final String locationText;
  final double? petrolPrice;
  final double? dieselPrice;
  final double? cngPrice;
  final bool petrolInStock;
  final bool dieselInStock;
  final bool cngInStock;
  final List<String> amenities;
  final List<String> highlights;
  final List<String> availableFuelTypes;
  final String workingDays;
  final String workingHours;
  final bool isFavorite;
  final int photoCount;
  final bool preOrderFuelAvailable;
  final String phoneNumber;

  const FuelStationModel({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.imagePath,
    required this.rating,
    required this.reviewCount,
    required this.isOpen,
    this.isOpenText = 'Open Now',
    required this.distanceText,
    required this.etaText,
    required this.locationText,
    this.petrolPrice,
    this.dieselPrice,
    this.cngPrice,
    this.petrolInStock = true,
    this.dieselInStock = true,
    this.cngInStock = true,
    required this.amenities,
    required this.highlights,
    this.isFavorite = false,
    this.photoCount = 5,
    this.preOrderFuelAvailable = true,
    this.availableFuelTypes = const [],
    this.workingDays = 'Monday - Sunday',
    this.workingHours = '24 Hours (Open All Day)',
    this.phoneNumber = '',
  });

  FuelStationModel copyWith({
    String? id,
    String? name,
    String? logoPath,
    String? imagePath,
    double? rating,
    int? reviewCount,
    bool? isOpen,
    String? isOpenText,
    String? distanceText,
    String? etaText,
    String? locationText,
    double? petrolPrice,
    double? dieselPrice,
    double? cngPrice,
    bool? petrolInStock,
    bool? dieselInStock,
    bool? cngInStock,
    List<String>? amenities,
    List<String>? highlights,
    bool? isFavorite,
    int? photoCount,
    bool? preOrderFuelAvailable,
    List<String>? availableFuelTypes,
    String? workingDays,
    String? workingHours,
    String? phoneNumber,
  }) {
    return FuelStationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoPath: logoPath ?? this.logoPath,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOpen: isOpen ?? this.isOpen,
      isOpenText: isOpenText ?? this.isOpenText,
      distanceText: distanceText ?? this.distanceText,
      etaText: etaText ?? this.etaText,
      locationText: locationText ?? this.locationText,
      petrolPrice: petrolPrice ?? this.petrolPrice,
      dieselPrice: dieselPrice ?? this.dieselPrice,
      cngPrice: cngPrice ?? this.cngPrice,
      petrolInStock: petrolInStock ?? this.petrolInStock,
      dieselInStock: dieselInStock ?? this.dieselInStock,
      cngInStock: cngInStock ?? this.cngInStock,
      amenities: amenities ?? this.amenities,
      highlights: highlights ?? this.highlights,
      isFavorite: isFavorite ?? this.isFavorite,
      photoCount: photoCount ?? this.photoCount,
      preOrderFuelAvailable: preOrderFuelAvailable ?? this.preOrderFuelAvailable,
      availableFuelTypes: availableFuelTypes ?? this.availableFuelTypes,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}
