import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Single location item in the Rental business details request and response payload.
class RentalLocationItem {
  final String? id;
  final String? name;
  final String address;
  final String landmark;
  final bool isPrimary;
  final double? latitude;
  final double? longitude;
  final String? contactNumber;
  final String? whatsappNumber;
  final String? workingDays;
  final String? workingHours;

  const RentalLocationItem({
    this.id,
    this.name,
    required this.address,
    required this.landmark,
    this.isPrimary = true,
    this.latitude,
    this.longitude,
    this.contactNumber,
    this.whatsappNumber,
    this.workingDays,
    this.workingHours,
  });

  factory RentalLocationItem.fromJson(Map<String, dynamic> json) {
    return RentalLocationItem(
      id: json['id']?.toString(),
      name: json['name']?.toString(),
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      isPrimary: json['is_primary'] as bool? ?? true,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      contactNumber: json['contact_number']?.toString(),
      whatsappNumber: json['whatsapp_number']?.toString(),
      workingDays: json['working_days']?.toString(),
      workingHours: json['working_hours']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'landmark': landmark,
      'is_primary': isPrimary,
    };
  }
}

/// Car Rental configuration object.
class CarRentalDetailsModel {
  final List<String> availableCarTypes;
  final List<String> popularRentalCars;
  final List<String> whyChooseUs;
  final bool doorstepCarDeliveryAvailable;

  const CarRentalDetailsModel({
    this.availableCarTypes = const [],
    this.popularRentalCars = const [],
    this.whyChooseUs = const [],
    this.doorstepCarDeliveryAvailable = false,
  });

  CarRentalDetailsModel copyWith({
    List<String>? availableCarTypes,
    List<String>? popularRentalCars,
    List<String>? whyChooseUs,
    bool? doorstepCarDeliveryAvailable,
  }) {
    return CarRentalDetailsModel(
      availableCarTypes: availableCarTypes ?? this.availableCarTypes,
      popularRentalCars: popularRentalCars ?? this.popularRentalCars,
      whyChooseUs: whyChooseUs ?? this.whyChooseUs,
      doorstepCarDeliveryAvailable:
          doorstepCarDeliveryAvailable ?? this.doorstepCarDeliveryAvailable,
    );
  }

