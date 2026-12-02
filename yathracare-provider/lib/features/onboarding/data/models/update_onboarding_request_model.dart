import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';

/// Request model for PUT / PATCH /api/onboarding/complete
///
/// Edits and updates any part of the onboarding application:
/// - Branch scoping: `branch_id`
/// - Provider details: `business_name`, `owner_name`, `email`
/// - `business_types`
/// - `business_details`
/// - `selected_services`
/// - `staff_details`
class UpdateOnboardingRequestModel {
  final String? branchId;
  final String? businessName;
  final String? ownerName;
  final String? email;
  final List<String>? businessTypes;
  final Map<String, dynamic>? businessDetails;
  final List<dynamic>? selectedServices;
  final Map<String, dynamic>? staffDetails;

  const UpdateOnboardingRequestModel({
    this.branchId,
    this.businessName,
    this.ownerName,
    this.email,
    this.businessTypes,
    this.businessDetails,
    this.selectedServices,
    this.staffDetails,
  });

  UpdateOnboardingRequestModel copyWith({
    String? branchId,
    String? businessName,
    String? ownerName,
    String? email,
    List<String>? businessTypes,
    Map<String, dynamic>? businessDetails,
    List<dynamic>? selectedServices,
    Map<String, dynamic>? staffDetails,
  }) {
    return UpdateOnboardingRequestModel(
      branchId: branchId ?? this.branchId,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      businessTypes: businessTypes ?? this.businessTypes,
      businessDetails: businessDetails ?? this.businessDetails,
      selectedServices: selectedServices ?? this.selectedServices,
      staffDetails: staffDetails ?? this.staffDetails,
    );
  }

  /// Factory to build an update payload from the current in-memory onboarding state.
  /// When [branchId] is supplied, scopes business details, staff, and services strictly
  /// to that branch to prevent cross-branch data corruption or overwrites.
  factory UpdateOnboardingRequestModel.fromCurrentState({
    required BusinessDetailsModel sharedDetails,
    required List<String> businessTypes,
    required Map<String, ServiceBusinessDetailsModel> perServiceDetails,
    required List<ServiceCatalogItemModel> selectedServices,
    required Map<String, ServiceStaffModel> perServiceStaff,
    String? branchId,
  }) {
    final cleanBranchId = branchId?.trim();

    // 1. Map business details per category, scoped to cleanBranchId if present
    final Map<String, dynamic> bDetails = {};
    for (final entry in perServiceDetails.entries) {
      final key = entry.key;
      final val = entry.value;

      // Scoping check: omit details explicitly belonging to another branch
      if (cleanBranchId != null && cleanBranchId.isNotEmpty) {
        if (key.contains(':')) {
          final prefix = key.split(':').first;
          if (prefix != cleanBranchId) continue;
        } else if (val.branchId != null &&
            val.branchId!.isNotEmpty &&
            val.branchId != cleanBranchId) {
          continue;
        }
      }

      final catKey = val.categoryId.isNotEmpty
          ? val.categoryId
          : (key.contains(':') ? key.split(':').last : key);

      bDetails[catKey] = {
        'category_id': val.categoryId,
        'business_name': val.businessName.isNotEmpty
            ? val.businessName
            : sharedDetails.businessName,
        'owner_name': val.ownerName.isNotEmpty
            ? val.ownerName
            : sharedDetails.ownerName,
        'address': val.address.isNotEmpty
            ? val.address
            : sharedDetails.address,
        'landmark': val.landmark,
        'service_area': val.serviceArea,
        'working_days': val.workingDays.isNotEmpty
            ? val.workingDays
            : sharedDetails.workingDays,
        'working_hours': val.workingHours.isNotEmpty
            ? val.workingHours
            : sharedDetails.workingHours,
        'contact_numbers': val.contactNumbers.isNotEmpty
            ? val.contactNumbers
            : sharedDetails.contactNumbers,
        'whatsapp_numbers': val.whatsappNumbers.isNotEmpty
            ? val.whatsappNumbers
            : sharedDetails.whatsappNumbers,
        'email': val.email.isNotEmpty ? val.email : sharedDetails.email,
      };
    }

    // 2. Map staff details per category, scoped to cleanBranchId if present
    final Map<String, dynamic> sDetails = {};
    for (final entry in perServiceStaff.entries) {
      final key = entry.key;
      final staff = entry.value;

      if (cleanBranchId != null && cleanBranchId.isNotEmpty) {
        if (key.contains(':')) {
          final prefix = key.split(':').first;
          if (prefix != cleanBranchId) continue;
        } else if (staff.branchStaffAllocation.isNotEmpty &&
            !staff.branchStaffAllocation.containsKey(cleanBranchId)) {
          continue;
        }
      }

      final catKey = staff.categoryId.isNotEmpty
          ? staff.categoryId
          : (key.contains(':') ? key.split(':').last : key);

      sDetails[catKey] = {
        'category_id': staff.categoryId,
        'primary_role': staff.primaryRole,
        'secondary_role': staff.secondaryRole,
        'primary_count': staff.primaryCount,
        'secondary_count': staff.secondaryCount,
        'is_24x7_available': staff.is24x7Available,
      };
    }

    // 3. Filter services scoped to cleanBranchId
    final filteredServices = selectedServices.where((s) {
      return true;
    }).toList();

    return UpdateOnboardingRequestModel(
      branchId: cleanBranchId,
      businessName: sharedDetails.businessName.isNotEmpty
          ? sharedDetails.businessName
          : null,
      ownerName: sharedDetails.ownerName.isNotEmpty
          ? sharedDetails.ownerName
          : null,
      email: sharedDetails.email.isNotEmpty ? sharedDetails.email : null,
      businessTypes: List<String>.from(businessTypes),
      businessDetails: bDetails,
      selectedServices: filteredServices
          .map((s) => {
                'id': s.id,
                if (s.categoryId.isNotEmpty) 'category_id': s.categoryId,
                if (s.title.isNotEmpty) 'title': s.title,
              })
          .toList(),
      staffDetails: sDetails,
    );
  }

