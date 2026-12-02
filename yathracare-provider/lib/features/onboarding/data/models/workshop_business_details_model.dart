import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Data model representing workshop business details as expected and returned by:
/// - POST `/api/workshop/business-details`
/// - GET `/api/workshop/business-details?branch_id={branch_id}`
class WorkshopBusinessDetailsModel {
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

  const WorkshopBusinessDetailsModel({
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

  WorkshopBusinessDetailsModel copyWith({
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
    return WorkshopBusinessDetailsModel(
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

  factory WorkshopBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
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

    // 3. working_hours (defensive handling of List vs String)
    List<String> parsedWorkingHours = [];
    if (json['working_hours'] is List) {
      parsedWorkingHours =
          (json['working_hours'] as List).map((e) => e.toString()).toList();
    } else if (json['working_hours'] is String &&
        (json['working_hours'] as String).isNotEmpty) {
      parsedWorkingHours = [json['working_hours'] as String];
    }

    // 4. vehicles_supported
    List<String> parsedVehicles = [];
    if (json['vehicles_supported'] is List) {
      parsedVehicles = (json['vehicles_supported'] as List)
          .map((e) => e.toString())
          .toList();
    }

    // 5. brands_supported
    List<String> parsedBrands = [];
    if (json['brands_supported'] is List) {
      parsedBrands =
          (json['brands_supported'] as List).map((e) => e.toString()).toList();
    }

    // 6. payment_methods
    List<String> parsedPayments = [];
    if (json['payment_methods'] is List) {
      parsedPayments =
          (json['payment_methods'] as List).map((e) => e.toString()).toList();
    }

    // 7. branch object
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 8. locations
    List<LocationItemModel>? parsedLocations;
    if (json['locations'] is List) {
      parsedLocations = (json['locations'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => LocationItemModel.fromJson(e))
          .toList();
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

    return WorkshopBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      serviceRadius: json['service_radius']?.toString() ?? '',
      vehiclesSupported: parsedVehicles,
      brandsSupported: parsedBrands,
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

  /// Serializes into the exact JSON payload expected by POST /api/workshop/business-details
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
      if (customersServed != null) 'customers_served': customersServed,
      'payment_methods': paymentMethods,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'email': email,
    };
  }

  /// Converts this model into [ServiceBusinessDetailsModel] for the presentation layer.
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
          : (fallback?.workingHours ?? '09:00 AM - 09:00 PM'),
      contactNumbers: contactNumber.isNotEmpty
          ? [contactNumber]
          : (fallback?.contactNumbers ?? const []),
      whatsappNumbers: whatsappNumber.isNotEmpty
          ? [whatsappNumber]
          : (fallback?.whatsappNumbers ?? const []),
      email: email.isNotEmpty ? email : (fallback?.email ?? ''),
      brands: brandsSupported.isNotEmpty
          ? brandsSupported
          : (fallback?.brands ?? const ['Maruti Suzuki', 'Hyundai']),
      about: about.isNotEmpty ? about : (fallback?.about ?? ''),
      yearsOfExperience: yearsOfExperience ?? fallback?.yearsOfExperience,
      customersServed: customersServed ?? fallback?.customersServed,
      paymentMethods: paymentMethods.isNotEmpty
          ? paymentMethods
          : (fallback?.paymentMethods ?? const ['Cash', 'UPI']),
      supportedVehicleTypes: vehiclesSupported.isNotEmpty
          ? vehiclesSupported
          : (fallback?.supportedVehicleTypes ??
              const ['Two Wheeler', 'Four Wheeler']),
      latitude: branch?.latitude ?? fallback?.latitude,
      longitude: branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [WorkshopBusinessDetailsModel] from form state [ServiceBusinessDetailsModel]
  factory WorkshopBusinessDetailsModel.fromServiceBusinessDetails({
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
      hours = const ['09:00 AM - 09:00 PM'];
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

    return WorkshopBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim(),
      ownerName: details.ownerName.trim(),
      serviceRadius: effectiveRadius,
      vehiclesSupported: details.supportedVehicleTypes.isNotEmpty
          ? details.supportedVehicleTypes
          : const ['Two Wheeler', 'Four Wheeler'],
      brandsSupported: details.brands,
      about: details.about.trim(),
      yearsOfExperience: details.yearsOfExperience,
      customersServed: details.customersServed,
      paymentMethods: details.paymentMethods.isNotEmpty
          ? details.paymentMethods
          : const ['Cash', 'UPI'],
      workingDays: effectiveDays,
      workingHours: hours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
      branch: branch,
    );
  }
}

/// Response model for POST and GET /api/workshop/business-details
class WorkshopDetailsResponse {
  final bool success;
  final String message;
  final WorkshopBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const WorkshopDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory WorkshopDetailsResponse.fromJson(Map<String, dynamic> json) {
    WorkshopBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = WorkshopBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? errors;
    if (json['errors'] is Map<String, dynamic>) {
      errors = json['errors'] as Map<String, dynamic>;
    }

    return WorkshopDetailsResponse(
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
