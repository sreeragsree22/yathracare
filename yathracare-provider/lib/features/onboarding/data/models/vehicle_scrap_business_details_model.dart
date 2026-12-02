import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Single location item in the Vehicle Scrap business details request payload.
class VehicleScrapLocationItem {
  final String address;
  final String landmark;

  const VehicleScrapLocationItem({
    required this.address,
    required this.landmark,
  });

  factory VehicleScrapLocationItem.fromJson(Map<String, dynamic> json) {
    return VehicleScrapLocationItem(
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

/// Data model representing Vehicle Scrap business details as expected and returned by:
/// - POST `/api/vehicle-scrap/business-details`
/// - GET `/api/vehicle-scrap/business-details?branch_id={branch_id}`
class VehicleScrapBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<VehicleScrapLocationItem> locations;
  final String serviceRadius;
  final bool governmentRegisteredFacility;
  final bool licenseVerified;
  final bool expertStaffTechnicians;
  final bool liveSupport24x7;
  final bool noHiddenChargesGuarantee;
  final List<String> paymentMethods;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locationItems;

  const VehicleScrapBusinessDetailsModel({
    this.id,
    this.providerId,
    this.branchId = '',
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    this.locations = const [],
    this.serviceRadius = '10km',
    this.governmentRegisteredFacility = true,
    this.licenseVerified = true,
    this.expertStaffTechnicians = true,
    this.liveSupport24x7 = true,
    this.noHiddenChargesGuarantee = true,
    this.paymentMethods = const ['Cash', 'UPI'],
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.branch,
    this.branches,
    this.locationItems,
  });

  VehicleScrapBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<VehicleScrapLocationItem>? locations,
    String? serviceRadius,
    bool? governmentRegisteredFacility,
    bool? licenseVerified,
    bool? expertStaffTechnicians,
    bool? liveSupport24x7,
    bool? noHiddenChargesGuarantee,
    List<String>? paymentMethods,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locationItems,
  }) {
    return VehicleScrapBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      locations: locations ?? this.locations,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      governmentRegisteredFacility:
          governmentRegisteredFacility ?? this.governmentRegisteredFacility,
      licenseVerified: licenseVerified ?? this.licenseVerified,
      expertStaffTechnicians:
          expertStaffTechnicians ?? this.expertStaffTechnicians,
      liveSupport24x7: liveSupport24x7 ?? this.liveSupport24x7,
      noHiddenChargesGuarantee:
          noHiddenChargesGuarantee ?? this.noHiddenChargesGuarantee,
      paymentMethods: paymentMethods ?? this.paymentMethods,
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

  factory VehicleScrapBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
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
      parsedWorkingHours = '09:00 AM-09:00 PM';
    }

    // 4. service_radius / service_area
    final parsedServiceRadius =
        (json['service_radius'] ?? json['service_area'] ?? '10km').toString();

    // 5. Payment Methods
    final List<String> parsedPaymentMethods = [];
    final rawPayments = json['payment_methods'];
    if (rawPayments is List) {
      final seen = <String>{};
      for (final item in rawPayments) {
        final str = item.toString().trim();
        if (str.isNotEmpty && seen.add(str)) {
          parsedPaymentMethods.add(str);
        }
      }
    }
    if (parsedPaymentMethods.isEmpty) {
      parsedPaymentMethods.addAll(const ['Cash', 'UPI']);
    }

