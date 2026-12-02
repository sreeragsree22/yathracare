class StaffMemberItemModel {
  const StaffMemberItemModel({
    required this.id,
    required this.name,
    required this.role,
    this.phone = '',
    this.isAvailable = true,
    this.locationId,
    this.locationName,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final bool isAvailable;
  final String? locationId;
  final String? locationName;

  String get contact => phone;

  StaffMemberItemModel copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    bool? isAvailable,
    String? locationId,
    String? locationName,
  }) {
    return StaffMemberItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      isAvailable: isAvailable ?? this.isAvailable,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
    );
  }

  factory StaffMemberItemModel.fromJson(Map<String, dynamic> json) {
    return StaffMemberItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      phone: json['contact'] as String? ?? json['phone'] as String? ?? '',
      isAvailable: json['is_available'] as bool? ?? true,
      locationId: json['location_id'] as String?,
      locationName: json['location_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'contact': phone,
      'phone': phone,
      'is_available': isAvailable,
      'location_id': locationId,
      'location_name': locationName,
    };
  }

  Map<String, dynamic> toApiJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'contact': phone,
    };
  }
}

class ServiceStaffModel {
  const ServiceStaffModel({
    required this.categoryId,
    required this.categoryTitle,
    required this.primaryRole,
    required this.secondaryRole,
    this.primaryCount = 2,
    this.secondaryCount = 1,
    this.is24x7Available = true,
    this.assignedStaff = const [],
    this.branchStaffAllocation = const {},
  });

  final String categoryId;
  final String categoryTitle;
  final String primaryRole;
  final String secondaryRole;
  final int primaryCount;
  final int secondaryCount;
  final bool is24x7Available;
  final List<StaffMemberItemModel> assignedStaff;
  final Map<String, int> branchStaffAllocation;

  ServiceStaffModel copyWith({
    String? categoryId,
    String? categoryTitle,
    String? primaryRole,
    String? secondaryRole,
    int? primaryCount,
    int? secondaryCount,
    bool? is24x7Available,
    List<StaffMemberItemModel>? assignedStaff,
    Map<String, int>? branchStaffAllocation,
  }) {
    return ServiceStaffModel(
      categoryId: categoryId ?? this.categoryId,
      categoryTitle: categoryTitle ?? this.categoryTitle,
      primaryRole: primaryRole ?? this.primaryRole,
      secondaryRole: secondaryRole ?? this.secondaryRole,
      primaryCount: primaryCount ?? this.primaryCount,
      secondaryCount: secondaryCount ?? this.secondaryCount,
      is24x7Available: is24x7Available ?? this.is24x7Available,
      assignedStaff: assignedStaff ?? this.assignedStaff,
      branchStaffAllocation:
          branchStaffAllocation ?? this.branchStaffAllocation,
    );
  }

  factory ServiceStaffModel.fromJson(Map<String, dynamic> json) {
    return ServiceStaffModel(
      categoryId: json['category_id'] as String? ?? '',
      categoryTitle: json['category_title'] as String? ?? '',
      primaryRole: json['primary_role'] as String? ?? 'Staff',
      secondaryRole: json['secondary_role'] as String? ?? 'Supervisors',
      primaryCount: json['primary_count'] as int? ?? 2,
      secondaryCount: json['secondary_count'] as int? ?? 1,
      is24x7Available: json['is_24x7_available'] as bool? ?? true,
      assignedStaff: (json['assigned_staff'] as List<dynamic>?)
              ?.map((e) =>
                  StaffMemberItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      branchStaffAllocation:
          (json['branch_staff_allocation'] as Map<String, dynamic>?)
                  ?.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 1)) ??
              const {},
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
      'assigned_staff': assignedStaff.map((e) => e.toJson()).toList(),
      'branch_staff_allocation': branchStaffAllocation,
    };
  }

  Map<String, dynamic> toApiJson() {
    return {
      'category_id': categoryId,
      'category_title': categoryTitle,
      'primary_role': primaryRole,
      'secondary_role': secondaryRole,
      'primary_count': primaryCount,
      'secondary_count': secondaryCount,
      'is_24x7_available': is24x7Available,
      'assigned_staff': assignedStaff.map((e) => e.toApiJson()).toList(),
      'branch_staff_allocation': branchStaffAllocation,
    };
  }
}

/// Request model for submitting staff and availability (POST /api/onboarding/staff-availability).
class StaffAvailabilityRequestModel {
  final Map<String, ServiceStaffModel> staffAvailability;

  const StaffAvailabilityRequestModel({
    required this.staffAvailability,
  });

  Map<String, dynamic> toJson() {
    return {
      'staff_availability': staffAvailability.map(
        (key, value) => MapEntry(key, value.toApiJson()),
      ),
    };
  }

  factory StaffAvailabilityRequestModel.fromJson(Map<String, dynamic> json) {
    final rawStaff = json['staff_availability'];
    Map<String, ServiceStaffModel> staffMap = {};
    if (rawStaff is Map<String, dynamic>) {
      staffMap = rawStaff.map(
        (k, v) =>
            MapEntry(k, ServiceStaffModel.fromJson(v as Map<String, dynamic>)),
      );
    }
    return StaffAvailabilityRequestModel(staffAvailability: staffMap);
  }
}

/// Data wrapper for response from POST /api/onboarding/staff-availability.
class StaffAvailabilityData {
  final Map<String, dynamic> staffAvailability;

  const StaffAvailabilityData({
    this.staffAvailability = const {},
  });

  factory StaffAvailabilityData.fromJson(Map<String, dynamic> json) {
    final rawStaff = json['staff_availability'];
    Map<String, dynamic> parsedStaff = {};
    if (rawStaff is Map<String, dynamic>) {
      parsedStaff = rawStaff;
    } else if (rawStaff is Map) {
      parsedStaff = rawStaff.map((k, v) => MapEntry(k.toString(), v));
    }
    return StaffAvailabilityData(
      staffAvailability: parsedStaff,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff_availability': staffAvailability,
    };
  }
}

/// Response model for POST /api/onboarding/staff-availability.
class StaffAvailabilityResponse {
  final bool success;
  final String message;
  final StaffAvailabilityData? data;
  final Map<String, dynamic>? errors;

  const StaffAvailabilityResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory StaffAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return StaffAvailabilityResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? StaffAvailabilityData.fromJson(rawData)
          : null,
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
