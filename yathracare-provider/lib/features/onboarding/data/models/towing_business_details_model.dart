import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Data model representing Towing Service Business Details as expected and returned by:
/// - POST `/api/towing/business-details`
class TowingBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final String name;
  final String address;
  final String landmark;
  final double? latitude;
  final double? longitude;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final String workingDays;
  final Map<String, String> workingHours;
  final bool isPrimary;
  final List<String> enabledServiceCategoryIds;
  final String about;
  final int? yearsOfExperience;
  final bool validCommercialTowingLicense;
  final bool fullyInsuredTransitService;
  final bool liveSupport24x7;
  final bool noHiddenChargesGuarantee;
  final List<String> paymentMethods;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locations;

  const TowingBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    required this.name,
    required this.address,
    required this.landmark,
    this.latitude,
    this.longitude,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    required this.workingDays,
    required this.workingHours,
    this.isPrimary = false,
    this.enabledServiceCategoryIds = const ['towing'],
    this.about = '',
    this.yearsOfExperience,
    this.validCommercialTowingLicense = true,
    this.fullyInsuredTransitService = true,
    this.liveSupport24x7 = true,
    this.noHiddenChargesGuarantee = true,
    this.paymentMethods = const [],
    this.branch,
    this.branches,
    this.locations,
  });

  TowingBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    String? name,
    String? address,
    String? landmark,
    double? latitude,
    double? longitude,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    String? workingDays,
    Map<String, String>? workingHours,
    bool? isPrimary,
    List<String>? enabledServiceCategoryIds,
    String? about,
    int? yearsOfExperience,
    bool? validCommercialTowingLicense,
    bool? fullyInsuredTransitService,
    bool? liveSupport24x7,
    bool? noHiddenChargesGuarantee,
    List<String>? paymentMethods,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locations,
  }) {
    return TowingBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      name: name ?? this.name,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      isPrimary: isPrimary ?? this.isPrimary,
      enabledServiceCategoryIds:
          enabledServiceCategoryIds ?? this.enabledServiceCategoryIds,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      validCommercialTowingLicense:
          validCommercialTowingLicense ?? this.validCommercialTowingLicense,
      fullyInsuredTransitService:
          fullyInsuredTransitService ?? this.fullyInsuredTransitService,
      liveSupport24x7: liveSupport24x7 ?? this.liveSupport24x7,
      noHiddenChargesGuarantee:
          noHiddenChargesGuarantee ?? this.noHiddenChargesGuarantee,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      branch: branch ?? this.branch,
      branches: branches ?? this.branches,
      locations: locations ?? this.locations,
    );
  }

  /// Parses working hours from a string (e.g. "06:00 AM - 10:00 PM") into a Map {"open": "...", "close": "..."}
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
    return {'open': '06:00 AM', 'close': '10:00 PM'};
  }

  factory TowingBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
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
      parsedWhatsappNumber =
          (json['whatsapp_numbers'] as List).first.toString();
    }

    // 4. working_hours
    Map<String, String> parsedWorkingHours = {
      'open': '06:00 AM',
      'close': '10:00 PM'
    };
    if (json['working_hours'] is Map) {
      final m = json['working_hours'] as Map;
      parsedWorkingHours = {
        'open': m['open']?.toString() ?? '06:00 AM',
        'close': m['close']?.toString() ?? '10:00 PM',
      };
    } else if (json['working_hours'] is String) {
      parsedWorkingHours = parseWorkingHours(json['working_hours'] as String);
    } else if (json['working_hours'] is List &&
        (json['working_hours'] as List).isNotEmpty) {
      parsedWorkingHours =
          parseWorkingHours((json['working_hours'] as List).first.toString());
    }

    // 5. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 6. branches
    List<BranchModel>? parsedBranches;
    if (json['branches'] is List) {
      parsedBranches = (json['branches'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => BranchModel.fromJson(e))
          .toList();
    }

    // 7. locations
    List<LocationItemModel>? parsedLocations;
    if (json['locations'] is List) {
      parsedLocations = (json['locations'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => LocationItemModel.fromJson(e))
          .toList();
    }

    // 8. payment_methods
    List<String> parsedPaymentMethods = const [];
    if (json['payment_methods'] is List) {
      parsedPaymentMethods = (json['payment_methods'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 9. enabled_service_category_ids
    List<String> parsedCategoryIds = const ['towing'];
    if (json['enabled_service_category_ids'] is List) {
      parsedCategoryIds = (json['enabled_service_category_ids'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 10. Coordinates
    final parsedLat = (json['latitude'] ?? parsedBranch?.latitude as num?)?.toDouble() ?? 9.9312;
    final parsedLng = (json['longitude'] ?? parsedBranch?.longitude as num?)?.toDouble() ?? 76.2673;

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return TowingBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      name: json['name']?.toString() ?? parsedBranch?.name ?? '',
      address: json['address']?.toString() ?? parsedBranch?.address ?? '',
      landmark: json['landmark']?.toString() ?? parsedBranch?.landmark ?? '',
      latitude: parsedLat,
      longitude: parsedLng,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      isPrimary: json['is_primary'] as bool? ?? parsedBranch?.isPrimary ?? false,
      enabledServiceCategoryIds: parsedCategoryIds,
      about: json['about']?.toString() ?? '',
      yearsOfExperience:
          int.tryParse(json['years_of_experience']?.toString() ?? ''),
      validCommercialTowingLicense:
          (json['commercial_towing_licence'] ??
                  json['valid_commercial_towing_license']) as bool? ??
              true,
      fullyInsuredTransitService: (json['fully_insured_transit'] ??
              json['fully_insured_transit_service']) as bool? ??
          true,
      liveSupport24x7: json['live_support_24x7'] as bool? ?? true,
      noHiddenChargesGuarantee: (json['no_hidden_charges'] ??
              json['no_hidden_charges_guarantee']) as bool? ??
          true,
      paymentMethods: parsedPaymentMethods,
      branch: parsedBranch,
      branches: parsedBranches,
      locations: parsedLocations,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/towing/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'name': name,
      'address': address,
      'landmark': landmark,
      'latitude': latitude ?? 9.9312,
      'longitude': longitude ?? 76.2673,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'email': email,
      'working_days': workingDays,
      'working_hours': workingHours,
      'is_primary': isPrimary,
      'enabled_service_category_ids': enabledServiceCategoryIds,
      'about': about.isNotEmpty
          ? about
          : 'Reliable towing and roadside assistance services.',
      if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
      'valid_commercial_towing_license': validCommercialTowingLicense,
      'fully_insured_transit_service': fullyInsuredTransitService,
      'live_support_24x7': liveSupport24x7,
      'no_hidden_charges_guarantee': noHiddenChargesGuarantee,
      'payment_methods': paymentMethods.isNotEmpty
          ? paymentMethods
          : const ['Cash', 'UPI', 'Cards'],
    };
  }

  /// Converts this backend model into [ServiceBusinessDetailsModel] for the presentation layer.
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    required String categoryId,
    required String categoryTitle,
    ServiceBusinessDetailsModel? fallback,
  }) {
    final effectiveHoursStr =
        '${workingHours['open'] ?? '06:00 AM'} - ${workingHours['close'] ?? '10:00 PM'}';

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
      address: address.isNotEmpty
          ? address
          : (branch?.address ?? fallback?.address ?? ''),
      landmark: landmark.isNotEmpty
          ? landmark
          : (branch?.landmark ?? fallback?.landmark ?? ''),
      locations: locations ?? fallback?.locations ?? const [],
      serviceArea: fallback?.serviceArea ?? '10km',
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: effectiveHoursStr.isNotEmpty
          ? effectiveHoursStr
          : (fallback?.workingHours ?? '06:00 AM - 10:00 PM'),
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      about: about.isNotEmpty
          ? about
          : (fallback?.about ??
              'Reliable towing and roadside assistance services.'),
      yearsOfExperience:
          yearsOfExperience ?? fallback?.yearsOfExperience ?? 5,
      paymentMethods: paymentMethods.isNotEmpty
          ? paymentMethods
          : (fallback?.paymentMethods ?? const ['Cash', 'UPI', 'Cards']),
      isLicensed: validCommercialTowingLicense,
      isInsured: fullyInsuredTransitService,
      has24x7LiveSupport: liveSupport24x7,
      noHiddenCharges: noHiddenChargesGuarantee,
      supportedVehicleTypes: fallback?.supportedVehicleTypes ?? const [],
      latitude: latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude: longitude ?? branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [TowingBusinessDetailsModel] from form state [ServiceBusinessDetailsModel].
  factory TowingBusinessDetailsModel.fromServiceBusinessDetails({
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
      rawHours = '06:00 AM - 10:00 PM';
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

    final effectiveBranchName = branch?.name.trim().isNotEmpty == true
        ? branch!.name.trim()
        : (details.businessName.trim().isNotEmpty
            ? details.businessName.trim()
            : 'Kochi Towing Branch');

    final effectiveAddress = branch?.address.trim().isNotEmpty == true
        ? branch!.address.trim()
        : details.address.trim();

    final effectiveLandmark = branch?.landmark.trim().isNotEmpty == true
        ? branch!.landmark.trim()
        : details.landmark.trim();

    final effectiveLatitude =
        branch?.latitude ?? details.latitude ?? 9.9312;
    final effectiveLongitude =
        branch?.longitude ?? details.longitude ?? 76.2673;

    final effectivePaymentMethods = details.paymentMethods.isNotEmpty
        ? details.paymentMethods
        : const ['Cash', 'UPI', 'Cards'];

    return TowingBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : (branch?.name.trim().isNotEmpty == true
              ? branch!.name.trim()
              : 'Kerala Towing Services'),
      ownerName: details.ownerName.trim().isNotEmpty
          ? details.ownerName.trim()
          : 'John Davis',
      name: effectiveBranchName,
      address: effectiveAddress,
      landmark: effectiveLandmark,
      latitude: effectiveLatitude,
      longitude: effectiveLongitude,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim().isNotEmpty
          ? details.email.trim()
          : 'example123@gmail.com',
      workingDays: effectiveDays,
      workingHours: effectiveWorkingHours,
      isPrimary: branch?.isPrimary ?? false,
      enabledServiceCategoryIds: const ['towing'],
      about: details.about.trim().isNotEmpty
          ? details.about.trim()
          : 'Reliable towing and roadside assistance services.',
      yearsOfExperience: details.yearsOfExperience ?? 5,
      validCommercialTowingLicense: details.isLicensed,
      fullyInsuredTransitService: details.isInsured,
      liveSupport24x7: details.has24x7LiveSupport,
      noHiddenChargesGuarantee: details.noHiddenCharges,
      paymentMethods: effectivePaymentMethods,
      branch: branch,
    );
  }
}

/// Response model for POST `/api/towing/business-details`
class TowingDetailsResponse {
  final bool success;
  final String message;
  final TowingBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const TowingDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory TowingDetailsResponse.fromJson(Map<String, dynamic> json) {
    TowingBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = TowingBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? errors;
    if (json['errors'] is Map<String, dynamic>) {
      errors = json['errors'] as Map<String, dynamic>;
    }

    return TowingDetailsResponse(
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
