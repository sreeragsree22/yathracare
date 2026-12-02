class TaxiModel {
  final String id;
  final String name;
  final double rating;
  final String category;
  final int seatsCount;
  final String distanceText;
  final String etaText;
  final String imagePath;
  final String driverName;
  final bool isAvailable;
  final String locationText;
  final String phoneNumber;

  const TaxiModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.category,
    required this.seatsCount,
    required this.distanceText,
    required this.etaText,
    required this.imagePath,
    required this.driverName,
    this.isAvailable = true,
    this.locationText = 'MG Road, Trivandrum',
    this.phoneNumber = '',
  });
}

class TaxiPartnerModel {
  final String id;
  final String name;
  final double rating;
  final String imagePath;
  final String phoneNumber;
  final bool isVerified;
  final List<TaxiVehicleModel> vehicles;
  final String aboutText;
  final String workingDays;
  final String workingHours;
  final List<String> supportedBrands;
  final String locationText;

  const TaxiPartnerModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.imagePath,
    required this.phoneNumber,
    this.isVerified = true,
    required this.vehicles,
    this.aboutText =
        'Providing safe, reliable, and prompt taxi services with experienced drivers and well-maintained vehicles. Available for local and outstation trips.',
    this.workingDays = 'Monday - Sunday',
    this.workingHours = '24 Hours (Open All Day)',
    this.supportedBrands = const ['Suzuki', 'Toyota', 'Tata', 'Hyundai', 'Honda', 'Mahindra'],
    this.locationText = 'Central Station Road, Thampanoor, Trivandrum - 695001',
  });
}

class TaxiVehicleModel {
  final String id;
  final String name;
  final String modelName;
  final double rating;
  final String licensePlate;
  final String category;
  final int? seatingCapacity;
  final String color;
  final String distanceText;
  final bool isAvailable;
  final String imagePath;
  final String locationText;

  const TaxiVehicleModel({
    required this.id,
    required this.name,
    this.modelName = '',
    required this.rating,
    this.licensePlate = '',
    required this.category,
    this.seatingCapacity,
    required this.color,
    required this.distanceText,
    this.isAvailable = true,
    required this.imagePath,
    this.locationText = 'Thampanoor, Trivandrum',
  });
}

