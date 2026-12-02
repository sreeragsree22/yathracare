import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

class MarketplacePopularVehicleItem {
  final String id;
  final String name;
  final String category; // 'Sedan', 'Hatchback', 'SUV', etc.
  final String fuelType; // 'Petrol', 'Diesel', 'Electric', 'CNG'
  final String imagePath;

  const MarketplacePopularVehicleItem({
    required this.id,
    required this.name,
    required this.category,
    required this.fuelType,
    required this.imagePath,
  });

  MarketplacePopularVehicleItem copyWith({
    String? id,
    String? name,
    String? category,
    String? fuelType,
    String? imagePath,
  }) {
    return MarketplacePopularVehicleItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      fuelType: fuelType ?? this.fuelType,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory MarketplacePopularVehicleItem.fromJson(Map<String, dynamic> json) {
    return MarketplacePopularVehicleItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Sedan',
      fuelType: json['fuel_type'] as String? ?? 'Petrol',
      imagePath: json['image_path'] as String? ?? 'assets/images/car1.png',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'fuel_type': fuelType,
      'image_path': imagePath,
    };
  }
}

class RentalVehicleItem {
  final String id;
  final String name;
  final String vehicleType; // 'Car' or 'Bike'
  final String
      category; // 'Hatchback', 'Sedan', 'SUV', 'Scooter', 'Cruiser', etc.
  final String fuelType; // 'Petrol', 'Diesel', 'Electric', 'Hybrid'
  final double? pricePerDay;
  final String imagePath;

  const RentalVehicleItem({
    required this.id,
    required this.name,
    required this.vehicleType,
    required this.category,
    required this.fuelType,
    this.pricePerDay,
    this.imagePath = 'assets/images/car1.png',
  });

  RentalVehicleItem copyWith({
    String? id,
    String? name,
    String? vehicleType,
    String? category,
    String? fuelType,
    double? pricePerDay,
    String? imagePath,
  }) {
    return RentalVehicleItem(
      id: id ?? this.id,
      name: name ?? this.name,
      vehicleType: vehicleType ?? this.vehicleType,
      category: category ?? this.category,
      fuelType: fuelType ?? this.fuelType,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory RentalVehicleItem.fromJson(Map<String, dynamic> json) {
    return RentalVehicleItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      vehicleType: json['vehicle_type'] as String? ?? 'Car',
      category: json['category'] as String? ?? 'Hatchback',
      fuelType: json['fuel_type'] as String? ?? 'Petrol',
      pricePerDay: (json['price_per_day'] as num?)?.toDouble(),
      imagePath: json['image_path'] as String? ?? 'assets/images/car1.png',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'vehicle_type': vehicleType,
      'category': category,
      'fuel_type': fuelType,
      'price_per_day': pricePerDay,
      'image_path': imagePath,
    };
  }
}

class TaxiVehicleItem {
  final String id;
  final String modelName;
  final String carNumber;
  final String vehicleType; // 'Sedan', 'SUV', 'Hatchback', 'Premium'
  final int seatingCapacity;
  final String color;
  final bool isAvailable;
  final String imagePath;

  const TaxiVehicleItem({
    required this.id,
    required this.modelName,
    this.carNumber = '',
    required this.vehicleType,
    this.seatingCapacity = 4,
    this.color = 'White',
    this.isAvailable = true,
    this.imagePath = 'assets/images/taxi.png',
  });

