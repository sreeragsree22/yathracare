import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Single location item in the Marketplace request payload
class MarketplaceLocationItem {
  final String address;
  final String landmark;

  const MarketplaceLocationItem({
    required this.address,
    this.landmark = '',
  });

  factory MarketplaceLocationItem.fromJson(Map<String, dynamic> json) {
    return MarketplaceLocationItem(
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'landmark': landmark,
    };
  }
}

/// Popular vehicle item in the Marketplace request and response
class MarketplacePopularVehicleModel {
  final String modelName;
  final String bodyType;
  final String fuelType;

  const MarketplacePopularVehicleModel({
    required this.modelName,
    required this.bodyType,
    required this.fuelType,
  });

  factory MarketplacePopularVehicleModel.fromJson(Map<String, dynamic> json) {
    return MarketplacePopularVehicleModel(
      modelName:
          json['model_name']?.toString() ?? json['name']?.toString() ?? '',
      bodyType: json['body_type']?.toString() ??
          json['category']?.toString() ??
          json['type']?.toString() ??
          'Hatchback',
      fuelType:
          json['fuel_type']?.toString() ?? json['fuel']?.toString() ?? 'Petrol',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'model_name': modelName,
      'body_type': bodyType,
      'fuel_type': fuelType,
    };
  }

  MarketplacePopularVehicleItem toItem({String? id}) {
    return MarketplacePopularVehicleItem(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: modelName,
      category: bodyType,
      fuelType: fuelType,
      imagePath: 'assets/images/car1.png',
    );
  }

  factory MarketplacePopularVehicleModel.fromItem(
      MarketplacePopularVehicleItem item) {
    return MarketplacePopularVehicleModel(
      modelName: item.name,
      bodyType: item.category,
      fuelType: item.fuelType,
    );
  }
}