    // 6. 5 Trust & Verification Booleans
    bool parseBool(dynamic value, bool defaultValue) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      if (value is num) return value != 0;
      final str = value.toString().trim().toLowerCase();
      if (str == 'true' || str == '1' || str == 'yes') return true;
      if (str == 'false' || str == '0' || str == 'no') return false;
      return defaultValue;
    }

    final parsedGovRegistered = parseBool(
        json['govt_registered_facility'] ??
            json['government_registered_facility'],
        true);
    final parsedLicenseVerified = parseBool(
        json['licence_verified'] ?? json['license_verified'], true);
    final parsedExpertStaff = parseBool(json['expert_staff_technicians'], true);
    final parsedLiveSupport = parseBool(json['live_support_24x7'], true);
    final parsedNoHiddenCharges = parseBool(
        json['no_hidden_charges'] ?? json['no_hidden_charges_guarantee'],
        true);

    // 7. locations (defensive parsing: handles either simple location items or full branch models)
    final List<VehicleScrapLocationItem> parsedLocations = [];
    final List<LocationItemModel> parsedLocationItemModels = [];
    final List<BranchModel> parsedBranches = [];

    final rawLocations = json['locations'];
    if (rawLocations is List) {
      for (final loc in rawLocations) {
        if (loc is Map<String, dynamic>) {
          parsedLocations.add(VehicleScrapLocationItem.fromJson(loc));
          // If it looks like a rich branch object
          if (loc['id'] != null || loc['name'] != null) {
            try {
              parsedLocationItemModels.add(LocationItemModel.fromJson(loc));
              parsedBranches.add(BranchModel.fromJson(loc));
            } catch (_) {}
          }
        }
      }
    }

    // 8. branches list from response if available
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

    // 9. Single branch object if available
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      try {
        parsedBranch =
            BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
      } catch (_) {}
    }

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return VehicleScrapBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      locations: parsedLocations,
      serviceRadius: parsedServiceRadius,
      governmentRegisteredFacility: parsedGovRegistered,
      licenseVerified: parsedLicenseVerified,
      expertStaffTechnicians: parsedExpertStaff,
      liveSupport24x7: parsedLiveSupport,
      noHiddenChargesGuarantee: parsedNoHiddenCharges,
      paymentMethods: parsedPaymentMethods,
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      branch: parsedBranch,
      branches: parsedBranches.isNotEmpty ? parsedBranches : null,
      locationItems:
          parsedLocationItemModels.isNotEmpty ? parsedLocationItemModels : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (branchId.isNotEmpty) 'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'service_radius': serviceRadius,
      'government_registered_facility': governmentRegisteredFacility,
      'license_verified': licenseVerified,
      'expert_staff_technicians': expertStaffTechnicians,
      'live_support_24x7': liveSupport24x7,
      'no_hidden_charges_guarantee': noHiddenChargesGuarantee,
      'payment_methods': paymentMethods,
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
        : (fallback?.workingHours ?? '09:00 AM-09:00 PM');

    // Requirement 6: Do not assume that locations or branches contains the selected branch at index zero.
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

    final effectivePaymentMethods = paymentMethods.isNotEmpty
        ? paymentMethods
        : (fallback?.paymentMethods ?? const ['Cash', 'UPI']);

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
      paymentMethods: effectivePaymentMethods,
      isRegistered: governmentRegisteredFacility,
      isLicensed: licenseVerified,
      hasExpertStaff: expertStaffTechnicians,
      has24x7LiveSupport: liveSupport24x7,
      noHiddenCharges: noHiddenChargesGuarantee,
      isPickupAvailable: fallback?.isPickupAvailable ?? true,
      supportedVehicleTypes: fallback?.supportedVehicleTypes ?? const [],
      about: fallback?.about ?? '',
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [VehicleScrapBusinessDetailsModel] ready to be sent in POST from the current UI state.
  factory VehicleScrapBusinessDetailsModel.fromServiceBusinessDetails({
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

    final effectivePaymentMethods = details.paymentMethods.isNotEmpty
        ? details.paymentMethods
        : const ['Cash', 'UPI'];

    final locationPayload = [
      VehicleScrapLocationItem(
        address: effectiveAddr,
        landmark: effectiveLandmark,
      ),
    ];

    return VehicleScrapBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim(),
      ownerName: details.ownerName.trim(),
      locations: locationPayload,
      serviceRadius: effectiveRadius,
      governmentRegisteredFacility: details.isRegistered,
      licenseVerified: details.isLicensed,
      expertStaffTechnicians: details.hasExpertStaff,
      liveSupport24x7: details.has24x7LiveSupport,
      noHiddenChargesGuarantee: details.noHiddenCharges,
      paymentMethods: effectivePaymentMethods,
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
    );
  }
}

/// Standardized API Response wrapper for Vehicle Scrap details endpoints.
class VehicleScrapDetailsResponse {
  final bool success;
  final String message;
  final VehicleScrapBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const VehicleScrapDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory VehicleScrapDetailsResponse.fromJson(Map<String, dynamic> json) {
    return VehicleScrapDetailsResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? VehicleScrapBusinessDetailsModel.fromJson(
              json['data'] as Map<String, dynamic>)
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