  TaxiVehicleItem copyWith({
    String? id,
    String? modelName,
    String? carNumber,
    String? vehicleType,
    int? seatingCapacity,
    String? color,
    bool? isAvailable,
    String? imagePath,
  }) {
    return TaxiVehicleItem(
      id: id ?? this.id,
      modelName: modelName ?? this.modelName,
      carNumber: carNumber ?? this.carNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      seatingCapacity: seatingCapacity ?? this.seatingCapacity,
      color: color ?? this.color,
      isAvailable: isAvailable ?? this.isAvailable,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory TaxiVehicleItem.fromJson(Map<String, dynamic> json) {
    return TaxiVehicleItem(
      id: json['id'] as String? ?? '',
      modelName: json['model_name'] as String? ?? '',
      carNumber: json['car_number'] as String? ?? '',
      vehicleType: json['vehicle_type'] as String? ?? 'Sedan',
      seatingCapacity: json['seating_capacity'] as int? ?? 4,
      color: json['color'] as String? ?? 'White',
      isAvailable: json['is_available'] as bool? ?? true,
      imagePath: json['image_path'] as String? ?? 'assets/images/car1.png',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'model_name': modelName,
      'car_number': carNumber,
      'vehicle_type': vehicleType,
      'seating_capacity': seatingCapacity,
      'color': color,
      'is_available': isAvailable,
      'image_path': imagePath,
    };
  }
}

class ServiceBusinessDetailsModel {
  const ServiceBusinessDetailsModel({
    this.id,
    this.providerId,
    this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    this.categoryId = '',
    this.categoryTitle = '',
    this.businessName = '',
    this.ownerName = '',
    this.address = '',
    this.landmark = '',
    this.locations = const [],
    this.serviceArea = '',
    this.workingDays = '',
    this.workingHours = '',
    this.contactNumbers = const [],
    this.whatsappNumbers = const [],
    this.email = '',
    this.brands = const [],
    this.popularVehicles = const [],
    this.about = '',
    this.yearsOfExperience,
    this.paymentMethods = const [],
    this.customersServed,
    this.languages = const [],
    this.jobsCompleted,
    this.supportedTyreBrands = const [],
    // EV Charging
    this.amenities = const [],
    this.customAmenities = const [],
    this.stationHighlights = const [],
    this.customStationHighlights = const [],
    this.totalEvSlots,
    this.availableEvSlots,
    // Towing
    this.isLicensed = false,
    this.isInsured = false,
    this.has24x7LiveSupport = false,
    this.noHiddenCharges = false,
    // Vehicle Scrap
    this.isRegistered = false,
    this.hasExpertStaff = false,
    this.isPickupAvailable = false,
    // Parking Area
    this.totalSlots,
    this.availableSlots,
    // Rental Photos
    this.rentalCarPhoto,
    this.rentalBikePhoto,
    // Marketplace & Rental
    this.availableVehicleTypes = const [],
    this.whyChoose = const [],
    this.customWhyChoose = const [],
    this.deliveryAvailable = false,
    // Rental Specific (Separated Car & Bike)
    this.availableCarTypes = const [],
    this.availableBikeTypes = const [],
    this.popularCars = const [],
    this.popularBikes = const [],
    this.carWhyChoose = const [],
    this.bikeWhyChoose = const [],
    this.carDeliveryAvailable = false,
    this.bikeDeliveryAvailable = false,
    // Vehicles Serviced (workshop, towing, detailing, drivers, doorstep, parking, services, accessories, vehicle_care)
    this.supportedVehicleTypes = const [],
    // Fuel Station
    this.availableFuelTypes = const [],
    this.reorderFuelAvailable = false,
    // Taxi Service
    this.taxiVehicles = const [],
    this.seatsAvailable,
    // Ambulance
    this.ambulanceTypes = const [],
    this.servicesOffered = const [],
    this.is24x7Available = false,
    this.serviceRadius,
    this.cctvLiveSupportAvailable = false,
    this.isManuallyEdited = false,
    this.prefilledFromCategoryTitle,
    this.latitude,
    this.longitude,
    this.rawServiceData = const {},
  });

  final dynamic id;
  final dynamic providerId;
  final String? branchId;
  final bool isEnabled;
  final bool isConfigured;

  final String categoryId;
  final String categoryTitle;
  final String businessName;
  final String ownerName;
  final String address;
  final String landmark;
  final List<LocationItemModel> locations;
  final String serviceArea;
  final String workingDays;
  final String workingHours;
  final List<String> contactNumbers;
  final List<String> whatsappNumbers;
  final String email;
  final List<String> brands;
  final double? latitude;
  final double? longitude;
  final List<MarketplacePopularVehicleItem> popularVehicles;
  final String about;
  final int? yearsOfExperience;
  final List<String> paymentMethods;
  final int? customersServed;
  final List<String> languages;
  final int? jobsCompleted;
  final List<String> supportedTyreBrands;
  // EV Charging
  final List<String> amenities;
  final List<String> customAmenities;
  final List<String> stationHighlights;
  final List<String> customStationHighlights;
  final int? totalEvSlots;
  final int? availableEvSlots;
  // Towing
  final bool isLicensed;
  final bool isInsured;
  final bool has24x7LiveSupport;
  final bool noHiddenCharges;
  // Vehicle Scrap
  final bool isRegistered;
  final bool hasExpertStaff;
  final bool isPickupAvailable;
  // Parking Area
  final int? totalSlots;
  final int? availableSlots;
  // Rental Photos
  final String? rentalCarPhoto;
  final String? rentalBikePhoto;
  // Marketplace & Rental
  final List<String> availableVehicleTypes;
  final List<String> whyChoose;
  final List<String> customWhyChoose;
  final bool deliveryAvailable;
  // Rental Specific (Separated Car & Bike)
  final List<String> availableCarTypes;
  final List<String> availableBikeTypes;
  final List<RentalVehicleItem> popularCars;
  final List<RentalVehicleItem> popularBikes;
  final List<String> carWhyChoose;
  final List<String> bikeWhyChoose;
  final bool carDeliveryAvailable;
  final bool bikeDeliveryAvailable;
  // Vehicles Serviced (workshop, towing, detailing, drivers, doorstep, parking, services, accessories, vehicle_care)
  final List<String> supportedVehicleTypes;
  // Fuel Station
  final List<String> availableFuelTypes;
  final bool reorderFuelAvailable;
  // Taxi Service
  final List<TaxiVehicleItem> taxiVehicles;
  final int? seatsAvailable;
  // Vehicle Care
  final bool cctvLiveSupportAvailable;
  // Ambulance
  final List<String> ambulanceTypes;
  final List<String> servicesOffered;
  final bool is24x7Available;
  final String? serviceRadius;

  final bool isManuallyEdited;
  final String? prefilledFromCategoryTitle;
  final Map<String, dynamic> rawServiceData;

  String get contactNumber =>
      contactNumbers.isNotEmpty ? contactNumbers.first : '';
  String get whatsappNumber =>
      whatsappNumbers.isNotEmpty ? whatsappNumbers.first : '';

  ServiceBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? categoryId,
    String? categoryTitle,
    String? businessName,
    String? ownerName,
    String? address,
    String? landmark,
    List<LocationItemModel>? locations,
    String? serviceArea,
    String? workingDays,
    String? workingHours,
    List<String>? contactNumbers,
    List<String>? whatsappNumbers,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    List<String>? brands,
    List<MarketplacePopularVehicleItem>? popularVehicles,
    String? about,
    int? yearsOfExperience,
    List<String>? paymentMethods,
    int? customersServed,
    List<String>? languages,
    int? jobsCompleted,
    List<String>? supportedTyreBrands,
    // EV Charging
    List<String>? amenities,
    List<String>? customAmenities,
    List<String>? stationHighlights,
    List<String>? customStationHighlights,
    int? totalEvSlots,
    int? availableEvSlots,
    // Towing
    bool? isLicensed,
    bool? isInsured,
    bool? has24x7LiveSupport,
    bool? noHiddenCharges,
    // Vehicle Scrap
    bool? isRegistered,
    bool? hasExpertStaff,
    bool? isPickupAvailable,
    // Parking Area
    int? totalSlots,
    int? availableSlots,
    // Rental Photos
    String? rentalCarPhoto,
    String? rentalBikePhoto,
    // Marketplace
    List<String>? availableVehicleTypes,
    List<String>? whyChoose,
    List<String>? customWhyChoose,
    bool? deliveryAvailable,
    // Rental Specific
    List<String>? availableCarTypes,
    List<String>? availableBikeTypes,
    List<RentalVehicleItem>? popularCars,
    List<RentalVehicleItem>? popularBikes,
    List<String>? carWhyChoose,
    List<String>? bikeWhyChoose,
    bool? carDeliveryAvailable,
    bool? bikeDeliveryAvailable,
    // Vehicles Serviced
    List<String>? supportedVehicleTypes,
    // Fuel Station
    List<String>? availableFuelTypes,
    bool? reorderFuelAvailable,
    // Taxi Service
    List<TaxiVehicleItem>? taxiVehicles,
    int? seatsAvailable,
    // Ambulance
    List<String>? ambulanceTypes,
    List<String>? servicesOffered,
    bool? is24x7Available,
    String? serviceRadius,
    bool? cctvLiveSupportAvailable,
    bool? isManuallyEdited,
    String? prefilledFromCategoryTitle,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    Map<String, dynamic>? rawServiceData,
  }) {
    List<String>? effectiveContactNumbers = contactNumbers;
    if (contactNumber != null) {
      effectiveContactNumbers =
          contactNumber.trim().isEmpty ? const [] : [contactNumber.trim()];
    }
    List<String>? effectiveWhatsappNumbers = whatsappNumbers;
    if (whatsappNumber != null) {
      effectiveWhatsappNumbers =
          whatsappNumber.trim().isEmpty ? const [] : [whatsappNumber.trim()];
    }

    return ServiceBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      categoryId: categoryId ?? this.categoryId,
      categoryTitle: categoryTitle ?? this.categoryTitle,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      locations: locations ?? this.locations,
      serviceArea: serviceArea ?? this.serviceArea,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumbers: effectiveContactNumbers ?? this.contactNumbers,
      whatsappNumbers: effectiveWhatsappNumbers ?? this.whatsappNumbers,
      email: email ?? this.email,
      brands: brands ?? this.brands,
      popularVehicles: popularVehicles ?? this.popularVehicles,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      customersServed: customersServed ?? this.customersServed,
      languages: languages ?? this.languages,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      supportedTyreBrands: supportedTyreBrands ?? this.supportedTyreBrands,
      // EV Charging
      amenities: amenities ?? this.amenities,
      customAmenities: customAmenities ?? this.customAmenities,
      stationHighlights: stationHighlights ?? this.stationHighlights,
      customStationHighlights:
          customStationHighlights ?? this.customStationHighlights,
      totalEvSlots: totalEvSlots ?? this.totalEvSlots,
      availableEvSlots: availableEvSlots ?? this.availableEvSlots,
      // Towing
      isLicensed: isLicensed ?? this.isLicensed,
      isInsured: isInsured ?? this.isInsured,
      has24x7LiveSupport: has24x7LiveSupport ?? this.has24x7LiveSupport,
      noHiddenCharges: noHiddenCharges ?? this.noHiddenCharges,
      // Vehicle Scrap
      isRegistered: isRegistered ?? this.isRegistered,
      hasExpertStaff: hasExpertStaff ?? this.hasExpertStaff,
      isPickupAvailable: isPickupAvailable ?? this.isPickupAvailable,
      // Parking Area
      totalSlots: totalSlots ?? this.totalSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      // Rental Photos
      rentalCarPhoto: rentalCarPhoto ?? this.rentalCarPhoto,
      rentalBikePhoto: rentalBikePhoto ?? this.rentalBikePhoto,
      // Marketplace
      availableVehicleTypes:
          availableVehicleTypes ?? this.availableVehicleTypes,
      whyChoose: whyChoose ?? this.whyChoose,
      customWhyChoose: customWhyChoose ?? this.customWhyChoose,
      deliveryAvailable: deliveryAvailable ?? this.deliveryAvailable,
      // Rental Specific
      availableCarTypes: availableCarTypes ?? this.availableCarTypes,
      availableBikeTypes: availableBikeTypes ?? this.availableBikeTypes,
      popularCars: popularCars ?? this.popularCars,
      popularBikes: popularBikes ?? this.popularBikes,
      carWhyChoose: carWhyChoose ?? this.carWhyChoose,
      bikeWhyChoose: bikeWhyChoose ?? this.bikeWhyChoose,
      carDeliveryAvailable: carDeliveryAvailable ?? this.carDeliveryAvailable,
      bikeDeliveryAvailable:
          bikeDeliveryAvailable ?? this.bikeDeliveryAvailable,
      supportedVehicleTypes:
          supportedVehicleTypes ?? this.supportedVehicleTypes,
      // Fuel Station
      availableFuelTypes: availableFuelTypes ?? this.availableFuelTypes,
      reorderFuelAvailable: reorderFuelAvailable ?? this.reorderFuelAvailable,
      // Taxi Service
      taxiVehicles: taxiVehicles ?? this.taxiVehicles,
      seatsAvailable: seatsAvailable ?? this.seatsAvailable,
      // Ambulance
      ambulanceTypes: ambulanceTypes ?? this.ambulanceTypes,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      is24x7Available: is24x7Available ?? this.is24x7Available,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      cctvLiveSupportAvailable:
          cctvLiveSupportAvailable ?? this.cctvLiveSupportAvailable,
      isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
      prefilledFromCategoryTitle:
          prefilledFromCategoryTitle ?? this.prefilledFromCategoryTitle,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      rawServiceData: rawServiceData ?? this.rawServiceData,
    );
  }

