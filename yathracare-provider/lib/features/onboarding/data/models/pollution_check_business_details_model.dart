import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Single location item in the Pollution Check request payload
class PollutionCheckLocationItem {
  final String address;
  final String landmark;

  const PollutionCheckLocationItem({
    required this.address,
    this.landmark = '',
  });

  factory PollutionCheckLocationItem.fromJson(Map<String, dynamic> json) {
    return PollutionCheckLocationItem(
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

/// Data model representing Pollution Check business details as expected and returned by:
/// - POST `/api/pollution-check/business-details`
/// - GET `/api/pollution-check/business-details?branch_id={branch_id}`
class PollutionCheckBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<PollutionCheckLocationItem> locations;
  final String serviceRadius;
  final String about;
  final int yearsOfExperience;
  final List<String> languagesKnown;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const PollutionCheckBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    this.locations = const [],
    this.serviceRadius = '10km',
    this.about = '',
    this.yearsOfExperience = 1,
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

  PollutionCheckBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<PollutionCheckLocationItem>? locations,
    String? serviceRadius,
    String? about,
    int? yearsOfExperience,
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
    return PollutionCheckBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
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

  factory PollutionCheckBusinessDetailsModel.fromJson(
      Map<String, dynamic> json) {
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
      parsedWorkingHours = '09:00 AM-08:00 PM';
    }

    // 4. languages_known & languages (without duplicate values)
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

    // 5. years_of_experience (int)
    int parsedYears = 1;
    final rawYears = json['years_of_experience'];
    if (rawYears is int) {
      parsedYears = rawYears;
    } else if (rawYears != null) {
      parsedYears = int.tryParse(rawYears.toString()) ?? 1;
    }

    // 6. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 7. locations & locationItems
    final List<PollutionCheckLocationItem> parsedLocations = [];
    final List<LocationItemModel> parsedLocationItems = [];
    if (json['locations'] is List) {
      for (final loc in json['locations'] as List) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(PollutionCheckLocationItem.fromJson(loc));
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
        '10km';

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return PollutionCheckBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      serviceRadius: parsedServiceRadius,
      about: json['about']?.toString() ?? '',
      yearsOfExperience: parsedYears,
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

  /// Serializes into the exact JSON payload expected by POST `/api/pollution-check/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'about': about,
      'years_of_experience': yearsOfExperience,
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
        : (fallback?.workingHours ?? '09:00 AM-08:00 PM');

    // Requirement 5: data.locations and data.branches in test responses are included for testing.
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

    final effectiveLanguages = languagesKnown.isNotEmpty
        ? languagesKnown
        : (fallback?.languages ?? const []);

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
      yearsOfExperience: yearsOfExperience,
      languages: effectiveLanguages,
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [PollutionCheckBusinessDetailsModel] from UI [ServiceBusinessDetailsModel]
  /// and the active branch container.
  factory PollutionCheckBusinessDetailsModel.fromServiceBusinessDetails({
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
            : '09:00 AM-08:00 PM');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    // Construct locations array
    List<PollutionCheckLocationItem> locations = [];
    if (effectiveAddress.isNotEmpty) {
      locations.add(
        PollutionCheckLocationItem(
          address: effectiveAddress,
          landmark: effectiveLandmark,
        ),
      );
    } else if (details.locations.isNotEmpty) {
      locations = details.locations
          .map((loc) => PollutionCheckLocationItem(
                address: loc.address,
                landmark: loc.landmark,
              ))
          .toList();
    }

    final effectiveLanguages = details.languages.isNotEmpty
        ? List<String>.from(details.languages)
        : <String>[];

    final effectiveYears =
        details.yearsOfExperience != null && details.yearsOfExperience! > 0
            ? details.yearsOfExperience!
            : 1;

    return PollutionCheckBusinessDetailsModel(
      branchId: branchId,
      businessName: effectiveBusinessName,
      ownerName: effectiveOwnerName,
      locations: locations,
      serviceRadius: effectiveRadius,
      about: details.about.trim(),
      yearsOfExperience: effectiveYears,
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

/// Response model for POST/GET `/api/pollution-check/business-details`
class PollutionCheckDetailsResponse {
  final bool success;
  final String message;
  final PollutionCheckBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const PollutionCheckDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory PollutionCheckDetailsResponse.fromJson(Map<String, dynamic> json) {
    PollutionCheckBusinessDetailsModel? parsedData;
    if (json['data'] is Map<String, dynamic>) {
      parsedData = PollutionCheckBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return PollutionCheckDetailsResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: parsedData,
      errors: parsedErrors,
    );
  }
}
