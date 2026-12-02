import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Single location item in the Ambulance business details request payload.
class AmbulanceLocationItem {
  final String address;
  final String landmark;

  const AmbulanceLocationItem({
    required this.address,
    required this.landmark,
  });

  factory AmbulanceLocationItem.fromJson(Map<String, dynamic> json) {
    return AmbulanceLocationItem(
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

/// Data model representing Ambulance business details as expected and returned by:
/// - POST `/api/ambulance/business-details`
/// - GET `/api/ambulance/business-details?branch_id={branch_id}`
class AmbulanceBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<AmbulanceLocationItem> locations;
  final String serviceRadius;
  final String? serviceArea;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final List<String> contactNumbers;
  final List<String> whatsappNumbers;
  final String email;
  final bool? is24x7Available;
  final List<String> ambulanceTypes;
  final List<String> servicesOffered;
  final String address;
  final String landmark;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const AmbulanceBusinessDetailsModel({
    this.id,
    this.providerId,
    this.branchId = '',
    this.isEnabled = true,
    this.isConfigured = true,
    this.businessName = '',
    this.ownerName = '',
    this.locations = const [],
    this.serviceRadius = '',
    this.serviceArea,
    this.workingDays = '',
    this.workingHours = '',
    this.contactNumber = '',
    this.whatsappNumber = '',
    this.contactNumbers = const [],
    this.whatsappNumbers = const [],
    this.email = '',
    this.is24x7Available,
    this.ambulanceTypes = const [],
    this.servicesOffered = const [],
    this.address = '',
    this.landmark = '',
    this.branch,
    this.branches,
    this.locationItems,
  });

  AmbulanceBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<AmbulanceLocationItem>? locations,
    String? serviceRadius,
    String? serviceArea,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    List<String>? contactNumbers,
    List<String>? whatsappNumbers,
    String? email,
    bool? is24x7Available,
    List<String>? ambulanceTypes,
    List<String>? servicesOffered,
    String? address,
    String? landmark,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locationItems,
  }) {
    return AmbulanceBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      serviceArea: serviceArea ?? this.serviceArea,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      contactNumbers: contactNumbers ?? this.contactNumbers,
      whatsappNumbers: whatsappNumbers ?? this.whatsappNumbers,
      email: email ?? this.email,
      is24x7Available: is24x7Available ?? this.is24x7Available,
      ambulanceTypes: ambulanceTypes ?? this.ambulanceTypes,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      branch: branch ?? this.branch,
      branches: branches ?? this.branches,
      locationItems: locationItems ?? this.locationItems,
    );
  }

  factory AmbulanceBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id (treat as String)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map && (json['branch'] as Map)['id'] != null) {
      parsedBranchId = (json['branch'] as Map)['id'].toString();
    }

    // 2. contact_numbers & whatsapp_numbers (defensive parsing and deduplication)
    final List<String> parsedContactNumbers = [];
    final rawContactNumbers = json['contact_numbers'];
    if (rawContactNumbers is List) {
      for (final c in rawContactNumbers) {
        if (c != null && c.toString().trim().isNotEmpty) {
          final s = c.toString().trim();
          if (!parsedContactNumbers.contains(s)) parsedContactNumbers.add(s);
        }
      }
    }
    final singleContact = json['contact_number']?.toString().trim() ?? '';
    if (singleContact.isNotEmpty && !parsedContactNumbers.contains(singleContact)) {
      parsedContactNumbers.insert(0, singleContact);
    }

    final List<String> parsedWhatsappNumbers = [];
    final rawWhatsappNumbers = json['whatsapp_numbers'];
    if (rawWhatsappNumbers is List) {
      for (final w in rawWhatsappNumbers) {
        if (w != null && w.toString().trim().isNotEmpty) {
          final s = w.toString().trim();
          if (!parsedWhatsappNumbers.contains(s)) parsedWhatsappNumbers.add(s);
        }
      }
    }
    final singleWhatsapp = json['whatsapp_number']?.toString().trim() ?? '';
    if (singleWhatsapp.isNotEmpty && !parsedWhatsappNumbers.contains(singleWhatsapp)) {
      parsedWhatsappNumbers.insert(0, singleWhatsapp);
    }

    // 3. Single branch object if available
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      try {
        parsedBranch =
            BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
      } catch (_) {}
    }

    // Include branch contact numbers if not already present, avoiding duplicates
    if (parsedBranch != null) {
      if (parsedBranch.contactNumber.trim().isNotEmpty &&
          !parsedContactNumbers.contains(parsedBranch.contactNumber.trim())) {
        parsedContactNumbers.add(parsedBranch.contactNumber.trim());
      }
      if (parsedBranch.whatsappNumber.trim().isNotEmpty &&
          !parsedWhatsappNumbers.contains(parsedBranch.whatsappNumber.trim())) {
        parsedWhatsappNumbers.add(parsedBranch.whatsappNumber.trim());
      }
    }

    final parsedContactNumber =
        parsedContactNumbers.isNotEmpty ? parsedContactNumbers.first : singleContact;
    final parsedWhatsappNumber =
        parsedWhatsappNumbers.isNotEmpty ? parsedWhatsappNumbers.first : singleWhatsapp;

    // 4. working_hours (defensive handling of String vs List vs Map)
    String parsedWorkingHours = '';
    if (json['working_hours'] is String) {
      parsedWorkingHours = (json['working_hours'] as String).trim();
    } else if (json['working_hours'] is List &&
        (json['working_hours'] as List).isNotEmpty) {
      parsedWorkingHours = (json['working_hours'] as List).first.toString().trim();
    } else if (json['working_hours'] is Map) {
      final m = json['working_hours'] as Map;
      final open = m['open']?.toString().trim() ?? '';
      final close = m['close']?.toString().trim() ?? '';
      parsedWorkingHours = open.isNotEmpty && close.isNotEmpty
          ? '$open - $close'
          : (open.isNotEmpty ? open : close);
    }
    if (parsedWorkingHours.isEmpty &&
        parsedBranch != null &&
        parsedBranch.workingHours.trim().isNotEmpty) {
      parsedWorkingHours = parsedBranch.workingHours.trim();
    }
    if (parsedWorkingHours.isEmpty) {
      parsedWorkingHours = '09:00 AM - 09:00 PM';
    }

    // 5. service_radius / service_area
    final rawRadius = json['service_radius']?.toString().trim();
    final rawArea = json['service_area']?.toString().trim();
    final parsedServiceRadius = (rawRadius?.isNotEmpty == true)
        ? rawRadius!
        : ((rawArea?.isNotEmpty == true) ? rawArea! : '10km');
    final parsedServiceArea = (rawArea?.isNotEmpty == true) ? rawArea : rawRadius;

    // 6. 24/7 availability (Preserve explicit false!)
    bool? parsed24x7;
    final raw24x7 = json['is_24x7_available'] ??
        json['is_24x7'] ??
        json['is_available_24x7'] ??
        json['live_support_24x7'];
    if (raw24x7 is bool) {
      parsed24x7 = raw24x7;
    } else if (raw24x7 != null) {
      final s = raw24x7.toString().trim().toLowerCase();
      parsed24x7 = s == '1' || s == 'true' || s == 'yes';
    }

    // 7. ambulance_types and services_offered arrays
    final List<String> parsedAmbulanceTypes = [];
    final rawAmbulanceTypes = json['ambulance_types'] ?? json['ambulance_type'];
    if (rawAmbulanceTypes is List) {
      for (final t in rawAmbulanceTypes) {
        if (t != null && t.toString().trim().isNotEmpty) {
          final s = t.toString().trim();
          if (!parsedAmbulanceTypes.contains(s)) parsedAmbulanceTypes.add(s);
        }
      }
    } else if (rawAmbulanceTypes is String && rawAmbulanceTypes.trim().isNotEmpty) {
      parsedAmbulanceTypes.add(rawAmbulanceTypes.trim());
    }

    final List<String> parsedServicesOffered = [];
    final rawServicesOffered = json['services_offered'] ?? json['offered_services'];
    if (rawServicesOffered is List) {
      for (final s in rawServicesOffered) {
        if (s != null && s.toString().trim().isNotEmpty) {
          final str = s.toString().trim();
          if (!parsedServicesOffered.contains(str)) parsedServicesOffered.add(str);
        }
      }
    } else if (rawServicesOffered is String && rawServicesOffered.trim().isNotEmpty) {
      parsedServicesOffered.add(rawServicesOffered.trim());
    }

    // 8. address & landmark
    final String parsedAddress = json['address']?.toString().trim().isNotEmpty == true
        ? json['address'].toString().trim()
        : (parsedBranch?.address.trim().isNotEmpty == true
            ? parsedBranch!.address.trim()
            : '');
    final String parsedLandmark = json['landmark']?.toString().trim().isNotEmpty == true
        ? json['landmark'].toString().trim()
        : (parsedBranch?.landmark.trim().isNotEmpty == true
            ? parsedBranch!.landmark.trim()
            : '');

    // 9. locations (defensive parsing: handles either simple location items or full branch models)
    final List<AmbulanceLocationItem> parsedLocations = [];
    final List<LocationItemModel> parsedLocationItemModels = [];
    final List<BranchModel> parsedBranches = [];

    final rawLocations = json['locations'];
    if (rawLocations is List) {
      for (final loc in rawLocations) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(AmbulanceLocationItem.fromJson(loc));
          if (loc['id'] != null || loc['name'] != null) {
            try {
              parsedLocationItemModels.add(LocationItemModel.fromJson(loc));
              parsedBranches.add(BranchModel.fromJson(loc));
            } catch (_) {}
          }
        }
      }
    }

    // 10. branches list from response if available
    final rawBranches = json['branches'];
    if (rawBranches is List) {
      for (final b in rawBranches) {
        if (b is Map<String, dynamic>) {
          try {
            final branchModel = BranchModel.fromJson(b);
            if (!parsedBranches
                .any((element) => element.id == branchModel.id)) {
              parsedBranches.add(branchModel);
            }
          } catch (_) {}
        }
      }
    }

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    final parsedWorkingDays = json['working_days']?.toString().trim().isNotEmpty == true
        ? json['working_days'].toString().trim()
        : (parsedBranch?.workingDays.trim().isNotEmpty == true
            ? parsedBranch!.workingDays.trim()
            : 'Mon-Sun');

    final parsedBusinessName = json['business_name']?.toString().trim().isNotEmpty == true
        ? json['business_name'].toString().trim()
        : (parsedBranch?.name.trim().isNotEmpty == true
            ? parsedBranch!.name.trim()
            : '');

    return AmbulanceBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: parsedBusinessName,
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      serviceRadius: parsedServiceRadius,
      serviceArea: parsedServiceArea,
      workingDays: parsedWorkingDays,
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      contactNumbers: parsedContactNumbers,
      whatsappNumbers: parsedWhatsappNumbers,
      email: json['email']?.toString() ?? '',
      is24x7Available: parsed24x7,
      ambulanceTypes: parsedAmbulanceTypes,
      servicesOffered: parsedServicesOffered,
      address: parsedAddress,
      landmark: parsedLandmark,
      branch: parsedBranch,
      branches: parsedBranches.isNotEmpty ? parsedBranches : null,
      locationItems:
          parsedLocationItemModels.isNotEmpty ? parsedLocationItemModels : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (branchId.isNotEmpty) 'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      if (serviceArea != null) 'service_area': serviceArea,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      if (contactNumbers.isNotEmpty) 'contact_numbers': contactNumbers,
      if (whatsappNumbers.isNotEmpty) 'whatsapp_numbers': whatsappNumbers,
      'email': email,
      'is_24x7_available': is24x7Available,
      if (ambulanceTypes.isNotEmpty) 'ambulance_types': ambulanceTypes,
      if (servicesOffered.isNotEmpty) 'services_offered': servicesOffered,
      if (address.isNotEmpty) 'address': address,
      if (landmark.isNotEmpty) 'landmark': landmark,
    };
  }

  /// Converts this backend model into [ServiceBusinessDetailsModel] for the presentation layer.
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    String categoryId = 'ambulance',
    String categoryTitle = 'Ambulance',
    ServiceBusinessDetailsModel? fallback,
  }) {
    final effectiveHours = workingHours.isNotEmpty
        ? workingHours
        : (fallback?.workingHours ?? '');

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

    final effectiveAddress = address.isNotEmpty
        ? address
        : (matchedBranch?.address.isNotEmpty == true
            ? matchedBranch!.address
            : (branch?.id == branchId && branch?.address.isNotEmpty == true
                ? branch!.address
                : (fallback?.address ?? '')));

    final effectiveLandmark = landmark.isNotEmpty
        ? landmark
        : (matchedBranch?.landmark.isNotEmpty == true
            ? matchedBranch!.landmark
            : (branch?.id == branchId && branch?.landmark.isNotEmpty == true
                ? branch!.landmark
                : (fallback?.landmark ?? '')));

    final effectiveRadius = serviceRadius.isNotEmpty
        ? serviceRadius
        : (serviceArea != null && serviceArea!.isNotEmpty
            ? serviceArea!
            : (fallback?.serviceArea ?? '10km'));

    final effectiveServiceArea = (serviceArea != null && serviceArea!.isNotEmpty)
        ? serviceArea!
        : (serviceRadius.isNotEmpty
            ? serviceRadius
            : (fallback?.serviceArea ?? ''));

    final effectiveContacts = contactNumbers.isNotEmpty
        ? contactNumbers
        : (contactNumber.isNotEmpty
            ? [contactNumber]
            : (fallback?.contactNumbers ?? const []));

    final effectiveWhatsapps = whatsappNumbers.isNotEmpty
        ? whatsappNumbers
        : (whatsappNumber.isNotEmpty
            ? [whatsappNumber]
            : (fallback?.whatsappNumbers ?? const []));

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
      serviceArea: effectiveServiceArea,
      serviceRadius: serviceRadius,
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: effectiveHours,
      contactNumbers: effectiveContacts,
      whatsappNumbers: effectiveWhatsapps,
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      paymentMethods: fallback?.paymentMethods ?? const [],
      isRegistered: fallback?.isRegistered ?? false,
      isLicensed: fallback?.isLicensed ?? false,
      hasExpertStaff: fallback?.hasExpertStaff ?? false,
      has24x7LiveSupport: (is24x7Available ?? false) || (fallback?.has24x7LiveSupport ?? false),
      is24x7Available: is24x7Available ?? false,
      ambulanceTypes: ambulanceTypes,
      servicesOffered: servicesOffered,
      noHiddenCharges: fallback?.noHiddenCharges ?? false,
      about: fallback?.about ?? '',
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
      rawServiceData: {
        if (id != null) 'id': id,
        if (providerId != null) 'provider_id': providerId,
        'branch_id': branchId,
        'business_name': businessName,
        'owner_name': ownerName,
        'email': email,
        'contact_number': contactNumber,
        'whatsapp_number': whatsappNumber,
        'contact_numbers': effectiveContacts,
        'whatsapp_numbers': effectiveWhatsapps,
        'working_days': workingDays,
        'working_hours': effectiveHours,
        'is_24x7_available': is24x7Available,
        'service_area': serviceArea ?? effectiveRadius,
        'service_radius': serviceRadius,
        'ambulance_types': ambulanceTypes,
        'services_offered': servicesOffered,
        'address': effectiveAddress,
        'landmark': effectiveLandmark,
      },
    );
  }

  /// Builds an [AmbulanceBusinessDetailsModel] ready to be sent in POST from the current UI state.
  factory AmbulanceBusinessDetailsModel.fromServiceBusinessDetails({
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

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : branch.contactNumber.trim();

    final effectiveWhatsapp = details.whatsappNumber.trim().isNotEmpty
        ? details.whatsappNumber.trim()
        : branch.whatsappNumber.trim();

    final effectiveDays = details.workingDays.trim().isNotEmpty
        ? details.workingDays.trim()
        : (branch.workingDays.trim().isNotEmpty
            ? branch.workingDays.trim()
            : 'Mon-Sun');

    final effectiveHours = details.workingHours.trim().isNotEmpty
        ? details.workingHours.trim()
        : (branch.workingHours.trim().isNotEmpty
            ? branch.workingHours.trim()
            : '09:00 AM-09:00 PM');

    final effectiveRadius = details.serviceArea.trim().isNotEmpty
        ? details.serviceArea.trim()
        : '10km';

    final locationPayload = [
      AmbulanceLocationItem(
        address: effectiveAddr,
        landmark: effectiveLandmark,
      ),
    ];

    return AmbulanceBusinessDetailsModel(
      id: details.id,
      providerId: details.providerId,
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : branch.name.trim(),
      ownerName: details.ownerName.trim(),
      locations: locationPayload,
      serviceRadius: effectiveRadius,
      serviceArea: effectiveRadius,
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      contactNumbers: details.contactNumbers.isNotEmpty
          ? details.contactNumbers
          : (effectiveContact.isNotEmpty ? [effectiveContact] : const []),
      whatsappNumbers: details.whatsappNumbers.isNotEmpty
          ? details.whatsappNumbers
          : (effectiveWhatsapp.isNotEmpty ? [effectiveWhatsapp] : const []),
      email: details.email.trim(),
      is24x7Available: details.is24x7Available,
      ambulanceTypes: details.ambulanceTypes,
      servicesOffered: details.servicesOffered,
      address: effectiveAddr,
      landmark: effectiveLandmark,
      branch: branch,
    );
  }
}

/// Generic response wrapper for Ambulance business details API.
class AmbulanceDetailsResponse {
  final bool success;
  final String message;
  final AmbulanceBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const AmbulanceDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory AmbulanceDetailsResponse.fromJson(Map<String, dynamic> json) {
    AmbulanceBusinessDetailsModel? parsedData;
    if (json['data'] is Map<String, dynamic>) {
      parsedData = AmbulanceBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    } else if (json.containsKey('business_name') ||
        json.containsKey('ambulance_types') ||
        json.containsKey('ambulance_type')) {
      parsedData = AmbulanceBusinessDetailsModel.fromJson(json);
    }

    return AmbulanceDetailsResponse(
      success: json['success'] == true || (json['success'] == null && parsedData != null),
      message: json['message']?.toString() ?? '',
      data: parsedData,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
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