  factory ServiceBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    return ServiceBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: json['branch_id']?.toString(),
      isEnabled: json['is_enabled'] is bool ? json['is_enabled'] as bool : true,
      isConfigured: json['is_configured'] is bool
          ? json['is_configured'] as bool
          : (json['id'] != null),
      categoryId: json['category_id'] as String? ?? '',
      categoryTitle: json['category_title'] as String? ?? '',
      businessName: json['business_name'] as String? ?? '',
      ownerName: json['owner_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      locations: (json['locations'] as List<dynamic>?)
              ?.map(
                  (e) => LocationItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      serviceArea: json['service_area'] as String? ?? '',
      workingDays: json['working_days'] as String? ?? '',
      workingHours: json['working_hours'] as String? ?? '',
      contactNumbers: (json['contact_numbers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      whatsappNumbers: (json['whatsapp_numbers'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      email: json['email'] as String? ?? '',
      brands: (json['brands'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      popularVehicles: (json['popular_vehicles'] as List<dynamic>?)
              ?.map((e) => MarketplacePopularVehicleItem.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
      about: json['about'] as String? ?? '',
      yearsOfExperience: json['years_of_experience'] as int?,
      paymentMethods: (json['payment_methods'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      customersServed: json['customers_served'] as int?,
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      jobsCompleted: json['jobs_completed'] as int?,
      supportedTyreBrands: (json['supported_tyre_brands'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['MRF', 'CEAT', 'Apollo'],
      // EV Charging
      amenities: (json['amenities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      customAmenities: (json['custom_amenities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      stationHighlights: (json['station_highlights'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      customStationHighlights:
          (json['custom_station_highlights'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      totalEvSlots: json['total_ev_slots'] as int?,
      availableEvSlots: json['available_ev_slots'] as int?,
      // Towing
      isLicensed: json['is_licensed'] as bool? ?? true,
      isInsured: json['is_insured'] as bool? ?? true,
      has24x7LiveSupport: json['has_24x7_live_support'] as bool? ?? true,
      noHiddenCharges: json['no_hidden_charges'] as bool? ?? true,
      // Vehicle Scrap
      isRegistered: json['is_registered'] as bool? ?? true,
      hasExpertStaff: json['has_expert_staff'] as bool? ?? true,
      isPickupAvailable: json['is_pickup_available'] as bool? ?? true,
      // Parking Area
      totalSlots: json['total_slots'] as int? ?? json['total_parking_slots'] as int?,
      availableSlots: json['available_slots'] as int? ?? json['available_parking_slots'] as int?,
      // Rental Photos
      rentalCarPhoto: json['rental_car_photo'] as String?,
      rentalBikePhoto: json['rental_bike_photo'] as String?,
      // Marketplace
      availableVehicleTypes: (json['available_vehicle_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      whyChoose: (json['why_choose'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      customWhyChoose: (json['custom_why_choose'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      deliveryAvailable: json['delivery_available'] as bool? ?? true,
      // Rental Specific
      availableCarTypes: (json['available_car_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      availableBikeTypes: (json['available_bike_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      popularCars: (json['popular_cars'] as List<dynamic>?)
              ?.map(
                  (e) => RentalVehicleItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      popularBikes: (json['popular_bikes'] as List<dynamic>?)
              ?.map(
                  (e) => RentalVehicleItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      carWhyChoose: (json['car_why_choose'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      bikeWhyChoose: (json['bike_why_choose'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      carDeliveryAvailable: json['car_delivery_available'] as bool? ?? false,
      bikeDeliveryAvailable: json['bike_delivery_available'] as bool? ?? false,
      supportedVehicleTypes: (json['supported_vehicle_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      // Fuel Station
      availableFuelTypes: (json['available_fuel_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reorderFuelAvailable: json['reorder_fuel_available'] as bool? ?? false,
      // Taxi Service
      taxiVehicles: (json['taxi_vehicles'] as List<dynamic>?)
              ?.map((e) => TaxiVehicleItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      seatsAvailable: json['seats_available'] as int?,
      cctvLiveSupportAvailable:
          json['cctv_live_support_available'] as bool? ?? false,
      isManuallyEdited: json['is_manually_edited'] as bool? ?? false,
      prefilledFromCategoryTitle:
          json['prefilled_from_category_title'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      rawServiceData: json['raw_service_data'] is Map<String, dynamic>
          ? json['raw_service_data'] as Map<String, dynamic>
          : (json['service_data'] is Map<String, dynamic>
              ? json['service_data'] as Map<String, dynamic>
              : const {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'branch_id': branchId,
      'is_enabled': isEnabled,
      'is_configured': isConfigured,
      'category_id': categoryId,
      'category_title': categoryTitle,
      'business_name': businessName,
      'owner_name': ownerName,
      'address': address,
      'landmark': landmark,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_area': serviceArea,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_numbers': contactNumbers,
      'whatsapp_numbers': whatsappNumbers,
      'email': email,
      'brands': brands,
      'popular_vehicles': popularVehicles.map((e) => e.toJson()).toList(),
      'about': about,
      'years_of_experience': yearsOfExperience,
      'payment_methods': paymentMethods,
      'customers_served': customersServed,
      'languages': languages,
      'jobs_completed': jobsCompleted,
      'supported_tyre_brands': supportedTyreBrands,
      'amenities': amenities,
      'custom_amenities': customAmenities,
      'station_highlights': stationHighlights,
      'custom_station_highlights': customStationHighlights,
      'total_ev_slots': totalEvSlots,
      'available_ev_slots': availableEvSlots,
      'is_licensed': isLicensed,
      'is_insured': isInsured,
      'has_24x7_live_support': has24x7LiveSupport,
      'no_hidden_charges': noHiddenCharges,
      'is_registered': isRegistered,
      'has_expert_staff': hasExpertStaff,
      'is_pickup_available': isPickupAvailable,
      'total_slots': totalSlots,
      'available_slots': availableSlots,
      'rental_car_photo': rentalCarPhoto,
      'rental_bike_photo': rentalBikePhoto,
      'available_vehicle_types': availableVehicleTypes,
      'why_choose': whyChoose,
      'custom_why_choose': customWhyChoose,
      'delivery_available': deliveryAvailable,
      'available_car_types': availableCarTypes,
      'available_bike_types': availableBikeTypes,
      'popular_cars': popularCars.map((e) => e.toJson()).toList(),
      'popular_bikes': popularBikes.map((e) => e.toJson()).toList(),
      'car_why_choose': carWhyChoose,
      'bike_why_choose': bikeWhyChoose,
      'car_delivery_available': carDeliveryAvailable,
      'bike_delivery_available': bikeDeliveryAvailable,
      'supported_vehicle_types': supportedVehicleTypes,
      'available_fuel_types': availableFuelTypes,
      'reorder_fuel_available': reorderFuelAvailable,
      'taxi_vehicles': taxiVehicles.map((e) => e.toJson()).toList(),
      'seats_available': seatsAvailable,
      'cctv_live_support_available': cctvLiveSupportAvailable,
      'is_manually_edited': isManuallyEdited,
      'prefilled_from_category_title': prefilledFromCategoryTitle,
      'latitude': latitude,
      'longitude': longitude,
      'raw_service_data': rawServiceData,
    };
  }
}
