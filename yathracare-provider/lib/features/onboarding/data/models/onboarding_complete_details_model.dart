import 'dart:convert';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';

/// Helper parsers for varied backend payloads
class OnboardingDataParsers {
  /// Robust parsing for working_hours which can be:
  /// - String: "09:00 AM - 09:00 PM" or "24 Hours"
  /// - List: ["08:00 AM - 10:00 PM"] (1 item) or ["09:00 AM", "09:00 PM"] (2 items)
  /// - Map: {"open": "09:00 AM", "close": "09:00 PM"}
  /// - null
  static List<String> parseStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return decoded
                .map((e) => e?.toString().trim() ?? '')
                .where((s) => s.isNotEmpty)
                .toList();
          }
        } catch (_) {}
      }
      if (trimmed.isNotEmpty) return [trimmed];
    }
    return const [];
  }

  static String parseWorkingHours(dynamic value, {String fallback = '09:00 AM - 08:00 PM'}) {
    if (value == null) return fallback;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isNotEmpty ? trimmed : fallback;
    }
    if (value is List) {
      final list = value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
      if (list.isEmpty) return fallback;
      if (list.length == 1) return list.first;
      if (list.length == 2) return '${list[0]} - ${list[1]}';
      return list.join(', ');
    }
    if (value is Map) {
      final open = value['open']?.toString().trim() ?? '';
      final close = value['close']?.toString().trim() ?? '';
      if (open.isNotEmpty && close.isNotEmpty) {
        return '$open - $close';
      }
      return open.isNotEmpty ? open : (close.isNotEmpty ? close : fallback);
    }
    final str = value.toString().trim();
    return str.isNotEmpty ? str : fallback;
  }

  /// Robust parsing for working_days which can be:
  /// - String: "Mon-Sun"
  /// - List: ["Mon", "Tue", "Wed"]
  /// - null
  static String parseWorkingDays(dynamic value, {String fallback = 'Mon-Sun'}) {
    if (value == null) return fallback;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isNotEmpty ? trimmed : fallback;
    }
    if (value is List) {
      final list = value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
      return list.isNotEmpty ? list.join(', ') : fallback;
    }
    final str = value.toString().trim();
    return str.isNotEmpty ? str : fallback;
  }

  /// Robust parsing for contact numbers which can be:
  /// - num/int: 9447123456
  /// - List: ["7559811652"] or [9447123456]
  /// - String: "7559811652"
  /// - null
  static String parseContactNumber(dynamic value, {String? convenienceString, String fallback = ''}) {
    if (convenienceString != null && convenienceString.trim().isNotEmpty) {
      return convenienceString.trim();
    }
    if (value == null) return fallback;
    if (value is num) return value.toString();
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isNotEmpty ? trimmed : fallback;
    }
    if (value is List && value.isNotEmpty) {
      for (final item in value) {
        if (item != null) {
          final s = item.toString().trim();
          if (s.isNotEmpty) return s;
        }
      }
    }
    final s = value.toString().trim();
    return s.isNotEmpty ? s : fallback;
  }

  /// Robust parsing for list of contact numbers
  static List<String> parseContactNumbersList(dynamic value, {String? convenienceString}) {
    final List<String> result = [];
    if (convenienceString != null && convenienceString.trim().isNotEmpty) {
      result.add(convenienceString.trim());
    }
    if (value is List) {
      for (final item in value) {
        if (item != null) {
          final s = item.toString().trim();
          if (s.isNotEmpty && !result.contains(s)) {
            result.add(s);
          }
        }
      }
    } else if (value is num || value is String) {
      final s = value.toString().trim();
      if (s.isNotEmpty && !result.contains(s)) {
        result.add(s);
      }
    }
    return result;
  }

  /// Robust parsing of double / num
  static double? parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }
}

/// Root response model for GET & PUT / PATCH /api/onboarding/complete
class OnboardingCompleteDetailsResponse {
  final bool success;
  final String message;
  final OnboardingCompleteData? data;
  final Map<String, dynamic>? errors;

  const OnboardingCompleteDetailsResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory OnboardingCompleteDetailsResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return OnboardingCompleteDetailsResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? OnboardingCompleteData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      errors: parsedErrors,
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

/// Authoritative registration model for a business category.
/// Returned as structured objects in `registered_business_types` by the backend.
class RegisteredBusinessTypeModel {
  final String categoryId;
  final bool isRegistered;
  final String registrationStatus;
  final List<String> branchIds;

  const RegisteredBusinessTypeModel({
    required this.categoryId,
    this.isRegistered = true,
    this.registrationStatus = '',
    this.branchIds = const [],
  });

  factory RegisteredBusinessTypeModel.fromJson(dynamic json) {
    if (json is String) {
      return RegisteredBusinessTypeModel(
        categoryId: json.trim(),
        isRegistered: true,
        registrationStatus: 'registered',
        branchIds: const [],
      );
    }
    if (json is Map<String, dynamic>) {
      final List<String> branches = [];
      final rawBranches = json['branch_ids'] ?? json['branches'];
      if (rawBranches is List) {
        for (final b in rawBranches) {
          if (b != null && b.toString().trim().isNotEmpty) {
            branches.add(b.toString().trim());
          }
        }
      }
      return RegisteredBusinessTypeModel(
        categoryId: json['category_id']?.toString().trim() ?? '',
        isRegistered: json['is_registered'] == true ||
            json['is_registered'] == 1 ||
            json['is_registered'] == 'true',
        registrationStatus: json['registration_status']?.toString().trim() ?? '',
        branchIds: branches,
      );
    }
    return RegisteredBusinessTypeModel(
      categoryId: json.toString().trim(),
      isRegistered: true,
      registrationStatus: '',
      branchIds: const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'is_registered': isRegistered,
        'registration_status': registrationStatus,
        'branch_ids': branchIds,
      };
}

/// The `data` envelope inside GET & PUT / PATCH /api/onboarding/complete
class OnboardingCompleteData {
  final OnboardingProviderModel? provider;
  final List<String> businessTypes;
  final List<RegisteredBusinessTypeModel> registeredBusinessTypes;
  final List<String> submittedBusinessTypes;
  final List<BranchModel> branches;
  final Map<String, OnboardingBusinessDetailModel> businessDetails;
  final Map<String, OnboardingStaffAvailabilityModel> staffAvailability;
  final List<OnboardingDocumentModel> documents;
  final Map<String, dynamic> rawPhotos;
  final List<dynamic> services;

