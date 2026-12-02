import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Single location item in the Vehicle Detailing request and response payload.
class VehicleDetailingLocationItem {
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

  const VehicleDetailingLocationItem({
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

  factory VehicleDetailingLocationItem.fromJson(Map<String, dynamic> json) {
    return VehicleDetailingLocationItem(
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

/// Data model representing Vehicle Detailing business details as expected and returned by:
/// - POST `/api/vehicle-detailing/business-details`
/// - GET `/api/vehicle-detailing/business-details?branch_id={branch_id}`
class VehicleDetailingBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final BranchModel? branch;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<VehicleDetailingLocationItem> locations;
  final List<BranchModel> branches;
  final String serviceRadius;
  final List<String> languagesKnown;
  final List<String> brandsSupported;
  final List<String> vehiclesSupported;
  final String about;
  final int? yearsOfExperience;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final String landmark;
  final String address;

  const VehicleDetailingBusinessDetailsModel({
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
    this.languagesKnown = const [],
    this.brandsSupported = const [],
    this.vehiclesSupported = const [],
    this.about = '',
    this.yearsOfExperience,
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.landmark = '',
    this.address = '',
  });

  VehicleDetailingBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    BranchModel? branch,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<VehicleDetailingLocationItem>? locations,
    List<BranchModel>? branches,
    String? serviceRadius,
    List<String>? languagesKnown,
    List<String>? brandsSupported,
    List<String>? vehiclesSupported,
    String? about,
    int? yearsOfExperience,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    String? landmark,
    String? address,
  }) {
    return VehicleDetailingBusinessDetailsModel(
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
      languagesKnown: languagesKnown ?? this.languagesKnown,
      brandsSupported: brandsSupported ?? this.brandsSupported,
      vehiclesSupported: vehiclesSupported ?? this.vehiclesSupported,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      landmark: landmark ?? this.landmark,
      address: address ?? this.address,
    );
  }

  factory VehicleDetailingBusinessDetailsModel.fromJson(
      Map<String, dynamic> json) {
    // 1. branch_id resolution
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString().trim();
    } else if (json['branch'] is Map && json['branch']['id'] != null) {
      parsedBranchId = json['branch']['id'].toString().trim();
    }

    // 2. Embedded BranchModel resolution
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch = BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
      if (parsedBranchId.isEmpty && parsedBranch.id.isNotEmpty) {
        parsedBranchId = parsedBranch.id;
      }
    }

    // 3. Multi-branch array resolution
    final List<BranchModel> parsedBranches = [];
    if (json['branches'] is List) {
      for (final b in json['branches'] as List) {
        if (b is Map<String, dynamic>) {
          parsedBranches.add(BranchModel.fromJson(b));
        }
      }
    }

    // 4. Locations array resolution
    final List<VehicleDetailingLocationItem> parsedLocations = [];
    if (json['locations'] is List) {
      for (final loc in json['locations'] as List) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(VehicleDetailingLocationItem.fromJson(loc));
        }
      }
    }

    // 5. contact_number & whatsapp_number
    String parsedContactNumber = '';
    if (json['contact_number'] != null) {
      parsedContactNumber = json['contact_number'].toString().trim();
    } else if (json['contact_numbers'] is List &&
        (json['contact_numbers'] as List).isNotEmpty) {
      parsedContactNumber =
          (json['contact_numbers'] as List).first.toString().trim();
    }

    String parsedWhatsappNumber = '';
    if (json['whatsapp_number'] != null) {
      parsedWhatsappNumber = json['whatsapp_number'].toString().trim();
    } else if (json['whatsapp_numbers'] is List &&
        (json['whatsapp_numbers'] as List).isNotEmpty) {
      parsedWhatsappNumber =
          (json['whatsapp_numbers'] as List).first.toString().trim();
    }

    // 6. working_hours
    String parsedWorkingHours = '09:00 - 21:00';
    if (json['working_hours'] is List) {
      parsedWorkingHours = (json['working_hours'] as List).join(' - ');
    } else if (json['working_hours'] != null) {
      parsedWorkingHours = json['working_hours'].toString();
    }

    // 7. service_radius
    final parsedServiceRadius = json['service_radius']?.toString() ??
        json['service_area']?.toString() ??
        '10km';

    // 8. languages_known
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

    // 9. brands_supported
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

    // 10. vehicles_supported
    final List<String> parsedVehiclesSupported = [];
    if (json['vehicles_supported'] is List) {
      for (final v in json['vehicles_supported'] as List) {
        final str = v.toString().trim();
        if (str.isNotEmpty) parsedVehiclesSupported.add(str);
      }
    }

    // 11. years_of_experience
    int? parsedYears;
    if (json['years_of_experience'] != null) {
      parsedYears = int.tryParse(json['years_of_experience'].toString());
    }

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return VehicleDetailingBusinessDetailsModel(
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
      languagesKnown: parsedLanguages,
      brandsSupported: parsedBrands,
      vehiclesSupported: parsedVehiclesSupported,
      about: json['about']?.toString() ?? '',
      yearsOfExperience: parsedYears,
      workingDays: json['working_days']?.toString() ?? 'mon',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/vehicle-detailing/business-details`
  Map<String, dynamic> toJson() {
    return {
      if (branchId.isNotEmpty) 'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'languages_known': languagesKnown,
      if (brandsSupported.isNotEmpty) 'brands_supported': brandsSupported,
      if (vehiclesSupported.isNotEmpty) 'vehicles_supported': vehiclesSupported,
      'about': about,
      'years_of_experience': yearsOfExperience ?? 0,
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
    BranchModel? matchedBranch;
    if (branchId.isNotEmpty && branches.isNotEmpty) {
      matchedBranch = branches.where((b) => b.id == branchId).firstOrNull;
    }

    final effectiveAddress = address.isNotEmpty
        ? address
        : (matchedBranch?.address.isNotEmpty == true
            ? matchedBranch!.address
            : (branch?.address.isNotEmpty == true
                ? branch!.address
                : (locations.isNotEmpty
                    ? locations.first.address
                    : (fallback?.address ?? ''))));

    final effectiveLandmark = landmark.isNotEmpty
        ? landmark
        : (matchedBranch?.landmark.isNotEmpty == true
            ? matchedBranch!.landmark
            : (branch?.landmark.isNotEmpty == true
                ? branch!.landmark
                : (locations.isNotEmpty
                    ? locations.first.landmark
                    : (fallback?.landmark ?? ''))));

    final effectiveContact = contactNumber.isNotEmpty
        ? contactNumber
        : (fallback?.contactNumber ?? '');

    final effectiveWhatsapp = whatsappNumber.isNotEmpty
        ? whatsappNumber
        : (fallback?.whatsappNumber ?? '');

    final effectiveVehicles = vehiclesSupported.isNotEmpty
        ? vehiclesSupported
        : (fallback?.supportedVehicleTypes ?? const []);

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
          : (fallback?.workingDays ?? 'mon'),
      workingHours: workingHours.isNotEmpty
          ? workingHours
          : (fallback?.workingHours ?? '09:00 - 21:00'),
      contactNumbers: effectiveContact.isNotEmpty
          ? [effectiveContact]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: effectiveWhatsapp.isNotEmpty
          ? [effectiveWhatsapp]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      yearsOfExperience: yearsOfExperience ?? fallback?.yearsOfExperience,
      languages: languagesKnown.isNotEmpty
          ? languagesKnown
          : (fallback?.languages ?? const []),
      brands: brandsSupported.isNotEmpty
          ? brandsSupported
          : (fallback?.brands ?? const []),
      supportedVehicleTypes: effectiveVehicles,
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [VehicleDetailingBusinessDetailsModel] ready to be sent in POST from the current UI state.
  factory VehicleDetailingBusinessDetailsModel.fromServiceBusinessDetails({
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
            : 'mon');

    final effectiveHours = details.workingHours.trim().isNotEmpty
        ? details.workingHours.trim()
        : (branch.workingHours.trim().isNotEmpty
            ? branch.workingHours.trim()
            : '09:00 - 21:00');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : branch.contactNumber.trim();

    final effectiveWhatsapp = details.whatsappNumber.trim().isNotEmpty
        ? details.whatsappNumber.trim()
        : branch.whatsappNumber.trim();

    final locationPayload = [
      VehicleDetailingLocationItem(
        address: effectiveAddr,
        landmark: effectiveLandmark,
        isPrimary: branch.isPrimary,
      ),
    ];

    return VehicleDetailingBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : branch.name.trim(),
      ownerName: details.ownerName.trim().isNotEmpty
          ? details.ownerName.trim()
          : 'John Davis',
      locations: locationPayload,
      serviceRadius: effectiveRadius,
      languagesKnown:
          details.languages.isNotEmpty ? details.languages : const [],
      brandsSupported: details.brands.isNotEmpty ? details.brands : const [],
      vehiclesSupported: details.supportedVehicleTypes.isNotEmpty
          ? details.supportedVehicleTypes
          : const [],
      about: details.about.trim(),
      yearsOfExperience: details.yearsOfExperience ?? 0,
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim().isNotEmpty
          ? details.email.trim()
          : 'example@gmail.com',
    );
  }
}

/// Standard response wrapper for Vehicle Detailing details API.
class VehicleDetailingDetailsResponse {
  final bool success;
  final String message;
  final VehicleDetailingBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const VehicleDetailingDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory VehicleDetailingDetailsResponse.fromJson(Map<String, dynamic> json) {
    return VehicleDetailingDetailsResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? VehicleDetailingBusinessDetailsModel.fromJson(
              json['data'] as Map<String, dynamic>)
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
