import 'dart:convert';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';

/// Single location item in the Parking business details request and response payload.
class ParkingLocationItem {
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

  const ParkingLocationItem({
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

  factory ParkingLocationItem.fromJson(Map<String, dynamic> json) {
    return ParkingLocationItem(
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

/// Data model representing Parking business details as expected and returned by:
/// - POST `/api/parking/business-details`
/// - GET `/api/parking/business-details?branch_id={branch_id}`
class ParkingBusinessDetailsModel {
  final dynamic id;
  final dynamic providerId;
  final String branchId;
  final BranchModel? branch;
  final bool isEnabled;
  final bool isConfigured;
  final String businessName;
  final String ownerName;
  final List<ParkingLocationItem> locations;
  final List<BranchModel> branches;
  final List<String> vehiclesSupported;
  final int? totalParkingSlots;
  final int? availableSlots;
  final List<String> brands;
  final List<String> amenities;
  final List<String> stationHighlights;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final String email;
  final String landmark;
  final String address;
  final Map<String, dynamic> rawServiceData;

  const ParkingBusinessDetailsModel({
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
    this.vehiclesSupported = const [],
    this.totalParkingSlots,
    this.availableSlots,
    this.brands = const [],
    this.amenities = const [],
    this.stationHighlights = const [],
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    required this.email,
    this.landmark = '',
    this.address = '',
    this.rawServiceData = const {},
  });

  ParkingBusinessDetailsModel copyWith({
    dynamic id,
    dynamic providerId,
    String? branchId,
    BranchModel? branch,
    bool? isEnabled,
    bool? isConfigured,
    String? businessName,
    String? ownerName,
    List<ParkingLocationItem>? locations,
    List<BranchModel>? branches,
    List<String>? vehiclesSupported,
    int? totalParkingSlots,
    int? availableSlots,
    List<String>? brands,
    List<String>? amenities,
    List<String>? stationHighlights,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
    String? landmark,
    String? address,
    Map<String, dynamic>? rawServiceData,
  }) {
    return ParkingBusinessDetailsModel(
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
      vehiclesSupported: vehiclesSupported ?? this.vehiclesSupported,
      totalParkingSlots: totalParkingSlots ?? this.totalParkingSlots,
      availableSlots: availableSlots ?? this.availableSlots,
      brands: brands ?? this.brands,
      amenities: amenities ?? this.amenities,
      stationHighlights: stationHighlights ?? this.stationHighlights,
      workingDays: workingDays ?? this.workingDays,
      workingHours: workingHours ?? this.workingHours,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      landmark: landmark ?? this.landmark,
      address: address ?? this.address,
      rawServiceData: rawServiceData ?? this.rawServiceData,
    );
  }

  factory ParkingBusinessDetailsModel.fromJson(Map<String, dynamic> json) {
    // 1. branch_id (treat as String)
    String parsedBranchId = '';
    if (json['branch_id'] != null) {
      parsedBranchId = json['branch_id'].toString();
    } else if (json['branch'] is Map && (json['branch'] as Map)['id'] != null) {
      parsedBranchId = (json['branch'] as Map)['id'].toString();
    }

    // 2. branch (nested object)
    BranchModel? parsedBranch;
    if (json['branch'] is Map<String, dynamic>) {
      parsedBranch =
          BranchModel.fromJson(json['branch'] as Map<String, dynamic>);
    }

    // 3. locations (List of objects)
    final List<ParkingLocationItem> parsedLocations = [];
    if (json['locations'] is List) {
      for (final item in json['locations'] as List) {
        if (item is Map<String, dynamic>) {
          parsedLocations.add(ParkingLocationItem.fromJson(item));
        }
      }
    }

    // 4. branches (List of BranchModel objects)
    final List<BranchModel> parsedBranches = [];
    if (json['branches'] is List) {
      for (final item in json['branches'] as List) {
        if (item is Map<String, dynamic>) {
          parsedBranches.add(BranchModel.fromJson(item));
        }
      }
    }

    // 5. contact_number & whatsapp_number (singular fields with list fallback)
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

    // Safely parse service_data if present as Map or JSON string
    final Map<String, dynamic> sData = {};
    if (json['service_data'] is Map<String, dynamic>) {
      sData.addAll(json['service_data'] as Map<String, dynamic>);
    } else if (json['service_data'] is Map) {
      (json['service_data'] as Map).forEach((k, v) {
        sData[k.toString()] = v;
      });
    } else if (json['service_data'] is String &&
        (json['service_data'] as String).trim().isNotEmpty) {
      try {
        final decoded = jsonDecode((json['service_data'] as String).trim());
        if (decoded is Map) {
          decoded.forEach((k, v) {
            sData[k.toString()] = v;
          });
        }
      } catch (_) {}
    }

    // 7. vehicles_supported
    final List<String> parsedVehicles = OnboardingDataParsers.parseStringList(
      json['vehicles_supported'] ??
          json['vehicles_serviced'] ??
          json['vehicles'] ??
          sData['vehicles_supported'] ??
          sData['vehicles_serviced'] ??
          sData['vehicles'],
    );

    // 8. total_parking_slots
    int? parsedSlots;
    final rawSlots = json['total_parking_slots'] ??
        json['total_slots'] ??
        sData['total_parking_slots'] ??
        sData['total_slots'];
    if (rawSlots is num) {
      parsedSlots = rawSlots.toInt();
    } else if (rawSlots != null) {
      parsedSlots = int.tryParse(rawSlots.toString());
    }

    // 9. available_slots
    int? parsedAvailableSlots;
    final rawAvail = json['available_slots'] ??
        json['available_parking_slots'] ??
        json['available_ev_slots'] ??
        sData['available_slots'] ??
        sData['available_parking_slots'];
    if (rawAvail is num) {
      parsedAvailableSlots = rawAvail.toInt();
    } else if (rawAvail != null) {
      parsedAvailableSlots = int.tryParse(rawAvail.toString());
    }

    // 10. brands
    final List<String> parsedBrands = OnboardingDataParsers.parseStringList(
      json['brands'] ??
          json['brands_supported'] ??
          sData['brands'] ??
          sData['brands_supported'],
    );

    // 11. amenities
    final List<String> parsedAmenities = OnboardingDataParsers.parseStringList(
      json['amenities'] ??
          json['station_amenities'] ??
          sData['amenities'] ??
          sData['station_amenities'],
    );

    // 12. station_highlights
    final List<String> parsedHighlights = OnboardingDataParsers.parseStringList(
      json['station_highlights'] ?? sData['station_highlights'],
    );

    final isEnabled = json['is_enabled'] is bool ? json['is_enabled'] as bool : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return ParkingBusinessDetailsModel(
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
      vehiclesSupported: parsedVehicles,
      totalParkingSlots: parsedSlots,
      availableSlots: parsedAvailableSlots,
      brands: parsedBrands,
      amenities: parsedAmenities,
      stationHighlights: parsedHighlights,
      workingDays: json['working_days']?.toString() ?? 'mon',
      workingHours: parsedWorkingHours,
      contactNumber: parsedContactNumber,
      whatsappNumber: parsedWhatsappNumber,
      email: json['email']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      rawServiceData: sData,
    );
  }

  /// Serializes into the exact JSON payload expected by POST `/api/parking/business-details`
  Map<String, dynamic> toJson() {
    return {
      if (branchId.isNotEmpty) 'branch_id': branchId,
      'business_name': businessName,
      'owner_name': ownerName,
      'locations': locations.map((e) => e.toJson()).toList(),
      'vehicles_supported': vehiclesSupported,
      'total_parking_slots': totalParkingSlots ?? 0,
      if (availableSlots != null) 'available_slots': availableSlots,
      if (brands.isNotEmpty) 'brands': brands,
      if (brands.isNotEmpty) 'brands_supported': brands,
      if (amenities.isNotEmpty) 'amenities': amenities,
      if (amenities.isNotEmpty) 'station_amenities': amenities,
      if (stationHighlights.isNotEmpty) 'station_highlights': stationHighlights,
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
      supportedVehicleTypes: vehiclesSupported.isNotEmpty
          ? vehiclesSupported
          : (fallback?.supportedVehicleTypes ?? const []),
      totalSlots: totalParkingSlots ?? fallback?.totalSlots,
      availableSlots: availableSlots ?? fallback?.availableSlots,
      brands: brands.isNotEmpty ? brands : (fallback?.brands ?? const []),
      amenities: amenities.isNotEmpty ? amenities : (fallback?.amenities ?? const []),
      stationHighlights: stationHighlights.isNotEmpty ? stationHighlights : (fallback?.stationHighlights ?? const []),
      rawServiceData: rawServiceData.isNotEmpty ? rawServiceData : (fallback?.rawServiceData ?? const {}),
      isManuallyEdited: true,
      latitude:
          matchedBranch?.latitude ?? branch?.latitude ?? fallback?.latitude,
      longitude:
          matchedBranch?.longitude ?? branch?.longitude ?? fallback?.longitude,
    );
  }

  /// Builds a [ParkingBusinessDetailsModel] ready to be sent in POST from the current UI state.
  factory ParkingBusinessDetailsModel.fromServiceBusinessDetails({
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

    final effectiveContact = details.contactNumber.trim().isNotEmpty
        ? details.contactNumber.trim()
        : branch.contactNumber.trim();

    final effectiveWhatsapp = details.whatsappNumber.trim().isNotEmpty
        ? details.whatsappNumber.trim()
        : branch.whatsappNumber.trim();

    final locationPayload = [
      ParkingLocationItem(
        address: effectiveAddr,
        landmark: effectiveLandmark,
        isPrimary: branch.isPrimary,
      ),
    ];

    return ParkingBusinessDetailsModel(
      branchId: branchId,
      businessName: details.businessName.trim().isNotEmpty
          ? details.businessName.trim()
          : branch.name.trim(),
      ownerName: details.ownerName.trim().isNotEmpty
          ? details.ownerName.trim()
          : 'John Davis',
      locations: locationPayload,
      vehiclesSupported: details.supportedVehicleTypes.isNotEmpty
          ? details.supportedVehicleTypes
          : const [],
      brands: details.brands,
      amenities: details.amenities,
      stationHighlights: details.stationHighlights,
      totalParkingSlots: details.totalSlots ?? 0,
      availableSlots: details.availableSlots,
      workingDays: effectiveDays,
      workingHours: effectiveHours,
      contactNumber: effectiveContact,
      whatsappNumber: effectiveWhatsapp,
      email: details.email.trim().isNotEmpty
          ? details.email.trim()
          : 'example@gmail.com',
      rawServiceData: details.rawServiceData,
    );
  }
}

/// Standard response wrapper for Parking details API.
class ParkingDetailsResponse {
  final bool success;
  final String message;
  final ParkingBusinessDetailsModel? data;
  final Map<String, dynamic>? errors;

  const ParkingDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ParkingDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ParkingDetailsResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? ParkingBusinessDetailsModel.fromJson(
              json['data'] as Map<String, dynamic>)
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