  const OnboardingCompleteData({
    this.provider,
    this.businessTypes = const [],
    this.registeredBusinessTypes = const [],
    this.submittedBusinessTypes = const [],
    this.branches = const [],
    this.businessDetails = const {},
    this.staffAvailability = const {},
    this.documents = const [],
    this.rawPhotos = const {},
    this.services = const [],
  });

  /// Returns only the category slugs that are genuinely registered.
  List<String> get registeredBusinessCategorySlugs => registeredBusinessTypes
      .where((r) => r.isRegistered && r.categoryId.isNotEmpty)
      .map((r) => r.categoryId)
      .toList();

  /// Authoritatively checks whether a category is registered
  bool isCategoryRegistered(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    return registeredBusinessTypes.any(
      (r) => r.isRegistered && ServiceIdentifiers.normalize(r.categoryId) == norm,
    );
  }

  /// Gets registered branch IDs for a category
  List<String> getBranchIdsForCategory(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    for (final r in registeredBusinessTypes) {
      if (r.isRegistered && ServiceIdentifiers.normalize(r.categoryId) == norm) {
        return r.branchIds;
      }
    }
    return const [];
  }

  factory OnboardingCompleteData.fromJson(Map<String, dynamic> json) {
    // 1. Provider
    OnboardingProviderModel? providerModel;
    if (json['provider'] is Map<String, dynamic>) {
      providerModel = OnboardingProviderModel.fromJson(json['provider'] as Map<String, dynamic>);
    }

    // 2. Business types & Registered business types
    final List<RegisteredBusinessTypeModel> regBTypes = [];
    final rawRegTypes = json['registered_business_types'] ??
        json['registered_services'] ??
        (json['provider'] is Map ? json['provider']['registered_business_types'] : null);
    if (rawRegTypes is List) {
      for (final t in rawRegTypes) {
        if (t != null) {
          final model = RegisteredBusinessTypeModel.fromJson(t);
          if (model.categoryId.isNotEmpty) {
            regBTypes.add(model);
          }
        }
      }
    }

    final List<String> submittedBTypes = [];
    final rawSubmitted = json['submitted_business_types'];
    if (rawSubmitted is List) {
      for (final s in rawSubmitted) {
        if (s != null && s.toString().trim().isNotEmpty) {
          submittedBTypes.add(s.toString().trim());
        }
      }
    }

    final List<String> bTypes = [];
    final rawTypes = json['business_types'] ??
        providerModel?.businessTypes ??
        (submittedBTypes.isNotEmpty ? submittedBTypes : regBTypes.map((r) => r.categoryId).toList());
    if (rawTypes is List) {
      for (final t in rawTypes) {
        if (t != null && t.toString().trim().isNotEmpty) {
          bTypes.add(t.toString().trim());
        }
      }
    }

    // 3. Branches: check json['branches'] first, fallback to provider.locations
    final List<BranchModel> branchList = [];
    final rawBranches = json['branches'] ?? providerModel?.locations;
    if (rawBranches is List) {
      for (final b in rawBranches) {
        if (b is Map<String, dynamic>) {
          branchList.add(BranchModel.fromJson(b));
        }
      }
    }

    // 4. Business details: supports both {branch_id}:{category_id} composite keys and category keys
    final Map<String, OnboardingBusinessDetailModel> bDetails = {};
    final rawBusinessDetails = json['business_details'] ?? providerModel?.rawBusinessDetails;
    if (rawBusinessDetails is Map<String, dynamic>) {
      rawBusinessDetails.forEach((key, val) {
        if (val is Map<String, dynamic>) {
          bDetails[key] = OnboardingBusinessDetailModel.fromJson(key, val);
        }
      });
    }

    // 5. Staff availability: check json['staff_availability'], json['staff_details'], json['staff'], or provider.staffAvailability
    final Map<String, OnboardingStaffAvailabilityModel> sAvailability = {};
    final rawStaff = json['staff_availability'] ??
        json['staff_details'] ??
        json['staff'] ??
        providerModel?.staffAvailability;
    if (rawStaff is Map<String, dynamic>) {
      rawStaff.forEach((catKey, val) {
        if (val is Map<String, dynamic>) {
          sAvailability[catKey] = OnboardingStaffAvailabilityModel.fromJson(catKey, val);
        }
      });
    }

    // 6. Documents: check json['documents'] or provider.documents
    final List<OnboardingDocumentModel> docList = [];
    final rawDocs = json['documents'] ?? providerModel?.rawDocuments;
    if (rawDocs is List) {
      for (final d in rawDocs) {
        if (d is Map<String, dynamic>) {
          docList.add(OnboardingDocumentModel.fromJson(d));
        }
      }
    }

    // 7. Photos: gather main_photos, work_photos, all_main_photos, all_work_photos (from top-level or nested provider)
    final Map<String, dynamic> photosMap = {};
    final providerJson = json['provider'] is Map<String, dynamic>
        ? json['provider'] as Map<String, dynamic>
        : null;

    final rawMainPhotos = json['main_photos'] ?? providerJson?['main_photos'];
    final rawWorkPhotos = json['work_photos'] ?? providerJson?['work_photos'];
    if (rawMainPhotos != null) photosMap['main_photos'] = rawMainPhotos;
    if (rawWorkPhotos != null) photosMap['work_photos'] = rawWorkPhotos;
    if (json['all_main_photos'] != null) photosMap['all_main_photos'] = json['all_main_photos'];
    if (json['all_work_photos'] != null) photosMap['all_work_photos'] = json['all_work_photos'];
    if (providerJson?['all_main_photos'] != null) {
      photosMap['all_main_photos'] = providerJson!['all_main_photos'];
    }
    if (providerJson?['all_work_photos'] != null) {
      photosMap['all_work_photos'] = providerJson!['all_work_photos'];
    }

    // 8. Services: check json['services'] or json['selected_services'] or provider services
    final List<dynamic> servicesList = [];
    final rawServices = json['services'] ??
        json['selected_services'] ??
        providerJson?['services'] ??
        providerJson?['selected_services'];
    if (rawServices is List) {
      servicesList.addAll(rawServices);
    }

    return OnboardingCompleteData(
      provider: providerModel,
      businessTypes: bTypes,
      registeredBusinessTypes: regBTypes,
      submittedBusinessTypes: submittedBTypes,
      branches: branchList,
      businessDetails: bDetails,
      staffAvailability: sAvailability,
      documents: docList,
      rawPhotos: photosMap,
      services: servicesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (provider != null) 'provider': provider!.toJson(),
      'business_types': businessTypes,
      if (registeredBusinessTypes.isNotEmpty)
        'registered_business_types':
            registeredBusinessTypes.map((r) => r.toJson()).toList(),
      if (submittedBusinessTypes.isNotEmpty)
        'submitted_business_types': submittedBusinessTypes,
      'branches': branches.map((b) => b.toJson()).toList(),
      'business_details': businessDetails.map((k, v) => MapEntry(k, v.toJson())),
      'staff_availability': staffAvailability.map((k, v) => MapEntry(k, v.toJson())),
      'documents': documents.map((d) => d.toJson()).toList(),
      'photos': rawPhotos,
      if (services.isNotEmpty) 'services': services,
    };
  }
}

/// Provider details nested in GET /api/onboarding/complete
class OnboardingProviderModel {
  final int? id;
  final int? userId;
  final String businessName;
  final List<String> businessTypes;
  final String ownerName;
  final String email;
  final String address;
  final String? serviceArea;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final bool is24x7Available;
  final String status;
  final String? rejectionReason;
  final String? createdAt;
  final String? updatedAt;
  final dynamic mainPhotos;
  final dynamic workPhotos;
  final Map<String, dynamic>? staffAvailability;
  final Map<String, dynamic>? rawBusinessDetails;
  final List<dynamic>? locations;
  final List<dynamic>? rawDocuments;