  factory CarRentalDetailsModel.fromJson(Map<String, dynamic> json) {
    return CarRentalDetailsModel(
      availableCarTypes: (json['available_car_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      popularRentalCars: (json['popular_rental_cars'] as List<dynamic>?)
              ?.map((e) =>
                  e is Map ? (e['name']?.toString() ?? '') : e.toString())
              .where((s) => s.isNotEmpty)
              .toList() ??
          const [],
      whyChooseUs: (json['why_choose_us'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      doorstepCarDeliveryAvailable:
          json['doorstep_car_delivery_available'] as bool? ??
              json['doorstep_delivery_available'] as bool? ??
              false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'available_car_types': availableCarTypes,
      'popular_rental_cars': popularRentalCars,
      'why_choose_us': whyChooseUs,
      'doorstep_car_delivery_available': doorstepCarDeliveryAvailable,
    };
  }
}

/// Bike Rental configuration object.
class BikeRentalDetailsModel {
  final List<String> availableBikeTypes;
  final List<String> popularRentalBikes;
  final List<String> whyChooseUs;
  final bool doorstepBikeDeliveryAvailable;

  const BikeRentalDetailsModel({
    this.availableBikeTypes = const [],
    this.popularRentalBikes = const [],
    this.whyChooseUs = const [],
    this.doorstepBikeDeliveryAvailable = false,
  });

  BikeRentalDetailsModel copyWith({
    List<String>? availableBikeTypes,
    List<String>? popularRentalBikes,
    List<String>? whyChooseUs,
    bool? doorstepBikeDeliveryAvailable,
  }) {
    return BikeRentalDetailsModel(
      availableBikeTypes: availableBikeTypes ?? this.availableBikeTypes,
      popularRentalBikes: popularRentalBikes ?? this.popularRentalBikes,
      whyChooseUs: whyChooseUs ?? this.whyChooseUs,
      doorstepBikeDeliveryAvailable:
          doorstepBikeDeliveryAvailable ?? this.doorstepBikeDeliveryAvailable,
    );
  }

  factory BikeRentalDetailsModel.fromJson(Map<String, dynamic> json) {
    return BikeRentalDetailsModel(
      availableBikeTypes: (json['available_bike_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      popularRentalBikes: (json['popular_rental_bikes'] as List<dynamic>?)
              ?.map((e) =>
                  e is Map ? (e['name']?.toString() ?? '') : e.toString())
              .where((s) => s.isNotEmpty)
              .toList() ??
          const [],
      whyChooseUs: (json['why_choose_us'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      doorstepBikeDeliveryAvailable:
          json['doorstep_bike_delivery_available'] as bool? ??
              json['doorstep_delivery_available'] as bool? ??
              false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'available_bike_types': availableBikeTypes,
      'popular_rental_bikes': popularRentalBikes,
      'why_choose_us': whyChooseUs,
      'doorstep_bike_delivery_available': doorstepBikeDeliveryAvailable,
    };
  }
}

/// Data model representing Rental business details as expected and returned by:
/// - POST `/api/rental/business-details`
/// - GET `/api/rental/business-details?branch_id={branch_id}`
class RentalBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final BranchModel? branch;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<RentalLocationItem> locations;
  final List<BranchModel> branches;
  final String serviceRadius;
  final List<String> brandsSupported;
  final CarRentalDetailsModel carRental;
  final BikeRentalDetailsModel bikeRental;
  final String about;
  final List<String> languagesKnown;
  final String workingDays;
  final String workingHours;
  final List<String> contactNumbers;
  final List<String> whatsappNumbers;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final String landmark;
  final String address;

  const RentalBusinessDetailsModel({
    this.id,
    this.providerId,
    this.branchId = '',
    this.branch,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    this.locations = const [],
    this.branches = const [],
    this.serviceRadius = '10km',
    this.brandsSupported = const [],
    this.carRental = const CarRentalDetailsModel(),
    this.bikeRental = const BikeRentalDetailsModel(),
    this.about = '',
    this.languagesKnown = const [],
    required this.workingDays,
    required this.workingHours,
    this.contactNumbers = const [],
    this.whatsappNumbers = const [],
    this.contactNumber = '',
    this.whatsappNumber = '',
    required this.email,
    this.landmark = '',
    this.address = '',
  });

  RentalBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    BranchModel? branch,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<RentalLocationItem>? locations,
    List<BranchModel>? branches,
    String? serviceRadius,
    List<String>? brandsSupported,
    CarRentalDetailsModel? carRental,
    BikeRentalDetailsModel? bikeRental,
    String? about,
    List<String>? languagesKnown,
    String? workingDays,
    String? workingHours,
    List<String>? contactNumbers,
    List<String>? whatsappNumbers,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    String? landmark,
    String? address,
  }) {
    return RentalBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      branch: branch ?? this.branch,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      branches: branches ?? this.branches,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      brandsSupported: brandsSupported ?? this.brandsSupported,
      carRental: carRental ?? this.carRental,
      bikeRental: bikeRental ?? this.bikeRental,
      about: about ?? this.about,
      languagesKnown: languagesKnown ?? this.languagesKnown,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumbers: contactNumbers ?? this.contactNumbers,
      whatsappNumbers: whatsappNumbers ?? this.whatsappNumbers,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      landmark: landmark ?? this.landmark,
      address: address ?? this.address,
    );
  }

  factory RentalBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id (treat as String)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map && (json['branch'] as Map)['id'] != null) {
      parsedBranchId = (json['branch'] as Map)['id'].toString();
    }

    // 2. branch (nested object)
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 3. locations (List of objects)
    final List<RentalLocationItem> parsedLocations = [];
    if (json['locations'] is List) {
      for (final item in json['locations'] as List) {
        if (item is Map<String, dynamic>) {
          parsedLocations.add(RentalLocationItem.fromJson(item));
        }
      }
    }

    // 4. branches (List of BranchModel objects)
    final List<BranchModel> parsedBranches = [];
    if (json['branches'] is List) {
      for (final item in json['branches'] as List) {
        if (item is Map<String, dynamic>) {
          parsedBranches.add(BranchModel.fromJson(item));
        }
      }
    }

    // 5. contact_numbers (List<String>)
    final List<String> parsedContactNumbers = [];
    if (json['contact_numbers'] is List) {
      for (final n in json['contact_numbers'] as List) {
        final str = n.toString().trim();
        if (str.isNotEmpty) parsedContactNumbers.add(str);
      }
    }

    // 6. whatsapp_numbers (List<String>)
    final List<String> parsedWhatsappNumbers = [];
    if (json['whatsapp_numbers'] is List) {
      for (final n in json['whatsapp_numbers'] as List) {
        final str = n.toString().trim();
        if (str.isNotEmpty) parsedWhatsappNumbers.add(str);
      }
    }

    // 7. single contact/whatsapp fallbacks
    final parsedContactNumber = json['contact_number']?.toString() ??
        (parsedContactNumbers.isNotEmpty ? parsedContactNumbers.first : '');
    final parsedWhatsappNumber = json['whatsapp_number']?.toString() ??
        (parsedWhatsappNumbers.isNotEmpty ? parsedWhatsappNumbers.first : '');

    // 8. working_hours
    String parsedWorkingHours = '09:00 AM- 09:00 PM';
    if (json['working_hours'] is List) {
      parsedWorkingHours = (json['working_hours'] as List).join(' - ');
    } else if (json['working_hours'] != null) {
      parsedWorkingHours = json['working_hours'].toString();
    }

    // 9. service_radius
    final parsedServiceRadius = json['service_radius']?.toString() ??
        json['service_area']?.toString() ??
        '10km';

    // 10. brands_supported
    final List<String> parsedBrands = [];
    if (json['brands_supported'] is List) {
      for (final b in json['brands_supported'] as List) {
        final str = b.toString().trim();
        if (str.isNotEmpty) parsedBrands.add(str);
      }
    } else if (json['brands'] is List) {
      for (final b in json['brands'] as List) {
        final str = b.toString().trim();
        if (str.isNotEmpty) parsedBrands.add(str);
      }
    }

    // 11. languages_known
    final List<String> parsedLanguages = [];
    if (json['languages_known'] is List) {
      for (final l in json['languages_known'] as List) {
        final str = l.toString().trim();
        if (str.isNotEmpty) parsedLanguages.add(str);
      }
    } else if (json['languages'] is List) {
      for (final l in json['languages'] as List) {
        final str = l.toString().trim();
        if (str.isNotEmpty) parsedLanguages.add(str);
      }
    }

    // 12. car_rental
    CarRentalDetailsModel parsedCarRental = const CarRentalDetailsModel();
    if (json['car_rental'] is Map<String, dynamic>) {
      parsedCarRental = CarRentalDetailsModel.fromJson(
          json['car_rental'] as Map<String, dynamic>);
    }

    // 13. bike_rental
    BikeRentalDetailsModel parsedBikeRental = const BikeRentalDetailsModel();
    if (json['bike_rental'] is Map<String, dynamic>) {
      parsedBikeRental = BikeRentalDetailsModel.fromJson(
          json['bike_rental'] as Map<String, dynamic>);
    }

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return RentalBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      branch: parsedBranch,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      branches: parsedBranches,
      serviceRadius: parsedServiceRadius,
      brandsSupported: parsedBrands,
      carRental: parsedCarRental,
      bikeRental: parsedBikeRental,
      about: json['about']?.toString() ?? '',
      languagesKnown: parsedLanguages,
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      contactNumbers: parsedContactNumbers,
      whatsappNumbers: parsedWhatsappNumbers,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/rental/business-details`
  Map<String, dynamic> toJson() {
    return {
      if (branchId.isNotEmpty) 'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'brands_supported': brandsSupported,
      'car_rental': carRental.toJson(),
      'bike_rental': bikeRental.toJson(),
      'about': about,
      'languages_known': languagesKnown,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_numbers': contactNumbers,
      'whatsapp_numbers': whatsappNumbers,
      'email': email,
    };
  }

  /// Converts this backend model into [ServiceBusinessDetailsModel] for the presentation layer.
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    required String categoryId,
    required String categoryTitle,
    ServiceBusinessDetailsModel? fallback,
  }) {
    BranchModel? matchedBranch;
    if (branchId.isNotEmpty && branches.isNotEmpty) {
      matchedBranch = branches.where((b) => b.id == branchId).firstOrNull;
    }

    final effectiveAddress = address.isNotEmpty
        ? address
        : (matchedBranch?.address.isNotEmpty == true
            ? matchedBranch!.address
            : (branch?.id == branchId && branch?.address.isNotEmpty == true
                ? branch!.address
                : (locations.isNotEmpty && locations.first.address.isNotEmpty
                    ? locations.first.address
                    : (fallback?.address ?? ''))));

    final effectiveLandmark = landmark.isNotEmpty
        ? landmark
        : (matchedBranch?.landmark.isNotEmpty == true
            ? matchedBranch!.landmark
            : (branch?.id == branchId && branch?.landmark.isNotEmpty == true
                ? branch!.landmark
                : (locations.isNotEmpty && locations.first.landmark.isNotEmpty
                    ? locations.first.landmark
                    : (fallback?.landmark ?? ''))));

    final effectiveContactNumbers = contactNumbers.isNotEmpty
        ? contactNumbers
        : (contactNumber.isNotEmpty
            ? [contactNumber]
            : (fallback?.contactNumbers ?? const []));

    final effectiveWhatsappNumbers = whatsappNumbers.isNotEmpty
        ? whatsappNumbers
        : (whatsappNumber.isNotEmpty
            ? [whatsappNumber]
            : (fallback?.whatsappNumbers ?? const []));

    // Convert popular rental cars from names to RentalVehicleItem
    final List<RentalVehicleItem> carItems =
        carRental.popularRentalCars.map((name) {
      final existing = fallback?.popularCars.firstWhere(
        (p) => p.name == name,
        orElse: () => RentalVehicleItem(
          id: 'car_${name.hashCode}',
          name: name,
          vehicleType: 'Car',
          category: 'Hatchback',
          fuelType: 'Petrol',
        ),
      );
      return existing ??
          RentalVehicleItem(
            id: 'car_${name.hashCode}',
            name: name,
            vehicleType: 'Car',
            category: 'Hatchback',
            fuelType: 'Petrol',
          );
    }).toList();

    // Convert popular rental bikes from names to RentalVehicleItem
    final List<RentalVehicleItem> bikeItems =
        bikeRental.popularRentalBikes.map((name) {
      final existing = fallback?.popularBikes.firstWhere(
        (p) => p.name == name,
        orElse: () => RentalVehicleItem(
          id: 'bike_${name.hashCode}',
          name: name,
          vehicleType: 'Bike',
          category: 'Scooter',
          fuelType: 'Petrol',
        ),
      );
      return existing ??
          RentalVehicleItem(
            id: 'bike_${name.hashCode}',
            name: name,
            vehicleType: 'Bike',
            category: 'Scooter',
            fuelType: 'Petrol',
          );
    }).toList();

    return ServiceBusinessDetailsModel(
      id: id,
      providerId: providerId,
      branchId: branchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      categoryId: categoryId,
      categoryTitle: categoryTitle,
      businessName: businessName.isNotEmpty
          ? businessName
          : (fallback?.businessName ?? ''),
      ownerName: ownerName.isNotEmpty ? ownerName : (fallback?.ownerName ?? ''),
      address: effectiveAddress,
      landmark: effectiveLandmark,
      locations: fallback?.locations ?? const [],
      serviceArea: serviceRadius.isNotEmpty
          ? serviceRadius
          : (fallback?.serviceArea ?? '10km'),
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: workingHours.isNotEmpty
          ? workingHours
          : (fallback?.workingHours ?? '09:00 AM- 09:00 PM'),
      contactNumbers: effectiveContactNumbers,
      whatsappNumbers: effectiveWhatsappNumbers,
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      brands: brandsSupported.isNotEmpty
          ? brandsSupported
          : (fallback?.brands ?? const []),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      languages: languagesKnown.isNotEmpty
          ? languagesKnown
          : (fallback?.languages ?? const []),
      // Car Rental details
      availableCarTypes: carRental.availableCarTypes.isNotEmpty
          ? carRental.availableCarTypes
          : (fallback?.availableCarTypes ?? const []),
      popularCars:
          carItems.isNotEmpty ? carItems : (fallback?.popularCars ?? const []),
      carWhyChoose: carRental.whyChooseUs.isNotEmpty
          ? carRental.whyChooseUs
          : (fallback?.carWhyChoose ?? fallback?.whyChoose ?? const []),
      carDeliveryAvailable: carRental.doorstepCarDeliveryAvailable,
      // Bike Rental details
      availableBikeTypes: bikeRental.availableBikeTypes.isNotEmpty
          ? bikeRental.availableBikeTypes
          : (fallback?.availableBikeTypes ?? const []),
      popularBikes: bikeItems.isNotEmpty
          ? bikeItems
          : (fallback?.popularBikes ?? const []),
      bikeWhyChoose: bikeRental.whyChooseUs.isNotEmpty
          ? bikeRental.whyChooseUs
          : (fallback?.bikeWhyChoose ?? const []),
      bikeDeliveryAvailable: bikeRental.doorstepBikeDeliveryAvailable,
      deliveryAvailable: carRental.doorstepCarDeliveryAvailable ||
          bikeRental.doorstepBikeDeliveryAvailable,
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [RentalBusinessDetailsModel] ready to be sent in POST from the current UI state.
  factory RentalBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    required BranchModel branch,
  }) {
    final effectiveAddr = details.address.trim().isNotEmpty
        ? details.address.trim()
        : branch.address.trim();

    final effectiveLandmark = details.landmark.trim().isNotEmpty
        ? details.landmark.trim()
        : branch.landmark.trim();

    final effectiveDays = details.workingDays.trim().isNotEmpty
        ? details.workingDays.trim()
        : (branch.workingDays.trim().isNotEmpty
            ? branch.workingDays.trim()
            : 'Mon-Sun');

    final rawHours = details.workingHours.trim().isNotEmpty
        ? details.workingHours.trim()
        : (branch.workingHours.trim().isNotEmpty
            ? branch.workingHours.trim()
            : '09:00 AM- 09:00 PM');
    // Ensure format matches "09:00 AM- 09:00 PM"
    final effectiveHours = rawHours.replaceAll(' - ', '- ');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    // Build contact numbers list
    final List<String> effectiveContactNumbers = [];
    for (final num in details.contactNumbers) {
      final trimmed = num.trim();
      if (trimmed.isNotEmpty && !effectiveContactNumbers.contains(trimmed)) {
        effectiveContactNumbers.add(trimmed);
      }
    }
    if (effectiveContactNumbers.isEmpty &&
        branch.contactNumber.trim().isNotEmpty) {
      effectiveContactNumbers.add(branch.contactNumber.trim());
    }

    // Build whatsapp numbers list
    final List<String> effectiveWhatsappNumbers = [];
    for (final num in details.whatsappNumbers) {
      final trimmed = num.trim();
      if (trimmed.isNotEmpty && !effectiveWhatsappNumbers.contains(trimmed)) {
        effectiveWhatsappNumbers.add(trimmed);
      }
    }
    if (effectiveWhatsappNumbers.isEmpty &&
        branch.whatsappNumber.trim().isNotEmpty) {
      effectiveWhatsappNumbers.add(branch.whatsappNumber.trim());
    }

    final locationPayload = [
      RentalLocationItem(
        address: effectiveAddr,
        landmark: effectiveLandmark,
        isPrimary: branch.isPrimary,
      ),
    ];

    // Car rental popular cars as list of strings (empty list when none selected)
    final List<String> popularCarNames = details.popularCars
        .map((c) => c.name.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    // Bike rental popular bikes as list of strings (empty list when none selected)
    final List<String> popularBikeNames = details.popularBikes
        .map((b) => b.name.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    final carWhyChoose = details.carWhyChoose.isNotEmpty
        ? details.carWhyChoose
        : details.whyChoose;

    final bikeWhyChoose = details.bikeWhyChoose.isNotEmpty
        ? details.bikeWhyChoose
        : details.whyChoose;

    return RentalBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : branch.name.trim(),
      ownerName: details.ownerName.trim(),
      locations: locationPayload,
      serviceRadius: effectiveRadius,
      brandsSupported: details.brands,
      carRental: CarRentalDetailsModel(
        availableCarTypes: details.availableCarTypes,
        popularRentalCars: popularCarNames,
        whyChooseUs: carWhyChoose,
        doorstepCarDeliveryAvailable: details.carDeliveryAvailable,
      ),
      bikeRental: BikeRentalDetailsModel(
        availableBikeTypes: details.availableBikeTypes,
        popularRentalBikes: popularBikeNames,
        whyChooseUs: bikeWhyChoose,
        doorstepBikeDeliveryAvailable: details.bikeDeliveryAvailable,
      ),
      about: details.about.trim(),
      languagesKnown: details.languages,
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumbers: effectiveContactNumbers,
      whatsappNumbers: effectiveWhatsappNumbers,
      contactNumber: effectiveContactNumbers.isNotEmpty
          ? effectiveContactNumbers.first
          : branch.contactNumber.trim(),
      whatsappNumber: effectiveWhatsappNumbers.isNotEmpty
          ? effectiveWhatsappNumbers.first
          : branch.whatsappNumber.trim(),
      email: details.email.trim(),
      landmark: effectiveLandmark,
      address: effectiveAddr,
    );
  }
}

/// Response model for POST/GET `/api/rental/business-details`
class RentalDetailsResponse {
  final bool success;
  final String message;
  final RentalBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const RentalDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory RentalDetailsResponse.fromJson(Map<String, dynamic> json) {
    RentalBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = RentalBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    return RentalDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: details,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
