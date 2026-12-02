import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Data model representing Fuel Business Details as returned and expected by:
/// - POST `/api/fuel/business-details`
/// - GET `/api/fuel/business-details?branch_id={branch_id}`
class FuelBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final String serviceRadius;
  final List<String> fuelTypes;
  final List<String> stationAmenities;
  final List<String> stationHighlights;
  final bool preOrderFuelAvailable;
  final String about;
  final int? yearsOfExperience;
  final int? customersServed;
  final List<String> paymentMethods;
  final String workingDays;
  final List<String> workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locations;

  const FuelBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    required this.serviceRadius,
    this.fuelTypes = const [],
    this.stationAmenities = const [],
    this.stationHighlights = const [],
    this.preOrderFuelAvailable = false,
    this.about = '',
    this.yearsOfExperience,
    this.customersServed,
    this.paymentMethods = const [],
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.branch,
    this.branches,
    this.locations,
  });

  FuelBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    String? serviceRadius,
    List<String>? fuelTypes,
    List<String>? stationAmenities,
    List<String>? stationHighlights,
    bool? preOrderFuelAvailable,
    String? about,
    int? yearsOfExperience,
    int? customersServed,
    List<String>? paymentMethods,
    String? workingDays,
    List<String>? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locations,
  }) {
    return FuelBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      fuelTypes: fuelTypes ?? this.fuelTypes,
      stationAmenities: stationAmenities ?? this.stationAmenities,
      stationHighlights: stationHighlights ?? this.stationHighlights,
      preOrderFuelAvailable:
          preOrderFuelAvailable ?? this.preOrderFuelAvailable,
      about: about ?? this.about,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      customersServed: customersServed ?? this.customersServed,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      branch: branch ?? this.branch,
      branches: branches ?? this.branches,
      locations: locations ?? this.locations,
    );
  }

  factory FuelBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id (defensively parse string from branch_id or branch.id)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map && (json['branch'] as Map)['id'] != null) {
      parsedBranchId = (json['branch'] as Map)['id'].toString();
    }

    // 2. contact_number & whatsapp_number (defensively parse without stringifying null)
    String parsedContactNumber = '';
    if (json['contact_number'] != null &&
        json['contact_number'].toString().isNotEmpty &&
        json['contact_number'].toString() != 'null') {
      parsedContactNumber = json['contact_number'].toString();
    } else if (json['contact_numbers'] != null) {
      if (json['contact_numbers'] is List &&
          (json['contact_numbers'] as List).isNotEmpty) {
        parsedContactNumber =
            (json['contact_numbers'] as List).first?.toString() ?? '';
      } else if (json['contact_numbers'].toString() != 'null') {
        parsedContactNumber = json['contact_numbers'].toString();
      }
    }

    String parsedWhatsappNumber = '';
    if (json['whatsapp_number'] != null &&
        json['whatsapp_number'].toString().isNotEmpty &&
        json['whatsapp_number'].toString() != 'null') {
      parsedWhatsappNumber = json['whatsapp_number'].toString();
    } else if (json['whatsapp_numbers'] != null) {
      if (json['whatsapp_numbers'] is List &&
          (json['whatsapp_numbers'] as List).isNotEmpty) {
        parsedWhatsappNumber =
            (json['whatsapp_numbers'] as List).first?.toString() ?? '';
      } else if (json['whatsapp_numbers'].toString() != 'null') {
        parsedWhatsappNumber = json['whatsapp_numbers'].toString();
      }
    }

    // 3. working_hours (defensive handling of List vs String)
    List<String> parsedWorkingHours = [];
    if (json['working_hours'] is List) {
      parsedWorkingHours = (json['working_hours'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    } else if (json['working_hours'] is String &&
        (json['working_hours'] as String).isNotEmpty &&
        json['working_hours'] != 'null') {
      parsedWorkingHours = [json['working_hours'] as String];
    }

    // 4. fuel_types
    List<String> parsedFuelTypes = [];
    final rawFuelTypes = json['available_fuel_types'] ?? json['fuel_types'];
    if (rawFuelTypes is List) {
      parsedFuelTypes = rawFuelTypes
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 5. station_amenities
    List<String> parsedAmenities = [];
    if (json['station_amenities'] is List) {
      parsedAmenities = (json['station_amenities'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 6. station_highlights
    List<String> parsedHighlights = [];
    if (json['station_highlights'] is List) {
      parsedHighlights = (json['station_highlights'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 7. payment_methods
    List<String> parsedPayments = [];
    if (json['payment_methods'] is List) {
      parsedPayments = (json['payment_methods'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 8. pre_order_fuel_available (defensive parsing for bool/int/string)
    bool parsedPreOrder = false;
    final rawPreOrder = json['pre_order_fuel_available'];
    if (rawPreOrder is bool) {
      parsedPreOrder = rawPreOrder;
    } else if (rawPreOrder is num) {
      parsedPreOrder = rawPreOrder == 1;
    } else if (rawPreOrder is String) {
      parsedPreOrder =
          rawPreOrder.toLowerCase() == 'true' || rawPreOrder == '1';
    }

    // 9. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 10. locations
    List<LocationItemModel>? parsedLocations;
    if (json['locations'] is List) {
      parsedLocations = (json['locations'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => LocationItemModel.fromJson(e))
          .toList();
    }

    // 11. branches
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

    return FuelBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      serviceRadius: json['service_radius']?.toString() ?? '20 km',
      fuelTypes: parsedFuelTypes,
      stationAmenities: parsedAmenities,
      stationHighlights: parsedHighlights,
      preOrderFuelAvailable: parsedPreOrder,
      about: json['about']?.toString() ?? '',
      yearsOfExperience:
          int.tryParse(json['years_of_experience']?.toString() ?? ''),
      customersServed: int.tryParse(json['customers_served']?.toString() ?? ''),
      paymentMethods: parsedPayments,
      workingDays: json['working_days']?.toString() ?? 'Mon-Sun',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      branch: parsedBranch,
      locations: parsedLocations,
      branches: parsedBranches,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/fuel/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'service_radius': serviceRadius,
      'fuel_types': fuelTypes,
      'station_amenities': stationAmenities,
      'station_highlights': stationHighlights,
      'pre_order_fuel_available': preOrderFuelAvailable,
      'about': about,
      if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
      if (customersServed != null) 'customers_served': customersServed,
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
      locations: locations ?? fallback?.locations ?? const [],
      serviceArea: serviceRadius.isNotEmpty
          ? serviceRadius
          : (fallback?.serviceArea ?? '20 km'),
      workingDays: workingDays.isNotEmpty
          ? workingDays
          : (fallback?.workingDays ?? 'Mon-Sun'),
      workingHours: workingHours.isNotEmpty
          ? workingHours.first
          : (fallback?.workingHours ?? '06:00 AM - 10:00 PM'),
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      yearsOfExperience: yearsOfExperience ?? fallback?.yearsOfExperience,
      customersServed: customersServed ?? fallback?.customersServed,
      paymentMethods: paymentMethods.isNotEmpty
          ? paymentMethods
          : (fallback?.paymentMethods ?? const []),
      availableFuelTypes: fuelTypes.isNotEmpty
          ? fuelTypes
          : (fallback?.availableFuelTypes ?? const ['Petrol', 'Diesel']),
      amenities: stationAmenities.isNotEmpty
          ? stationAmenities
          : (fallback?.amenities ?? const []),
      stationHighlights: stationHighlights.isNotEmpty
          ? stationHighlights
          : (fallback?.stationHighlights ?? const []),
      reorderFuelAvailable: preOrderFuelAvailable,
      latitude: branch?.latitude ?? fallback?.latitude,
      longitude: branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [FuelBusinessDetailsModel] from form state [ServiceBusinessDetailsModel].
  factory FuelBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    BranchModel? branch,
  }) {
    List<String> hours = [];
    if (details.workingHours.trim().isNotEmpty) {
      hours = [details.workingHours.trim()];
    } else if (branch != null && branch.workingHours.trim().isNotEmpty) {
      hours = [branch.workingHours.trim()];
    } else {
      hours = const ['06:00 AM - 10:00 PM'];
    }

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : (branch?.contactNumber.trim() ?? '');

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
        : '20 km';

    return FuelBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim(),
      ownerName: details.ownerName.trim(),
      serviceRadius: effectiveRadius,
      fuelTypes: details.availableFuelTypes.isNotEmpty
          ? details.availableFuelTypes
          : const ['Petrol', 'Diesel'],
      stationAmenities: details.amenities,
      stationHighlights: details.stationHighlights,
      preOrderFuelAvailable: details.reorderFuelAvailable,
      about: details.about.trim(),
      yearsOfExperience: details.yearsOfExperience,
      customersServed: details.customersServed,
      paymentMethods: details.paymentMethods.isNotEmpty
          ? details.paymentMethods
          : const [],
      workingDays: effectiveDays,
      workingHours: hours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
      branch: branch,
    );
  }
}

/// Response model for POST and GET `/api/fuel/business-details`
class FuelDetailsResponse {
  final bool success;
  final String message;
  final FuelBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const FuelDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory FuelDetailsResponse.fromJson(Map<String, dynamic> json) {
    FuelBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = FuelBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? errors;
    if (json['errors'] is Map<String, dynamic>) {
      errors = json['errors'] as Map<String, dynamic>;
    }

    return FuelDetailsResponse(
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