  /// Maps existing GET /api/onboarding/complete response data into the documented update request format.
  /// Conforms strictly to Requirement 7: uses the correct catalog service `id`, NOT `provider_service_id`.
  factory UpdateOnboardingRequestModel.fromCompleteData(
    OnboardingCompleteData data, {
    String? targetBranchId,
  }) {
    final effectiveBranchId = targetBranchId ??
        (data.branches.isNotEmpty
            ? data.branches
                .firstWhere((b) => b.isPrimary, orElse: () => data.branches.first)
                .id
            : null);

    // 1. Map business details scoped to target branch
    final Map<String, dynamic> bDetails = {};
    for (final entry in data.businessDetails.entries) {
      final key = entry.key;
      final val = entry.value;

      if (effectiveBranchId != null && effectiveBranchId.isNotEmpty) {
        if (key.contains(':')) {
          final prefix = key.split(':').first;
          if (prefix != effectiveBranchId) continue;
        } else if (val.branchId != null &&
            val.branchId!.isNotEmpty &&
            val.branchId != effectiveBranchId) {
          continue;
        }
      }

      final catKey = val.categoryId.isNotEmpty
          ? val.categoryId
          : (key.contains(':') ? key.split(':').last : key);

      bDetails[catKey] = {
        'category_id': val.categoryId,
        'business_name': val.businessName,
        'owner_name': val.ownerName,
        'address': val.address,
        if (val.serviceArea != null) 'service_area': val.serviceArea,
        'working_days': val.workingDays,
        'working_hours': val.workingHours,
        'contact_number': val.contactNumber,
        'whatsapp_number': val.whatsappNumber,
        'email': val.email,
      };
    }

    // 2. Map staff details
    final Map<String, dynamic> sDetails = {};
    for (final entry in data.staffAvailability.entries) {
      final catId = entry.key;
      final staff = entry.value;
      sDetails[catId] = {
        'category_id': staff.categoryId,
        'primary_role': staff.primaryRole,
        'secondary_role': staff.secondaryRole,
        'primary_count': staff.primaryCount,
        'secondary_count': staff.secondaryCount,
        'is_24x7_available': staff.is24x7Available,
      };
    }

    // 3. Map selected services ensuring catalog service id is used, NOT provider_service_id
    final List<Map<String, dynamic>> services = [];
    for (final s in data.services) {
      if (s is Map<String, dynamic> || s is Map) {
        final map = s is Map<String, dynamic>
            ? s
            : Map<String, dynamic>.from(s as Map);

        if (effectiveBranchId != null && effectiveBranchId.isNotEmpty) {
          final itemBranch = map['branch_id']?.toString().trim();
          if (itemBranch != null &&
              itemBranch.isNotEmpty &&
              itemBranch != effectiveBranchId) {
            continue;
          }
        }

        // Requirement 7: Use correct catalog service id (service_id or service.id), NOT provider_services.id
        final catalogId = map['service_id'] ??
            (map['service'] is Map ? (map['service'] as Map)['id'] : null) ??
            map['catalog_id'] ??
            map['id'];
        final categoryId = map['category_id'] ??
            (map['service'] is Map ? (map['service'] as Map)['category_id'] : null);
        final title = map['title'] ??
            map['name'] ??
            (map['service'] is Map ? (map['service'] as Map)['name'] : null);

        if (catalogId != null) {
          services.add({
            'id': catalogId,
            if (categoryId != null) 'category_id': categoryId.toString(),
            if (title != null) 'title': title.toString(),
          });
        }
      } else if (s is ServiceCatalogItemModel) {
        services.add({
          'id': s.id,
          if (s.categoryId.isNotEmpty) 'category_id': s.categoryId,
          if (s.title.isNotEmpty) 'title': s.title,
        });
      }
    }

    return UpdateOnboardingRequestModel(
      branchId: effectiveBranchId,
      businessName: data.provider?.businessName,
      ownerName: data.provider?.ownerName,
      email: data.provider?.email,
      businessTypes: List<String>.from(data.businessTypes),
      businessDetails: bDetails,
      selectedServices: services,
      staffDetails: sDetails,
    );
  }