/// Data model representing Marketplace business details as expected and returned by:
/// - POST `/api/market-place/business-details`
/// - GET `/api/market-place/business-details?branch_id={branch_id}`
class MarketplaceBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<MarketplaceLocationItem> locations;
  final String serviceRadius;
  final List<String> brandsSupported;
  final List<MarketplacePopularVehicleModel> popularVehicles;
  final List<String> availableVehicleTypes;
  final List<String> whyChooseUs;
  final bool vehicleHomeDeliveryAvailable;
  final String about;
  final List<String> languagesKnown;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const MarketplaceBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    this.locations = const [],
    this.serviceRadius = '10km',
    this.brandsSupported = const [],
    this.popularVehicles = const [],
    this.availableVehicleTypes = const [],
    this.whyChooseUs = const [],
    this.vehicleHomeDeliveryAvailable = true,
    this.about = '',
    this.languagesKnown = const [],
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.branch,
    this.branches,
    this.locationItems,
  });

  MarketplaceBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<MarketplaceLocationItem>? locations,
    String? serviceRadius,
    List<String>? brandsSupported,
    List<MarketplacePopularVehicleModel>? popularVehicles,
    List<String>? availableVehicleTypes,
    List<String>? whyChooseUs,
    bool? vehicleHomeDeliveryAvailable,
    String? about,
    List<String>? languagesKnown,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locationItems,
  }) {
    return MarketplaceBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      brandsSupported: brandsSupported ?? this.brandsSupported,
      popularVehicles: popularVehicles ?? this.popularVehicles,
      availableVehicleTypes:
          availableVehicleTypes ?? this.availableVehicleTypes,
      whyChooseUs: whyChooseUs ?? this.whyChooseUs,
      vehicleHomeDeliveryAvailable:
          vehicleHomeDeliveryAvailable ?? this.vehicleHomeDeliveryAvailable,
      about: about ?? this.about,
      languagesKnown: languagesKnown ?? this.languagesKnown,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      branch: branch ?? this.branch,
      branches: branches ?? this.branches,
      locationItems: locationItems ?? this.locationItems,
    );
  }

  factory MarketplaceBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id (treat as String)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map && (json['branch'] as Map)['id'] != null) {
      parsedBranchId = (json['branch'] as Map)['id'].toString();
    }

    // 2. contact_number & whatsapp_number (defensive handling of plural, numeric, list, or string)
    String parsedContactNumber = '';
    if (json['contact_number'] != null &&
        json['contact_number'].toString().isNotEmpty) {
      parsedContactNumber = json['contact_number'].toString();
    } else if (json['contact_numbers'] != null) {
      if (json['contact_numbers'] is List &&
          (json['contact_numbers'] as List).isNotEmpty) {
        parsedContactNumber =
            (json['contact_numbers'] as List).first.toString();
      } else {
        parsedContactNumber = json['contact_numbers'].toString();
      }
    }

    String parsedWhatsappNumber = '';
    if (json['whatsapp_number'] != null &&
        json['whatsapp_number'].toString().isNotEmpty) {
      parsedWhatsappNumber = json['whatsapp_number'].toString();
    } else if (json['whatsapp_numbers'] != null) {
      if (json['whatsapp_numbers'] is List &&
          (json['whatsapp_numbers'] as List).isNotEmpty) {
        parsedWhatsappNumber =
            (json['whatsapp_numbers'] as List).first.toString();
      } else {
        parsedWhatsappNumber = json['whatsapp_numbers'].toString();
      }
    }

    // 3. working_hours (defensive handling of String vs List vs Map)
    String parsedWorkingHours = '';
    if (json['working_hours'] is String) {
      parsedWorkingHours = json['working_hours'] as String;
    } else if (json['working_hours'] is List &&
        (json['working_hours'] as List).isNotEmpty) {
      parsedWorkingHours = (json['working_hours'] as List).first.toString();
    } else if (json['working_hours'] is Map) {
      final m = json['working_hours'] as Map;
      final open = m['open']?.toString() ?? '';
      final close = m['close']?.toString() ?? '';
      parsedWorkingHours = open.isNotEmpty && close.isNotEmpty
          ? '$open - $close'
          : (open.isNotEmpty ? open : close);
    }
    if (parsedWorkingHours.isEmpty) {
      parsedWorkingHours = '09:00 AM - 09:00 PM';
    }

    // 4. brands_supported / brands (without duplicate values)
    final List<String> parsedBrands = [];
    final rawBrands = json['brands_supported'] ?? json['brands'];
    if (rawBrands is List) {
      final seen = <String>{};
      for (final item in rawBrands) {
        final str = item.toString().trim();
        if (str.isNotEmpty && seen.add(str)) {
          parsedBrands.add(str);
        }
      }
    }

    // 5. languages_known & languages (without duplicate values)
    final List<String> parsedLanguages = [];
    final rawLanguages = json['languages_known'] ?? json['languages'];
    if (rawLanguages is List) {
      final seen = <String>{};
      for (final item in rawLanguages) {
        final str = item.toString().trim();
        if (str.isNotEmpty && seen.add(str)) {
          parsedLanguages.add(str);
        }
      }
    }

    // 6. popular_vehicles
    final List<MarketplacePopularVehicleModel> parsedVehicles = [];
    if (json['popular_vehicles'] is List) {
      for (final v in json['popular_vehicles'] as List) {
        if (v is Map<String, dynamic>) {
          parsedVehicles.add(MarketplacePopularVehicleModel.fromJson(v));
        }
      }
    }

    // 7. available_vehicle_types
    final List<String> parsedVehicleTypes = [];
    if (json['available_vehicle_types'] is List) {
      final seen = <String>{};
      for (final item in json['available_vehicle_types'] as List) {
        final str = item.toString().trim();
        if (str.isNotEmpty && seen.add(str)) {
          parsedVehicleTypes.add(str);
        }
      }
    }

    // 8. why_choose_us / why_choose
    final List<String> parsedWhyChoose = [];
    final rawWhyChoose = json['why_choose_us'] ?? json['why_choose'];
    if (rawWhyChoose is List) {
      final seen = <String>{};
      for (final item in rawWhyChoose) {
        final str = item.toString().trim();
        if (str.isNotEmpty && seen.add(str)) {
          parsedWhyChoose.add(str);
        }
      }
    }

    // 9. vehicle_home_delivery_available
    bool parsedHomeDelivery = true;
    final rawDelivery = json['home_delivery_available'] ??
        json['vehicle_home_delivery_available'] ??
        json['delivery_available'];
    if (rawDelivery is bool) {
      parsedHomeDelivery = rawDelivery;
    } else if (rawDelivery != null) {
      final str = rawDelivery.toString().toLowerCase().trim();
      parsedHomeDelivery = str == 'true' || str == '1' || str == 'yes';
    }

    // 10. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 11. locations & locationItems
    final List<MarketplaceLocationItem> parsedLocations = [];
    final List<LocationItemModel> parsedLocationItems = [];
    if (json['locations'] is List) {
      for (final loc in json['locations'] as List) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(MarketplaceLocationItem.fromJson(loc));
          parsedLocationItems.add(LocationItemModel.fromJson(loc));
        }
      }
    }

    // 12. branches
    List<BranchModel>? parsedBranches;
    if (json['branches'] is List) {
      parsedBranches = (json['branches'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => BranchModel.fromJson(e))
          .toList();
    }

    // 13. service_radius / service_area
    final parsedServiceRadius = json['service_radius']?.toString() ??
        json['service_area']?.toString() ??
        '10km';

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return MarketplaceBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      serviceRadius: parsedServiceRadius,
      brandsSupported: parsedBrands,
      popularVehicles: parsedVehicles,
      availableVehicleTypes: parsedVehicleTypes,
      whyChooseUs: parsedWhyChoose,
      vehicleHomeDeliveryAvailable: parsedHomeDelivery,
      about: json['about']?.toString() ?? '',
      languagesKnown: parsedLanguages,
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      branch: parsedBranch,
      branches: parsedBranches,
      locationItems: parsedLocationItems,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/market-place/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'brands_supported': brandsSupported,
      'popular_vehicles': popularVehicles.map((e) => e.toJson()).toList(),
      'available_vehicle_types': availableVehicleTypes,
      'why_choose_us': whyChooseUs,
      'vehicle_home_delivery_available': vehicleHomeDeliveryAvailable,
      'about': about,
      'languages_known': languagesKnown,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'email': email,
    };
  }

  /// Converts this backend model into [ServiceBusinessDetailsModel] for the presentation layer.
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    required String categoryId,
    required String categoryTitle,
    ServiceBusinessDetailsModel? fallback,
  }) {
    final effectiveHours = workingHours.isNotEmpty
        ? workingHours
        : (fallback?.workingHours ?? '09:00 AM - 09:00 PM');

    // Requirement 8: Do not assume that locations or branches contains the selected branch at index zero.
    // Use the submitted or selected branchId to identify the current branch.
    BranchModel? matchedBranch;
    if (branches != null && branches!.isNotEmpty) {
      for (final b in branches!) {
        if (b.id == branchId) {
          matchedBranch = b;
          break;
        }
      }
    }
    if (matchedBranch == null && branch != null && branch!.id == branchId) {
      matchedBranch = branch;
    }

    final effectiveAddress = matchedBranch?.address.isNotEmpty == true
        ? matchedBranch!.address
        : (branch?.id == branchId && branch?.address.isNotEmpty == true
            ? branch!.address
            : (fallback?.address ?? ''));

    final effectiveLandmark = matchedBranch?.landmark.isNotEmpty == true
        ? matchedBranch!.landmark
        : (branch?.id == branchId && branch?.landmark.isNotEmpty == true
            ? branch!.landmark
            : (fallback?.landmark ?? ''));

    final effectiveBrands = brandsSupported.isNotEmpty
        ? brandsSupported
        : (fallback?.brands ?? const []);

    final effectiveLanguages = languagesKnown.isNotEmpty
        ? languagesKnown
        : (fallback?.languages ?? const []);

    final effectivePopularVehicles = popularVehicles.isNotEmpty
        ? popularVehicles.map((v) => v.toItem()).toList()
        : (fallback?.popularVehicles ?? const []);

    final effectiveAvailableVehicleTypes = availableVehicleTypes.isNotEmpty
        ? availableVehicleTypes
        : (fallback?.availableVehicleTypes ?? const []);

    final effectiveWhyChoose = whyChooseUs.isNotEmpty
        ? whyChooseUs
        : (fallback?.whyChoose ?? const []);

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
      locations: locationItems ?? fallback?.locations ?? const [],
      serviceArea: serviceRadius.isNotEmpty
          ? serviceRadius
          : (fallback?.serviceArea ?? '10km'),
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: effectiveHours,
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      brands: effectiveBrands,
      languages: effectiveLanguages,
      popularVehicles: effectivePopularVehicles,
      availableVehicleTypes: effectiveAvailableVehicleTypes,
      whyChoose: effectiveWhyChoose,
      deliveryAvailable: vehicleHomeDeliveryAvailable,
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [MarketplaceBusinessDetailsModel] from UI [ServiceBusinessDetailsModel]
  /// and the active branch container.
  factory MarketplaceBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    BranchModel? branch,
  }) {
    final effectiveBusinessName = details.businessName.trim().isNotEmpty
        ? details.businessName.trim()
        : (branch?.name.trim() ?? '');

    final effectiveOwnerName = details.ownerName.trim().isNotEmpty
        ? details.ownerName.trim()
        : (branch?.name.trim() ?? '');

    final effectiveAddress = details.address.trim().isNotEmpty
        ? details.address.trim()
        : (branch?.address.trim() ?? '');

    final effectiveLandmark = details.landmark.trim().isNotEmpty
        ? details.landmark.trim()
        : (branch?.landmark.trim() ?? '');

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : (branch?.contactNumber.trim() ?? '');

    final effectiveWhatsapp = details.whatsappNumber.trim().isNotEmpty
        ? details.whatsappNumber.trim()
        : (branch?.whatsappNumber.trim() ?? '');

    final effectiveWorkingDays = details.workingDays.trim().isNotEmpty
        ? details.workingDays.trim()
        : (branch?.workingDays.trim().isNotEmpty == true
            ? branch!.workingDays.trim()
            : 'Mon-Sun');

    final effectiveWorkingHours = details.workingHours.trim().isNotEmpty
        ? details.workingHours.trim()
        : (branch?.workingHours.trim().isNotEmpty == true
            ? branch!.workingHours.trim()
            : '09:00 AM - 09:00 PM');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    // Construct locations array
    List<MarketplaceLocationItem> locations = [];
    if (effectiveAddress.isNotEmpty) {
      locations.add(
        MarketplaceLocationItem(
          address: effectiveAddress,
          landmark: effectiveLandmark,
        ),
      );
    } else if (details.locations.isNotEmpty) {
      locations = details.locations
          .map((loc) => MarketplaceLocationItem(
                address: loc.address,
                landmark: loc.landmark,
              ))
          .toList();
    }

    final effectiveBrands = details.brands.isNotEmpty
        ? List<String>.from(details.brands)
        : <String>[];

    final effectiveLanguages = details.languages.isNotEmpty
        ? List<String>.from(details.languages)
        : <String>[];

    final effectivePopularVehicles = details.popularVehicles.isNotEmpty
        ? details.popularVehicles
            .map((v) => MarketplacePopularVehicleModel.fromItem(v))
            .toList()
        : <MarketplacePopularVehicleModel>[];

    final effectiveAvailableVehicleTypes =
        details.availableVehicleTypes.isNotEmpty
            ? List<String>.from(details.availableVehicleTypes)
            : <String>[];

    final effectiveWhyChoose = details.whyChoose.isNotEmpty
        ? List<String>.from(details.whyChoose)
        : <String>[];

    return MarketplaceBusinessDetailsModel(
      branchId: branchId,
      businessName: effectiveBusinessName,
      ownerName: effectiveOwnerName,
      locations: locations,
      serviceRadius: effectiveRadius,
      brandsSupported: effectiveBrands,
      popularVehicles: effectivePopularVehicles,
      availableVehicleTypes: effectiveAvailableVehicleTypes,
      whyChooseUs: effectiveWhyChoose,
      vehicleHomeDeliveryAvailable: details.deliveryAvailable,
      about: details.about.trim(),
      languagesKnown: effectiveLanguages,
      workingDays: effectiveWorkingDays,
      workingHours: effectiveWorkingHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
      branch: branch,
    );
  }
}

/// Response model for POST/GET `/api/market-place/business-details`
class MarketplaceDetailsResponse {
  final bool success;
  final String message;
  final MarketplaceBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const MarketplaceDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory MarketplaceDetailsResponse.fromJson(Map<String, dynamic> json) {
    MarketplaceBusinessDetailsModel? parsedData;
    if (json['data'] is Map<String, dynamic>) {
      parsedData = MarketplaceBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return MarketplaceDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: parsedData,
      errors: parsedErrors,
    );
  }
}