  const OnboardingProviderModel({
    this.id,
    this.userId,
    required this.businessName,
    this.businessTypes = const [],
    required this.ownerName,
    required this.email,
    this.address = '',
    this.serviceArea,
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    this.is24x7Available = false,
    this.status = 'UNDER_REVIEW',
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
    this.mainPhotos = const [],
    this.workPhotos = const [],
    this.staffAvailability,
    this.rawBusinessDetails,
    this.locations,
    this.rawDocuments,
  });

  factory OnboardingProviderModel.fromJson(Map<String, dynamic> json) {
    final List<String> bTypes = [];
    if (json['business_types'] is List) {
      for (final t in json['business_types'] as List) {
        if (t != null && t.toString().trim().isNotEmpty) {
          bTypes.add(t.toString().trim());
        }
      }
    }

    final workingDays = OnboardingDataParsers.parseWorkingDays(json['working_days']);
    final workingHours = OnboardingDataParsers.parseWorkingHours(json['working_hours']);
    final contact = OnboardingDataParsers.parseContactNumber(
      json['contact_numbers'],
      convenienceString: json['contact_number']?.toString(),
    );
    final whatsapp = OnboardingDataParsers.parseContactNumber(
      json['whatsapp_numbers'],
      convenienceString: json['whatsapp_number']?.toString(),
    );

    return OnboardingProviderModel(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      userId: json['user_id'] is num ? (json['user_id'] as num).toInt() : int.tryParse(json['user_id']?.toString() ?? ''),
      businessName: json['business_name']?.toString() ?? '',
      businessTypes: bTypes,
      ownerName: json['owner_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      serviceArea: json['service_area']?.toString(),
      workingDays: workingDays,
      workingHours: workingHours,
      contactNumber: contact,
      whatsappNumber: whatsapp,
      is24x7Available: json['is_24x7_available'] == true ||
          json['is_24x7_available'] == 1 ||
          json['is_24x7_available'] == '1',
      status: json['status']?.toString() ?? 'UNDER_REVIEW',
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      mainPhotos: json['main_photos'] ?? const [],
      workPhotos: json['work_photos'] ?? const [],
      staffAvailability: json['staff_availability'] is Map<String, dynamic> ? json['staff_availability'] as Map<String, dynamic> : null,
      rawBusinessDetails: json['business_details'] is Map<String, dynamic> ? json['business_details'] as Map<String, dynamic> : null,
      locations: json['locations'] is List ? (json['locations'] as List) : null,
      rawDocuments: json['documents'] is List ? (json['documents'] as List) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'business_name': businessName,
      'business_types': businessTypes,
      'owner_name': ownerName,
      'email': email,
      'address': address,
      if (serviceArea != null) 'service_area': serviceArea,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'is_24x7_available': is24x7Available,
      'status': status,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      'main_photos': mainPhotos,
      'work_photos': workPhotos,
    };
  }
}

/// Represents a business details record for a category or `{branch_id}:{category_id}`
class OnboardingBusinessDetailModel {
  final String key;
  final int? id;
  final int? providerId;
  final String? branchId;
  final bool isEnabled;
  final bool isConfigured;
  final String categoryId;
  final String businessName;
  final String ownerName;
  final String email;
  final String address;
  final String? serviceArea;
  final String workingDays;
  final String workingHours;
  final String contactNumber;
  final String whatsappNumber;
  final List<String> contactNumbersList;
  final List<String> whatsappNumbersList;
  final bool is24x7Available;
  final Map<String, dynamic> serviceData;
  final int? customersServed;
  final String? createdAt;
  final String? updatedAt;

  const OnboardingBusinessDetailModel({
    required this.key,
    this.id,
    this.providerId,
    this.branchId,
    this.isEnabled = true,
    this.isConfigured = true,
    required this.categoryId,
    required this.businessName,
    required this.ownerName,
    required this.email,
    this.address = '',
    this.serviceArea,
    required this.workingDays,
    required this.workingHours,
    required this.contactNumber,
    required this.whatsappNumber,
    this.contactNumbersList = const [],
    this.whatsappNumbersList = const [],
    this.is24x7Available = false,
    this.serviceData = const {},
    this.customersServed,
    this.createdAt,
    this.updatedAt,
  });