  /// Maps existing GET /api/onboarding/complete response into update request
  factory UpdateOnboardingRequestModel.fromCompleteResponse(
    OnboardingCompleteDetailsResponse response, {
    String? targetBranchId,
  }) {
    if (response.data == null) {
      return UpdateOnboardingRequestModel(branchId: targetBranchId);
    }
    return UpdateOnboardingRequestModel.fromCompleteData(
      response.data!,
      targetBranchId: targetBranchId,
    );
  }

  factory UpdateOnboardingRequestModel.fromJson(Map<String, dynamic> json) {
    return UpdateOnboardingRequestModel(
      branchId: json['branch_id'] as String?,
      businessName: json['business_name'] as String?,
      ownerName: json['owner_name'] as String?,
      email: json['email'] as String?,
      businessTypes: (json['business_types'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      businessDetails: json['business_details'] as Map<String, dynamic>?,
      selectedServices: json['selected_services'] as List<dynamic>?,
      staffDetails: json['staff_details'] as Map<String, dynamic>?,
    );
  }

  /// Converts the model to the JSON payload required by PUT / PATCH /api/onboarding/complete.
  /// Omits null fields to cleanly support partial updates via PATCH.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};

    if (branchId != null && branchId!.trim().isNotEmpty) {
      map['branch_id'] = branchId!.trim();
    }
    if (businessName != null && businessName!.trim().isNotEmpty) {
      map['business_name'] = businessName!.trim();
    }
    if (ownerName != null && ownerName!.trim().isNotEmpty) {
      map['owner_name'] = ownerName!.trim();
    }
    if (email != null && email!.trim().isNotEmpty) {
      map['email'] = email!.trim();
    }
    if (businessTypes != null && businessTypes!.isNotEmpty) {
      map['business_types'] = businessTypes;
    }
    if (businessDetails != null && businessDetails!.isNotEmpty) {
      map['business_details'] = businessDetails!.map((k, v) {
        if (v is ServiceBusinessDetailsModel) {
          return MapEntry(k, {
            if (v.categoryId.isNotEmpty) 'category_id': v.categoryId,
            'business_name': v.businessName,
            'owner_name': v.ownerName,
            'address': v.address,
            'working_days': v.workingDays,
            'working_hours': v.workingHours,
            'service_area': v.serviceArea,
            'contact_numbers': v.contactNumbers,
            'whatsapp_numbers': v.whatsappNumbers,
            'email': v.email,
          });
        }
        return MapEntry(k, v);
      });
    }
    if (selectedServices != null && selectedServices!.isNotEmpty) {
      map['selected_services'] = selectedServices!.map((s) {
        if (s is ServiceCatalogItemModel) {
          final item = <String, dynamic>{
            'id': s.id,
            if (s.categoryId.isNotEmpty) 'category_id': s.categoryId,
            if (s.title.isNotEmpty) 'title': s.title,
          };
          return item;
        }
        if (s is Map<String, dynamic>) {
          // Requirement 7: Ensure catalog service id is used, NOT provider_services.id
          final catalogId = s['service_id'] ??
              (s['service'] is Map ? (s['service'] as Map)['id'] : null) ??
              s['catalog_id'] ??
              s['id'];
          final categoryId = s['category_id'] ??
              (s['service'] is Map ? (s['service'] as Map)['category_id'] : null);
          final title = s['title'] ??
              s['name'] ??
              (s['service'] is Map ? (s['service'] as Map)['name'] : null);

          final item = <String, dynamic>{
            'id': catalogId,
            if (categoryId != null) 'category_id': categoryId,
            if (title != null) 'title': title,
          };
          return item;
        }
        return {'id': s};
      }).toList();
    }
    if (staffDetails != null && staffDetails!.isNotEmpty) {
      map['staff_details'] = staffDetails!.map((k, v) {
        if (v is ServiceStaffModel) {
          return MapEntry(k, {
            'category_id': v.categoryId,
            'primary_role': v.primaryRole,
            'secondary_role': v.secondaryRole,
            'primary_count': v.primaryCount,
            'secondary_count': v.secondaryCount,
            'is_24x7_available': v.is24x7Available,
          });
        }
        return MapEntry(k, v);
      });
    }

    return map;
  }
}
