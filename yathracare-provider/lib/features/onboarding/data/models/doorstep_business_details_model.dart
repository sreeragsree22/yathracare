import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Data model representing Doorstep Service Business Details as expected and returned by:
/// - POST `/api/doorstep-service/business-details`
class DoorstepBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final String serviceRadius;
  final List<String> vehiclesSupported;
  final List<String> brandsSupported;
  final String about;
  final int? yearsOfExperience;
  final String workingDays;
  final Map<String, String> workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final List<Map<String, dynamic>> locations;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const DoorstepBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    required this.serviceRadius,
    this.vehiclesSupported = const [],
    this.brandsSupported = const [],
    this.about = '',
    this.yearsOfExperience,
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.locations = const [],
    this.branch,
    this.branches,
    this.locationItems,
  });

  DoorstepBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    String? serviceRadius,
    List<String>? vehiclesSupported,
    List<String>? brandsSupported,
    String? about,
    int? yearsOfExperience,
    String? workingDays,
    Map<String, String>? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    List<Map<String, dynamic>>? locations,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locationItems,
  }) {
    return DoorstepBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      vehiclesSupported: vehiclesSupported ?? this.vehiclesSupported,
      brandsSupported: brandsSupported ?? this.brandsSupported,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      locations: locations ?? this.locations,
      branch: branch ?? this.branch,
      branches: branches ?? this.branches,
      locationItems: locationItems ?? this.locationItems,
    );
  }

  /// Parses working hours from a string (e.g. "09:00 AM - 09:00 PM") into a Map {"open": "...", "close": "..."}
  static Map<String, String> parseWorkingHours(String rawHours) {
    if (rawHours.contains('-')) {
      final parts = rawHours.split('-');
      if (parts.length >= 2 &&
          parts[0].trim().isNotEmpty &&
          parts[1].trim().isNotEmpty) {
        return {
          'open': parts[0].trim(),
          'close': parts[1].trim(),
        };
      }
    }
    return {'open': '09:00 AM', 'close': '09:00 PM'};
  }

  factory DoorstepBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map<String, dynamic> &&
        (json['branch'] as Map<String, dynamic>)['id'] != null) {
      parsedBranchId =
          (json['branch'] as Map<String, dynamic>)['id'].toString();
    }

    // 2. contact_number
    String parsedContactNumber = '';
    if (json['contact_number'] != null &&
        json['contact_number'].toString().isNotEmpty) {
      parsedContactNumber = json['contact_number'].toString();
    } else if (json['contact_numbers'] is List &&
        (json['contact_numbers'] as List).isNotEmpty) {
      parsedContactNumber = (json['contact_numbers'] as List).first.toString();
    }

    // 3. whatsapp_number
    String parsedWhatsappNumber = '';
    if (json['whatsapp_number'] != null &&
        json['whatsapp_number'].toString().isNotEmpty) {
      parsedWhatsappNumber = json['whatsapp_number'].toString();
    } else if (json['whatsapp_numbers'] is List &&
        (json['whatsapp_numbers'] as List).isNotEmpty) {
      parsedWhatsappNumber = (json['whatsapp_numbers'] as List).first.toString();
    }

    // 4. working_hours
    Map<String, String> parsedWorkingHours = {
      'open': '09:00 AM',
      'close': '09:00 PM'
    };
    if (json['working_hours'] is Map) {
      final m = json['working_hours'] as Map;
      parsedWorkingHours = {
        'open': m['open']?.toString() ?? '09:00 AM',
        'close': m['close']?.toString() ?? '09:00 PM',
      };
    } else if (json['working_hours'] is String) {
      parsedWorkingHours = parseWorkingHours(json['working_hours'] as String);
    } else if (json['working_hours'] is List &&
        (json['working_hours'] as List).isNotEmpty) {
      parsedWorkingHours =
          parseWorkingHours((json['working_hours'] as List).first.toString());
    }

    // 5. vehicles_supported
    List<String> parsedVehicles = [];
    if (json['vehicles_supported'] is List) {
      parsedVehicles = (json['vehicles_supported'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 6. brands_supported
    List<String> parsedBrands = [];
    if (json['brands_supported'] is List) {
      parsedBrands = (json['brands_supported'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    } else if (json['brands'] is List) {
      parsedBrands = (json['brands'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 7. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 8. locations (List of Map and LocationItemModel)
    final List<Map<String, dynamic>> rawLocations = [];
    final List<LocationItemModel> parsedLocationItems = [];
    if (json['locations'] is List) {
      for (final loc in (json['locations'] as List)) {
        if (loc is Map<String, dynamic>) {
          rawLocations.add({
            'address': loc['address']?.toString() ?? '',
            'landmark': loc['landmark']?.toString() ?? '',
          });
          parsedLocationItems.add(LocationItemModel.fromJson(loc));
        }
      }
    }

    // 9. branches
    List<BranchModel>? parsedBranches;
    if (json['branches'] is List) {
      parsedBranches = (json['branches'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => BranchModel.fromJson(e))
          .toList();
    }

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return DoorstepBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      serviceRadius: json['service_radius']?.toString() ?? '10km',
      vehiclesSupported: parsedVehicles,
      brandsSupported: parsedBrands,
      about: json['about']?.toString() ?? '',
      yearsOfExperience:
          int.tryParse(json['years_of_experience']?.toString() ?? ''),
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      locations: rawLocations,
      branch: parsedBranch,
      branches: parsedBranches,
      locationItems: parsedLocationItems,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/doorstep-service/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'service_radius': serviceRadius,
      'vehicles_supported': vehiclesSupported,
      'brands_supported': brandsSupported,
      'about': about,
      if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'email': email,
      'locations': locations,
    };
  }

  /// Converts this backend model into [ServiceBusinessDetailsModel] for the presentation layer.
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    required String categoryId,
    required String categoryTitle,
    ServiceBusinessDetailsModel? fallback,
  }) {
    final effectiveHoursStr =
        '${workingHours['open'] ?? '09:00 AM'} - ${workingHours['close'] ?? '09:00 PM'}';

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
      address: branch?.address.isNotEmpty == true
          ? branch!.address
          : (fallback?.address ?? ''),
      landmark: branch?.landmark.isNotEmpty == true
          ? branch!.landmark
          : (fallback?.landmark ?? ''),
      locations: locationItems ?? fallback?.locations ?? const [],
      serviceArea: serviceRadius.isNotEmpty
          ? serviceRadius
          : (fallback?.serviceArea ?? '10km'),
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: effectiveHoursStr.isNotEmpty
          ? effectiveHoursStr
          : (fallback?.workingHours ?? '09:00 AM - 09:00 PM'),
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      yearsOfExperience: yearsOfExperience ?? fallback?.yearsOfExperience,
      brands: brandsSupported.isNotEmpty
          ? brandsSupported
          : (fallback?.brands ?? const []),
      supportedVehicleTypes: vehiclesSupported.isNotEmpty
          ? vehiclesSupported
          : (fallback?.supportedVehicleTypes ?? const []),
      latitude: branch?.latitude ?? fallback?.latitude,
      longitude: branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [DoorstepBusinessDetailsModel] from form state [ServiceBusinessDetailsModel].
  factory DoorstepBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    BranchModel? branch,
  }) {
    String rawHours = '';
    if (details.workingHours.trim().isNotEmpty) {
      rawHours = details.workingHours.trim();
    } else if (branch != null && branch.workingHours.trim().isNotEmpty) {
      rawHours = branch.workingHours.trim();
    } else {
      rawHours = '09:00 AM - 09:00 PM';
    }

    final effectiveWorkingHours = parseWorkingHours(rawHours);

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : (branch?.contactNumber.trim().isNotEmpty == true
            ? branch!.contactNumber.trim()
            : '');

    final effectiveWhatsapp = details.whatsappNumber.trim().isNotEmpty
        ? details.whatsappNumber.trim()
        : (branch?.whatsappNumber.trim().isNotEmpty == true
            ? branch!.whatsappNumber.trim()
            : effectiveContact);

    final effectiveDays = details.workingDays.trim().isNotEmpty
        ? details.workingDays.trim()
        : (branch?.workingDays.trim().isNotEmpty == true
            ? branch!.workingDays.trim()
            : 'Mon-Sun');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    final effectiveVehicles = details.supportedVehicleTypes.isNotEmpty
        ? details.supportedVehicleTypes
        : const ['Four Wheeler / Car', 'Two Wheeler / Bike'];

    final effectiveBrands = details.brands.isNotEmpty
        ? details.brands
        : const ['Maruti Suzuki', 'Hyundai'];

    // Build locations array for payload: [{"address": ..., "landmark": ...}]
    List<Map<String, dynamic>> payloadLocations = [];
    if (details.locations.isNotEmpty) {
      payloadLocations = details.locations
          .where((loc) => loc.address.trim().isNotEmpty)
          .map((loc) => {
                'address': loc.address.trim(),
                'landmark': loc.landmark.trim(),
              })
          .toList();
    }
    if (payloadLocations.isEmpty) {
      final addr = branch?.address.trim().isNotEmpty == true
          ? branch!.address.trim()
          : details.address.trim();
      final land = branch?.landmark.trim().isNotEmpty == true
          ? branch!.landmark.trim()
          : details.landmark.trim();
      if (addr.isNotEmpty) {
        payloadLocations = [
          {
            'address': addr,
            'landmark': land,
          }
        ];
      }
    }

    return DoorstepBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : (branch?.name.trim().isNotEmpty == true ? branch!.name.trim() : ''),
      ownerName: details.ownerName.trim(),
      serviceRadius: effectiveRadius,
      vehiclesSupported: effectiveVehicles,
      brandsSupported: effectiveBrands,
      about: details.about.trim().isNotEmpty
          ? details.about.trim()
          : 'Reliable doorstep vehicle servicing and maintenance.',
      yearsOfExperience: details.yearsOfExperience ?? 5,
      workingDays: effectiveDays,
      workingHours: effectiveWorkingHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
      locations: payloadLocations,
      branch: branch,
    );
  }
}

/// Response model for POST `/api/doorstep-service/business-details`
class DoorstepDetailsResponse {
  final bool success;
  final String message;
  final DoorstepBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const DoorstepDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory DoorstepDetailsResponse.fromJson(Map<String, dynamic> json) {
    DoorstepBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = DoorstepBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? errors;
    if (json['errors'] is Map<String, dynamic>) {
      errors = json['errors'] as Map<String, dynamic>;
    }

    return DoorstepDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: details,
      errors: errors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
      if (errors != null) 'errors': errors,
    };
  }
}
