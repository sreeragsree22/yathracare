import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Single location item in the Service Station request payload
class ServiceStationLocationItem {
  final String address;
  final String landmark;

  const ServiceStationLocationItem({
    required this.address,
    this.landmark = '',
  });

  factory ServiceStationLocationItem.fromJson(Map<String, dynamic> json) {
    return ServiceStationLocationItem(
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

/// Data model representing service station business details as expected and returned by:
/// - POST `/api/service-station/business-details`
/// - GET `/api/service-station/business-details?branch_id={branch_id}`
class ServiceStationBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<ServiceStationLocationItem> locations;
  final String serviceRadius;
  final List<String> vehiclesSupported;
  final List<String> brandsSupported;
  final String about;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const ServiceStationBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    this.locations = const [],
    this.serviceRadius = '15km',
    this.vehiclesSupported = const [],
    this.brandsSupported = const [],
    this.about = '',
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.branch,
    this.branches,
    this.locationItems,
  });

  ServiceStationBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<ServiceStationLocationItem>? locations,
    String? serviceRadius,
    List<String>? vehiclesSupported,
    List<String>? brandsSupported,
    String? about,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locationItems,
  }) {
    return ServiceStationBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      vehiclesSupported: vehiclesSupported ?? this.vehiclesSupported,
      brandsSupported: brandsSupported ?? this.brandsSupported,
      about: about ?? this.about,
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

  factory ServiceStationBusinessDetailsModel.fromJson(
      Map<String, dynamic> json) {
    // 1. branch_id (treat as String)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map &&
        (json['branch'] as Map)['id'] != null) {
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
      parsedWorkingHours = '08:30 AM - 07:30 PM';
    }

    // 4. vehicles_supported / vehicles_serviced
    List<String> parsedVehicles = [];
    final rawVehicles = json['vehicles_supported'] ?? json['vehicles_serviced'];
    if (rawVehicles is List) {
      parsedVehicles = rawVehicles.map((e) => e.toString()).toList();
    }

    // 5. brands_supported / brands
    List<String> parsedBrands = [];
    final rawBrands = json['brands_supported'] ?? json['brands'];
    if (rawBrands is List) {
      parsedBrands = rawBrands.map((e) => e.toString()).toList();
    }

    // 6. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 7. locations & locationItems
    final List<ServiceStationLocationItem> parsedLocations = [];
    final List<LocationItemModel> parsedLocationItems = [];
    if (json['locations'] is List) {
      for (final loc in json['locations'] as List) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(ServiceStationLocationItem.fromJson(loc));
          parsedLocationItems.add(LocationItemModel.fromJson(loc));
        }
      }
    }

    // 8. branches
    List<BranchModel>? parsedBranches;
    if (json['branches'] is List) {
      parsedBranches = (json['branches'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => BranchModel.fromJson(e))
          .toList();
    }

    // 9. service_radius / service_area
    final parsedServiceRadius = json['service_radius']?.toString() ??
        json['service_area']?.toString() ??
        '15km';

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return ServiceStationBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      serviceRadius: parsedServiceRadius,
      vehiclesSupported: parsedVehicles,
      brandsSupported: parsedBrands,
      about: json['about']?.toString() ?? '',
      workingDays: json['working_days']?.toString() ?? 'Mon-Sat',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      branch: parsedBranch,
      branches: parsedBranches,
      locationItems: parsedLocationItems,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/service-station/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'vehicles_supported': vehiclesSupported,
      'brands_supported': brandsSupported,
      'about': about,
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
        : (fallback?.workingHours ?? '08:30 AM - 07:30 PM');

    final effectiveAddress = branch?.address.isNotEmpty == true
        ? branch!.address
        : (locations.isNotEmpty
            ? locations.first.address
            : (fallback?.address ?? ''));

    final effectiveLandmark = branch?.landmark.isNotEmpty == true
        ? branch!.landmark
        : (locations.isNotEmpty
            ? locations.first.landmark
            : (fallback?.landmark ?? ''));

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
          : (fallback?.serviceArea ?? '15km'),
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sat'),
      workingHours: effectiveHours,
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      brands: brandsSupported.isNotEmpty
          ? brandsSupported
          : (fallback?.brands ?? const []),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      supportedVehicleTypes: vehiclesSupported.isNotEmpty
          ? vehiclesSupported
          : (fallback?.supportedVehicleTypes ?? const []),
      latitude: branch?.latitude ?? fallback?.latitude,
      longitude: branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [ServiceStationBusinessDetailsModel] from form state [ServiceBusinessDetailsModel]
  factory ServiceStationBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    BranchModel? branch,
  }) {
    // 1. Contact and WhatsApp numbers
    final contact = details.contactNumbers.isNotEmpty
        ? details.contactNumbers.first.trim()
        : (branch?.contactNumber.trim() ?? '');

    final whatsapp = details.whatsappNumbers.isNotEmpty
        ? details.whatsappNumbers.first.trim()
        : (branch?.whatsappNumber.trim() ?? contact);

    // 2. Working days and hours
    final workingDays =
        details.workingDays.isNotEmpty ? details.workingDays : 'Mon-Sat';

    final workingHours = details.workingHours.isNotEmpty
        ? details.workingHours
        : '08:30 AM - 07:30 PM';

    // 3. Service radius
    final serviceRadius = details.serviceArea.isNotEmpty
        ? details.serviceArea
        : '15km';

    // 4. Vehicles supported
    final vehiclesSupported = details.supportedVehicleTypes.isNotEmpty
        ? details.supportedVehicleTypes
        : const [
            'Two Wheeler / Bike',
            'Four Wheeler / Car',
            'Electric Vehicle (EV)',
          ];

    // 5. Brands supported
    final brandsSupported = details.brands.isNotEmpty
        ? details.brands
        : const [
            'Maruti Suzuki',
            'Hyundai',
            'Tata',
            'Honda',
          ];

    // 6. About
    final about = details.about.isNotEmpty
        ? details.about
        : 'Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.';

    // 7. Locations as an array of objects
    final List<ServiceStationLocationItem> reqLocations = [];
    if (details.locations.isNotEmpty) {
      for (final loc in details.locations) {
        final locAddr = loc.address.trim().isNotEmpty
            ? loc.address.trim()
            : (loc.isPrimary ? details.address.trim() : '');
        final locLandmark = loc.landmark.trim().isNotEmpty
            ? loc.landmark.trim()
            : (loc.isPrimary ? details.landmark.trim() : '');
        if (locAddr.isNotEmpty) {
          reqLocations.add(ServiceStationLocationItem(
            address: locAddr,
            landmark: locLandmark,
          ));
        }
      }
    }
    if (reqLocations.isEmpty) {
      final addr = details.address.trim().isNotEmpty
          ? details.address.trim()
          : (branch?.address.trim() ?? '');
      final lm = details.landmark.trim().isNotEmpty
          ? details.landmark.trim()
          : (branch?.landmark.trim() ?? '');
      reqLocations.add(ServiceStationLocationItem(
        address: addr,
        landmark: lm,
      ));
    }

    return ServiceStationBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim(),
      ownerName: details.ownerName.trim(),
      locations: reqLocations,
      serviceRadius: serviceRadius,
      vehiclesSupported: vehiclesSupported,
      brandsSupported: brandsSupported,
      about: about,
      workingDays: workingDays,
      workingHours: workingHours,
      contactNumber: contact,
      whatsappNumber: whatsapp,
      email: details.email.trim(),
      branch: branch,
    );
  }
}

/// Response model for POST and GET `/api/service-station/business-details`
class ServiceStationDetailsResponse {
  final bool success;
  final String message;
  final ServiceStationBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const ServiceStationDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ServiceStationDetailsResponse.fromJson(Map<String, dynamic> json) {
    ServiceStationBusinessDetailsModel? parsedData;
    if (json['data'] is Map<String, dynamic>) {
      parsedData = ServiceStationBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return ServiceStationDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: parsedData,
      errors: parsedErrors,
    );
  }
}