  factory OnboardingBusinessDetailModel.fromJson(dynamic mapKeyOrJson, [Map<String, dynamic>? jsonMap]) {
    final String mapKey = jsonMap != null ? mapKeyOrJson.toString() : '';
    final Map<String, dynamic> json = jsonMap ?? (mapKeyOrJson as Map<String, dynamic>);
    final catId = json['category_id']?.toString() ??
        (mapKey.contains(':') ? mapKey.split(':').last : mapKey);
    final branchId = json['branch_id']?.toString() ??
        (mapKey.contains(':') ? mapKey.split(':').first : null);

    final workingDays = OnboardingDataParsers.parseWorkingDays(json['working_days']);
    final workingHours = OnboardingDataParsers.parseWorkingHours(json['working_hours']);
    final contact = OnboardingDataParsers.parseContactNumber(
      json['contact_numbers'],
      convenienceString: json['contact_number']?.toString(),
    );
    final whatsapp = OnboardingDataParsers.parseContactNumber(
      json['whatsapp_numbers'],
      convenienceString: json['whatsapp_number']?.toString(),
    );

    final contactList = OnboardingDataParsers.parseContactNumbersList(
      json['contact_numbers'],
      convenienceString: json['contact_number']?.toString(),
    );
    final whatsappList = OnboardingDataParsers.parseContactNumbersList(
      json['whatsapp_numbers'],
      convenienceString: json['whatsapp_number']?.toString(),
    );

    // Parse service_data safely as Map, preserving nested objects, lists, numbers, booleans, strings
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

    // Capture category-specific fields directly on json if not in sData
    const categorySpecificKeys = [
      'service_radius',
      'service_area',
      'vehicles_supported',
      'vehicles_serviced',
      'vehicles',
      'brands_supported',
      'brands',
      'about',
      'years_of_experience',
      'customers_served',
      'payment_methods',
      'languages_known',
      'languages',
      'jobs_completed',
      'supported_tyre_brands',
      'amenities',
      'station_amenities',
      'custom_amenities',
      'station_highlights',
      'custom_station_highlights',
      'total_ev_slots',
      'available_ev_slots',
      'available_slots',
      'available_parking_slots',
      'total_parking_slots',
      'total_slots',
      'fuel_types',
      'available_fuel_types',
      'pre_order_fuel_available',
      'reorder_fuel_available',
      'valid_commercial_towing_license',
      'is_licensed',
      'fully_insured_transit_service',
      'is_insured',
      'live_support_24x7',
      'has_24x7_live_support',
      'no_hidden_charges_guarantee',
      'no_hidden_charges',
      'government_registered_facility',
      'is_registered',
      'expert_staff_technicians',
      'has_expert_staff',
      'is_pickup_available',
      'taxi_fleet_cars',
      'taxi_vehicles',
      'car_fleet_data',
      'fleet_cars',
      'vehicle_types',
      'car_rental',
      'bike_rental',
      'popular_vehicles',
      'available_vehicle_types',
      'why_choose_us',
      'vehicle_home_delivery_available',
    ];

    for (final key in categorySpecificKeys) {
      if (json.containsKey(key) && json[key] != null && !sData.containsKey(key)) {
        sData[key] = json[key];
      }
    }

    final addr = json['address']?.toString() ??
        (sData['address']?.toString() ?? '');

    // Consistent fuel_types / available_fuel_types handling
    if (sData.containsKey('fuel_types') && !sData.containsKey('available_fuel_types')) {
      sData['available_fuel_types'] = sData['fuel_types'];
    } else if (sData.containsKey('available_fuel_types') && !sData.containsKey('fuel_types')) {
      sData['fuel_types'] = sData['available_fuel_types'];
    }

    final custServed = json['customers_served'] is num
        ? (json['customers_served'] as num).toInt()
        : (sData['customers_served'] is num
            ? (sData['customers_served'] as num).toInt()
            : int.tryParse(json['customers_served']?.toString() ??
                (sData['customers_served']?.toString() ?? '')));

    final parsedServiceArea = json['service_area']?.toString() ??
        json['service_radius']?.toString() ??
        sData['service_radius']?.toString() ??
        sData['service_area']?.toString();

    String parsedOwner =
        json['owner_name']?.toString() ?? json['owner']?.toString() ?? '';
    if (parsedOwner.isEmpty) {
      parsedOwner =
          sData['owner_name']?.toString() ?? sData['owner']?.toString() ?? '';
    }

    final isEnabled = json['is_enabled'] is bool
        ? json['is_enabled'] as bool
        : true;
    final isConfigured = json['is_configured'] is bool
        ? json['is_configured'] as bool
        : (json['id'] != null);

    return OnboardingBusinessDetailModel(
      key: mapKey,
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      providerId: json['provider_id'] is num ? (json['provider_id'] as num).toInt() : int.tryParse(json['provider_id']?.toString() ?? ''),
      branchId: branchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      categoryId: catId,
      businessName: json['business_name']?.toString() ?? '',
      ownerName: parsedOwner,
      email: json['email']?.toString() ?? '',
      address: addr,
      serviceArea: parsedServiceArea,
      workingDays: workingDays,
      workingHours: workingHours,
      contactNumber: contact,
      whatsappNumber: whatsapp,
      contactNumbersList: contactList,
      whatsappNumbersList: whatsappList,
      is24x7Available: json['is_24x7_available'] == true ||
          json['is_24x7_available'] == 1 ||
          json['is_24x7_available'] == '1',
      serviceData: sData,
      customersServed: custServed,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  /// Converts to app's standard [ServiceBusinessDetailsModel]
  /// Resolves the business details record for a specific [branchId] and [categoryId]
  static OnboardingBusinessDetailModel? resolveBranchBusinessDetail({
    required Map<String, OnboardingBusinessDetailModel> businessDetails,
    required String branchId,
    required String categoryId,
    bool isPrimary = false,
  }) {
    final normCat = ServiceIdentifiers.normalize(categoryId);
    final cleanBranchId = branchId.trim();

    // 1. Composite key: "{branch_id}:{category_id}" (both raw & normalized)
    for (final key in ['$cleanBranchId:$categoryId', '$cleanBranchId:$normCat']) {
      if (businessDetails.containsKey(key)) {
        final detail = businessDetails[key]!;
        if (detail.branchId == null ||
            detail.branchId!.isEmpty ||
            detail.branchId == cleanBranchId) {
          return detail;
        }
      }
    }

    // 2. Scan all entries to find a matching categoryId & branchId
    if (cleanBranchId.isNotEmpty) {
      for (final entry in businessDetails.values) {
        if (ServiceIdentifiers.normalize(entry.categoryId) == normCat &&
            entry.branchId == cleanBranchId) {
          return entry;
        }
      }
    }

    // 3. Fallback: unassigned category detail ONLY for primary branch or when branchId is empty / 'branch_1'
    final isPrimaryOrFirst = isPrimary || cleanBranchId == 'branch_1' || cleanBranchId.isEmpty;
    if (isPrimaryOrFirst) {
      for (final key in [categoryId, normCat]) {
        if (businessDetails.containsKey(key)) {
          final detail = businessDetails[key]!;
          if (detail.branchId == null || detail.branchId!.isEmpty || detail.branchId == cleanBranchId) {
            return detail;
          }
        }
      }

      for (final entry in businessDetails.values) {
        if (ServiceIdentifiers.normalize(entry.categoryId) == normCat) {
          if (entry.branchId == null || entry.branchId!.isEmpty) {
            return entry;
          }
        }
      }
    }

    return null;
  }

  /// Converts to app's standard [ServiceBusinessDetailsModel]
  ServiceBusinessDetailsModel toServiceBusinessDetailsModel({
    String? categoryTitle,
    ServiceBusinessDetailsModel? fallback,
  }) {
    final title = (categoryTitle != null && categoryTitle.isNotEmpty) ? categoryTitle : categoryId;
    final sameCategoryFallback = (fallback != null &&
            (fallback.branchId == null ||
                fallback.branchId!.isEmpty ||
                fallback.branchId == branchId) &&
            (ServiceIdentifiers.normalize(fallback.categoryTitle) ==
                    ServiceIdentifiers.normalize(categoryId) ||
                fallback.categoryTitle.isEmpty))
        ? fallback
        : null;

    final effectiveVehicles = OnboardingDataParsers.parseStringList(
      serviceData['vehicles_supported'] ??
          serviceData['vehicles_serviced'] ??
          serviceData['vehicles'] ??
          (sameCategoryFallback?.supportedVehicleTypes),
    );

    final effectiveBrands = OnboardingDataParsers.parseStringList(
      serviceData['brands_supported'] ??
          serviceData['brands'] ??
          (sameCategoryFallback?.brands),
    );

    final effectivePaymentMethods = ServiceIdentifiers.supportsPaymentMethods(categoryId)
        ? OnboardingDataParsers.parseStringList(
            serviceData['payment_methods'] ?? (sameCategoryFallback?.paymentMethods),
          )
        : const <String>[];

    final effectiveAmenities = OnboardingDataParsers.parseStringList(
      serviceData['amenities'] ??
          serviceData['station_amenities'] ??
          (sameCategoryFallback?.amenities),
    );

    final effectiveStationHighlights = OnboardingDataParsers.parseStringList(
      serviceData['station_highlights'] ?? (sameCategoryFallback?.stationHighlights),
    );

    final effectiveFuelTypes = OnboardingDataParsers.parseStringList(
      serviceData['available_fuel_types'] ??
          serviceData['fuel_types'] ??
          (sameCategoryFallback?.availableFuelTypes),
    );

    final effectiveLanguages = OnboardingDataParsers.parseStringList(
      serviceData['languages_known'] ??
          serviceData['languages'] ??
          serviceData['supported_languages'] ??
          (sameCategoryFallback?.languages),
    );

    final effectiveTyreBrands = OnboardingDataParsers.parseStringList(
      serviceData['supported_tyre_brands'] ??
          (sameCategoryFallback?.supportedTyreBrands),
    );

    final effectiveContactNumbers = contactNumbersList.isNotEmpty
        ? contactNumbersList
        : (contactNumber.isNotEmpty
            ? [contactNumber]
            : (sameCategoryFallback?.contactNumbers ?? const []));

    final effectiveWhatsappNumbers = whatsappNumbersList.isNotEmpty
        ? whatsappNumbersList
        : (whatsappNumber.isNotEmpty
            ? [whatsappNumber]
            : (sameCategoryFallback?.whatsappNumbers ?? const []));

    int? parsedExp;
    final rawExp = serviceData['years_of_experience'];
    if (rawExp is num) {
      parsedExp = rawExp.toInt();
    } else if (rawExp != null) {
      parsedExp = int.tryParse(rawExp.toString());
    }
    parsedExp ??= sameCategoryFallback?.yearsOfExperience;

    int? parsedJobs;
    final rawJobs = serviceData['jobs_completed'];
    if (rawJobs is num) {
      parsedJobs = rawJobs.toInt();
    } else if (rawJobs != null) {
      parsedJobs = int.tryParse(rawJobs.toString());
    }
    parsedJobs ??= sameCategoryFallback?.jobsCompleted;

    int? parsedAvailEv;
    final rawAvailEv = serviceData['available_ev_slots'];
    if (rawAvailEv is num) {
      parsedAvailEv = rawAvailEv.toInt();
    } else if (rawAvailEv != null) {
      parsedAvailEv = int.tryParse(rawAvailEv.toString());
    }
    parsedAvailEv ??= sameCategoryFallback?.availableEvSlots;

    int? parsedTotalEv;
    final rawTotalEv = serviceData['total_ev_slots'];
    if (rawTotalEv is num) {
      parsedTotalEv = rawTotalEv.toInt();
    } else if (rawTotalEv != null) {
      parsedTotalEv = int.tryParse(rawTotalEv.toString());
    }
    parsedTotalEv ??= sameCategoryFallback?.totalEvSlots;

    int? parsedTotalSlots;
    final rawTotalSlots = serviceData['total_parking_slots'] ?? serviceData['total_slots'];
    if (rawTotalSlots is num) {
      parsedTotalSlots = rawTotalSlots.toInt();
    } else if (rawTotalSlots != null) {
      parsedTotalSlots = int.tryParse(rawTotalSlots.toString());
    }
    parsedTotalSlots ??= sameCategoryFallback?.totalSlots;

    int? parsedAvailSlots;
    final rawAvailSlots = serviceData['available_slots'] ??
        serviceData['available_parking_slots'] ??
        serviceData['available_ev_slots'];
    if (rawAvailSlots is num) {
      parsedAvailSlots = rawAvailSlots.toInt();
    } else if (rawAvailSlots != null) {
      parsedAvailSlots = int.tryParse(rawAvailSlots.toString());
    }
    parsedAvailSlots ??= sameCategoryFallback?.availableSlots ?? sameCategoryFallback?.availableEvSlots;

    // Towing booleans
    final bool isLic = serviceData['valid_commercial_towing_license'] == true ||
        serviceData['is_licensed'] == 1 ||
        serviceData['is_licensed'] == true ||
        (sameCategoryFallback?.isLicensed ?? false);

    final bool isIns = serviceData['fully_insured_transit_service'] == true ||
        serviceData['is_insured'] == 1 ||
        serviceData['is_insured'] == true ||
        (sameCategoryFallback?.isInsured ?? false);

    final bool hasSupport = serviceData['live_support_24x7'] == true ||
        serviceData['has_24x7_live_support'] == 1 ||
        serviceData['has_24x7_live_support'] == true ||
        (sameCategoryFallback?.has24x7LiveSupport ?? false);

    final bool noHidden = serviceData['no_hidden_charges_guarantee'] == true ||
        serviceData['no_hidden_charges'] == 1 ||
        serviceData['no_hidden_charges'] == true ||
        (sameCategoryFallback?.noHiddenCharges ?? false);

    // Vehicle Scrap booleans
    final bool isReg = serviceData['government_registered_facility'] == true ||
        serviceData['is_scrap_yard_registered'] == true ||
        serviceData['is_scrap_yard_registered'] == 1 ||
        serviceData['is_registered'] == 1 ||
        serviceData['is_registered'] == true ||
        (sameCategoryFallback?.isRegistered ?? false);

    final bool hasStaff = serviceData['expert_staff_technicians'] == true ||
        serviceData['has_expert_evaluators'] == true ||
        serviceData['has_expert_evaluators'] == 1 ||
        serviceData['has_expert_staff'] == 1 ||
        serviceData['has_expert_staff'] == true ||
        (sameCategoryFallback?.hasExpertStaff ?? false);

    final bool isPickup = serviceData['free_pickup_service'] == true ||
        serviceData['provides_free_pickup'] == true ||
        serviceData['provides_free_pickup'] == 1 ||
        serviceData['is_pickup_available'] == 1 ||
        serviceData['is_pickup_available'] == true ||
        (sameCategoryFallback?.isPickupAvailable ?? false);

    final bool reorderFuel = serviceData['pre_order_fuel_available'] == true ||
        serviceData['pre_order_fuel_available'] == 1 ||
        serviceData['pre_order_fuel_available'] == '1' ||
        serviceData['pre_order_fuel_available'] == 'true' ||
        serviceData['reorder_fuel_available'] == true ||
        (sameCategoryFallback?.reorderFuelAvailable ?? false);

    // Rental nested objects
    final carRentalMap = serviceData['car_rental'] is Map ? serviceData['car_rental'] as Map : null;
    final bikeRentalMap = serviceData['bike_rental'] is Map ? serviceData['bike_rental'] as Map : null;

    final List<String> availCarTypes = carRentalMap != null
        ? OnboardingDataParsers.parseStringList(carRentalMap['available_car_types'])
        : (sameCategoryFallback?.availableCarTypes ?? const []);

    final List<String> carWhy = carRentalMap != null
        ? OnboardingDataParsers.parseStringList(carRentalMap['why_choose_us'])
        : (sameCategoryFallback?.carWhyChoose ?? const []);

    final bool carDelivery = carRentalMap != null
        ? (carRentalMap['doorstep_car_delivery_available'] == true ||
            carRentalMap['doorstep_car_delivery_available'] == 1 ||
            carRentalMap['vehicle_home_delivery_available'] == true ||
            carRentalMap['vehicle_home_delivery_available'] == 1 ||
            carRentalMap['car_delivery_available'] == true)
        : (sameCategoryFallback?.carDeliveryAvailable ?? false);

    final List<String> availBikeTypes = bikeRentalMap != null
        ? OnboardingDataParsers.parseStringList(bikeRentalMap['available_bike_types'])
        : (sameCategoryFallback?.availableBikeTypes ?? const []);

    final List<String> bikeWhy = bikeRentalMap != null
        ? OnboardingDataParsers.parseStringList(bikeRentalMap['why_choose_us'])
        : (sameCategoryFallback?.bikeWhyChoose ?? const []);

    final bool bikeDelivery = bikeRentalMap != null
        ? (bikeRentalMap['doorstep_bike_delivery_available'] == true ||
            bikeRentalMap['doorstep_bike_delivery_available'] == 1 ||
            bikeRentalMap['vehicle_home_delivery_available'] == true ||
            bikeRentalMap['vehicle_home_delivery_available'] == 1 ||
            bikeRentalMap['bike_delivery_available'] == true)
        : (sameCategoryFallback?.bikeDeliveryAvailable ?? false);

    // Marketplace / General Rental
    final List<String> availVehTypes = OnboardingDataParsers.parseStringList(
      serviceData['available_vehicle_types'] ?? (sameCategoryFallback?.availableVehicleTypes),
    );

    final List<String> genWhy = OnboardingDataParsers.parseStringList(
      serviceData['why_choose_us'] ?? serviceData['why_choose'] ?? (sameCategoryFallback?.whyChoose),
    );

    final bool genDelivery = serviceData['vehicle_home_delivery_available'] == true ||
        serviceData['delivery_available'] == true ||
        (sameCategoryFallback?.deliveryAvailable ?? false);

    // Taxi vehicles
    final rawTaxi = serviceData['taxi_fleet_cars'] ??
        serviceData['taxi_vehicles'] ??
        serviceData['car_fleet_data'] ??
        serviceData['fleet_cars'];
    final List<TaxiVehicleItem> taxiItems = [];
    if (rawTaxi is List) {
      for (final item in rawTaxi) {
        if (item is Map<String, dynamic>) {
          taxiItems.add(TaxiVehicleItem.fromJson(item));
        } else if (item != null && item.toString().trim().isNotEmpty) {
          taxiItems.add(TaxiVehicleItem(
            id: item.toString().trim(),
            modelName: item.toString().trim(),
            vehicleType: 'Car',
            seatingCapacity: 4,
          ));
        }
      }
    } else if (rawTaxi is String) {
      final parsed = OnboardingDataParsers.parseStringList(rawTaxi);
      for (final name in parsed) {
        taxiItems.add(TaxiVehicleItem(
          id: name,
          modelName: name,
          vehicleType: 'Car',
          seatingCapacity: 4,
        ));
      }
    }
    final effectiveTaxiVehicles = taxiItems.isNotEmpty ? taxiItems : (sameCategoryFallback?.taxiVehicles ?? const []);

    // Marketplace popular vehicles
    final rawPopVehicles = serviceData['popular_vehicles'];
    final List<MarketplacePopularVehicleItem> popItems = [];
    if (rawPopVehicles is List) {
      for (final item in rawPopVehicles) {
        if (item is Map<String, dynamic>) {
          popItems.add(MarketplacePopularVehicleItem.fromJson(item));
        } else if (item is Map) {
          popItems.add(MarketplacePopularVehicleItem.fromJson(
              item.map((k, v) => MapEntry(k.toString(), v))));
        } else if (item is MarketplacePopularVehicleItem) {
          popItems.add(item);
        } else if (item != null && item.toString().trim().isNotEmpty) {
          popItems.add(MarketplacePopularVehicleItem(
            id: item.toString().trim(),
            name: item.toString().trim(),
            category: 'Hatchback',
            fuelType: 'Petrol',
            imagePath: 'assets/images/car1.png',
          ));
        }
      }
    }
    final effectivePopularVehicles = popItems.isNotEmpty
        ? popItems
        : (sameCategoryFallback?.popularVehicles ?? const []);

    final List<String> ambTypes = OnboardingDataParsers.parseStringList(
      serviceData['ambulance_types'] ?? serviceData['ambulance_type'],
    );
    final List<String> ambServices = OnboardingDataParsers.parseStringList(
      serviceData['services_offered'] ?? serviceData['offered_services'],
    );
    final bool is24x7 = serviceData['is_24x7_available'] == true ||
        serviceData['is_24x7_available'] == 1 ||
        serviceData['is_24x7_available'] == '1' ||
        serviceData['is_24x7_available'] == 'true' ||
        is24x7Available;
    final String? servRadius = serviceData['service_radius']?.toString().trim();

    return ServiceBusinessDetailsModel(
      id: id,
      providerId: providerId,
      branchId: branchId,
      isEnabled: isEnabled,
      isConfigured: isConfigured,
      categoryId: categoryId,
      categoryTitle: title,
      businessName: businessName.isNotEmpty ? businessName : (sameCategoryFallback?.businessName ?? ''),
      ownerName: ownerName.isNotEmpty ? ownerName : (sameCategoryFallback?.ownerName ?? ''),
      email: email.isNotEmpty ? email : (sameCategoryFallback?.email ?? ''),
      contactNumbers: effectiveContactNumbers,
      whatsappNumbers: effectiveWhatsappNumbers,
      address: address.isNotEmpty ? address : (sameCategoryFallback?.address ?? ''),
      landmark: sameCategoryFallback?.landmark ?? '',
      serviceArea: serviceArea ?? (sameCategoryFallback?.serviceArea ?? ''),
      workingDays: workingDays.isNotEmpty ? workingDays : (sameCategoryFallback?.workingDays ?? ''),
      workingHours: workingHours.isNotEmpty ? workingHours : (sameCategoryFallback?.workingHours ?? ''),
      about: serviceData['about']?.toString() ?? (sameCategoryFallback?.about ?? ''),
      yearsOfExperience: parsedExp,
      customersServed: customersServed ?? sameCategoryFallback?.customersServed,
      paymentMethods: effectivePaymentMethods,
      supportedVehicleTypes: effectiveVehicles,
      brands: effectiveBrands,
      languages: effectiveLanguages,
      supportedTyreBrands: effectiveTyreBrands,
      jobsCompleted: parsedJobs,
      amenities: effectiveAmenities,
      stationHighlights: effectiveStationHighlights,
      availableEvSlots: parsedAvailEv,
      totalEvSlots: parsedTotalEv,
      totalSlots: parsedTotalSlots,
      availableSlots: parsedAvailSlots,
      availableFuelTypes: effectiveFuelTypes,
      reorderFuelAvailable: reorderFuel,
      isLicensed: isLic,
      isInsured: isIns,
      has24x7LiveSupport: hasSupport,
      noHiddenCharges: noHidden,
      isRegistered: isReg,
      hasExpertStaff: hasStaff,
      isPickupAvailable: isPickup,
      availableCarTypes: availCarTypes,
      carWhyChoose: carWhy,
      carDeliveryAvailable: carDelivery,
      availableBikeTypes: availBikeTypes,
      bikeWhyChoose: bikeWhy,
      bikeDeliveryAvailable: bikeDelivery,
      availableVehicleTypes: availVehTypes,
      whyChoose: genWhy,
      deliveryAvailable: genDelivery,
      taxiVehicles: effectiveTaxiVehicles,
      popularVehicles: effectivePopularVehicles,
      ambulanceTypes: ambTypes.isNotEmpty
          ? ambTypes
          : (sameCategoryFallback?.ambulanceTypes ?? const []),
      servicesOffered: ambServices.isNotEmpty
          ? ambServices
          : (sameCategoryFallback?.servicesOffered ?? const []),
      is24x7Available: is24x7 || (sameCategoryFallback?.is24x7Available ?? false),
      serviceRadius: servRadius ?? sameCategoryFallback?.serviceRadius,
      rawServiceData: serviceData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (branchId != null) 'branch_id': branchId,
      'category_id': categoryId,
      'business_name': businessName,
      'owner_name': ownerName,
      'email': email,
      'address': address,
      if (serviceArea != null) 'service_area': serviceArea,
      'working_days': workingDays,
      'working_hours': workingHours,
      'contact_numbers': contactNumbersList,
      'whatsapp_numbers': whatsappNumbersList,
      'contact_number': contactNumber,
      'whatsapp_number': whatsappNumber,
      'is_24x7_available': is24x7Available,
      'service_data': serviceData,
      if (customersServed != null) 'customers_served': customersServed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}

/// Staff availability per category
class OnboardingStaffAvailabilityModel {
  final String categoryId;
  final String categoryTitle;
  final String primaryRole;
  final String secondaryRole;
  final int primaryCount;
  final int secondaryCount;
  final bool is24x7Available;
  final Map<String, int> branchStaffAllocation;
  final List<Map<String, dynamic>> assignedStaff;

  const OnboardingStaffAvailabilityModel({
    required this.categoryId,
    required this.categoryTitle,
    this.primaryRole = '',
    this.secondaryRole = '',
    this.primaryCount = 0,
    this.secondaryCount = 0,
    this.is24x7Available = false,
    this.branchStaffAllocation = const {},
    this.assignedStaff = const [],
  });

  factory OnboardingStaffAvailabilityModel.fromJson(String catKey, Map<String, dynamic> json) {
    final catId = json['category_id']?.toString() ?? catKey;
    final catTitle = json['category_title']?.toString() ?? catId;

    final Map<String, int> allocation = {};
    if (json['branch_staff_allocation'] is Map<String, dynamic>) {
      (json['branch_staff_allocation'] as Map<String, dynamic>).forEach((k, v) {
        if (v is num) {
          allocation[k] = v.toInt();
        } else if (v != null) {
          allocation[k] = int.tryParse(v.toString()) ?? 0;
        }
      });
    }

    final List<Map<String, dynamic>> staffList = [];
    if (json['assigned_staff'] is List) {
      for (final s in json['assigned_staff'] as List) {
        if (s is Map<String, dynamic>) {
          staffList.add(s);
        }
      }
    }

    return OnboardingStaffAvailabilityModel(
      categoryId: catId,
      categoryTitle: catTitle,
      primaryRole: json['primary_role']?.toString() ?? '',
      secondaryRole: json['secondary_role']?.toString() ?? '',
      primaryCount: json['primary_count'] is num
          ? (json['primary_count'] as num).toInt()
          : (int.tryParse(json['primary_count']?.toString() ?? '') ?? 0),
      secondaryCount: json['secondary_count'] is num
          ? (json['secondary_count'] as num).toInt()
          : (int.tryParse(json['secondary_count']?.toString() ?? '') ?? 0),
      is24x7Available: json['is_24x7_available'] == true ||
          json['is_24x7_available'] == 1 ||
          json['is_24x7_available'] == '1',
      branchStaffAllocation: allocation,
      assignedStaff: staffList,
    );
  }

  /// Converts to app's [ServiceStaffModel]
  ServiceStaffModel toServiceStaffModel() {
    return ServiceStaffModel(
      categoryId: categoryId,
      categoryTitle: categoryTitle,
      primaryRole: primaryRole,
      secondaryRole: secondaryRole,
      primaryCount: primaryCount,
      secondaryCount: secondaryCount,
      is24x7Available: is24x7Available,
      branchStaffAllocation: branchStaffAllocation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_title': categoryTitle,
      'primary_role': primaryRole,
      'secondary_role': secondaryRole,
      'primary_count': primaryCount,
      'secondary_count': secondaryCount,
      'is_24x7_available': is24x7Available,
      'branch_staff_allocation': branchStaffAllocation,
      'assigned_staff': assignedStaff,
    };
  }
}

/// Document representation from GET /api/onboarding/complete
class OnboardingDocumentModel {
  final int? id;
  final int? providerId;
  final String? branchId;
  final String documentType;
  final String title;
  final String? documentNumber;
  final String? expiryDate;
  final String filePath;
  final String? fileUrl;
  final String? originalFilename;
  final String status;
  final String? rejectionReason;
  final String? createdAt;
  final String? updatedAt;

  const OnboardingDocumentModel({
    this.id,
    this.providerId,
    this.branchId,
    required this.documentType,
    required this.title,
    this.documentNumber,
    this.expiryDate,
    required this.filePath,
    this.fileUrl,
    this.originalFilename,
    this.status = 'PENDING',
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
  });

  factory OnboardingDocumentModel.fromJson(Map<String, dynamic> json) {
    return OnboardingDocumentModel(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? ''),
      providerId: json['provider_id'] is num ? (json['provider_id'] as num).toInt() : int.tryParse(json['provider_id']?.toString() ?? ''),
      branchId: json['branch_id']?.toString(),
      documentType: json['document_type']?.toString() ?? '',
      title: json['title']?.toString() ?? (json['document_type']?.toString() ?? 'Document'),
      documentNumber: json['document_number']?.toString(),
      expiryDate: json['expiry_date']?.toString(),
      filePath: json['file_path']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? json['url']?.toString(),
      originalFilename: json['original_filename']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (branchId != null) 'branch_id': branchId,
      'document_type': documentType,
      'title': title,
      if (documentNumber != null) 'document_number': documentNumber,
      if (expiryDate != null) 'expiry_date': expiryDate,
      'file_path': filePath,
      if (fileUrl != null) 'file_url': fileUrl,
      if (originalFilename != null) 'original_filename': originalFilename,
      'status': status,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}
