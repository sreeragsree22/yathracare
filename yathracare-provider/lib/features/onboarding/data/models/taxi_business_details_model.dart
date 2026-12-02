import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';

/// Data model representing Taxi Service Business Details as expected and returned by:
/// - POST `/api/taxi-service/business-details`
class TaxiBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final String serviceRadius;
  final List<String> vehicleTypes;
  final List<String> taxiFleetCars;
  final String about;
  final int? yearsOfExperience;
  final int? customersServed;
  final List<String> paymentMethods;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final BranchModel? branch;
  final List<BranchModel>? branches;
  final List<LocationItemModel>? locations;

  const TaxiBusinessDetailsModel({
    this.id,
    this.providerId,
    required this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.businessName,
    required this.ownerName,
    required this.serviceRadius,
    this.vehicleTypes = const [],
    this.taxiFleetCars = const [],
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

  TaxiBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    String? serviceRadius,
    List<String>? vehicleTypes,
    List<String>? taxiFleetCars,
    String? about,
    int? yearsOfExperience,
    int? customersServed,
    List<String>? paymentMethods,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    BranchModel? branch,
    List<BranchModel>? branches,
    List<LocationItemModel>? locations,
  }) {
    return TaxiBusinessDetailsModel(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      branchId: branchId ?? this.branchId,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      serviceRadius: serviceRadius ?? this.serviceRadius,
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      taxiFleetCars: taxiFleetCars ?? this.taxiFleetCars,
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

  factory TaxiBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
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

    // 3. working_hours (defensively parse String or List<dynamic>)
    String parsedWorkingHours = '06:00 AM - 10:00 PM';
    if (json['working_hours'] is String &&
        (json['working_hours'] as String).isNotEmpty &&
        json['working_hours'] != 'null') {
      parsedWorkingHours = json['working_hours'] as String;
    } else if (json['working_hours'] is List &&
        (json['working_hours'] as List).isNotEmpty) {
      parsedWorkingHours = (json['working_hours'] as List).first?.toString() ??
          '06:00 AM - 10:00 PM';
    }

    // 4. vehicle_types
    List<String> parsedVehicleTypes = [];
    if (json['vehicle_types'] is List) {
      parsedVehicleTypes = (json['vehicle_types'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 5. taxi_fleet_cars
    List<String> parsedFleetCars = [];
    if (json['taxi_fleet_cars'] is List) {
      parsedFleetCars = (json['taxi_fleet_cars'] as List)
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }

    // 6. payment_methods
    List<String> parsedPayments = [];
    if (json['payment_methods'] is List) {
      parsedPayments = (json['payment_methods'] as List)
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

    return TaxiBusinessDetailsModel(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: parsedBranchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      serviceRadius: json['service_radius']?.toString() ?? '20 km',
      vehicleTypes: parsedVehicleTypes,
      taxiFleetCars: parsedFleetCars,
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

  /// Serializes into the exact JSON payload expected by POST `/api/taxi-service/business-details`
  Map<String, dynamic> toJson() {
    return {
      'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'service_radius': serviceRadius,
      'vehicle_types': vehicleTypes,
      'taxi_fleet_cars': taxiFleetCars,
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
    List<TaxiVehicleItem> effectiveVehicles = [];
    if (taxiFleetCars.isNotEmpty) {
      effectiveVehicles = taxiFleetCars.asMap().entries.map((entry) {
        final existing = fallback?.taxiVehicles.isNotEmpty == true &&
                entry.key < fallback!.taxiVehicles.length
            ? fallback.taxiVehicles[entry.key]
            : null;
        return TaxiVehicleItem(
          id: existing?.id ?? 'taxi_car_${entry.key + 1}',
          modelName: entry.value,
          carNumber: existing?.carNumber ?? '',
          vehicleType: existing?.vehicleType ??
              (vehicleTypes.isNotEmpty ? vehicleTypes.first : 'Sedan'),
          seatingCapacity: existing?.seatingCapacity ?? 4,
          color: existing?.color ?? 'White',
          isAvailable: existing?.isAvailable ?? true,
        );
      }).toList();
    } else {
      effectiveVehicles = fallback?.taxiVehicles ?? const [];
    }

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
          ? workingHours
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
      availableVehicleTypes: vehicleTypes.isNotEmpty
          ? vehicleTypes
          : (fallback?.availableVehicleTypes ?? const ['Sedan', 'SUV']),
      taxiVehicles: effectiveVehicles,
      latitude: branch?.latitude ?? fallback?.latitude,
      longitude: branch?.longitude ?? fallback?.longitude,
      isManuallyEdited: true,
    );
  }

  /// Creates a [TaxiBusinessDetailsModel] from form state [ServiceBusinessDetailsModel].
  factory TaxiBusinessDetailsModel.fromServiceBusinessDetails({
    required String branchId,
    required ServiceBusinessDetailsModel details,
    BranchModel? branch,
  }) {
    String effectiveHours = '';
    if (details.workingHours.trim().isNotEmpty) {
      effectiveHours = details.workingHours.trim();
    } else if (branch != null && branch.workingHours.trim().isNotEmpty) {
      effectiveHours = branch.workingHours.trim();
    } else {
      effectiveHours = '06:00 AM - 10:00 PM';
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

    final List<String> fleetCars = details.taxiVehicles.isNotEmpty
        ? details.taxiVehicles
            .map((c) => c.modelName.trim())
            .where((name) => name.isNotEmpty)
            .toList()
        : const ['Sedan Car'];

    return TaxiBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim(),
      ownerName: details.ownerName.trim(),
      serviceRadius: effectiveRadius,
      vehicleTypes: details.availableVehicleTypes.isNotEmpty
          ? details.availableVehicleTypes
          : const ['Sedan', 'SUV'],
      taxiFleetCars: fleetCars,
      about: details.about.trim(),
      yearsOfExperience: details.yearsOfExperience,
      customersServed: details.customersServed,
      paymentMethods: details.paymentMethods.isNotEmpty
          ? details.paymentMethods
          : const [],
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim(),
      branch: branch,
    );
  }
}

/// Response model for POST `/api/taxi-service/business-details`
class TaxiDetailsResponse {
  final bool success;
  final String message;
  final TaxiBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const TaxiDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory TaxiDetailsResponse.fromJson(Map<String, dynamic> json) {
    TaxiBusinessDetailsModel? details;
    if (json['data'] is Map<String, dynamic>) {
      details = TaxiBusinessDetailsModel.fromJson(
          json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? errors;
    if (json['errors'] is Map<String, dynamic>) {
      errors = json['errors'] as Map<String, dynamic>;
    }

    return TaxiDetailsResponse(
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
