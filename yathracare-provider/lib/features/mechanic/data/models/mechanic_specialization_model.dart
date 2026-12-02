class MechanicSpecializationModel {
  const MechanicSpecializationModel({
    this.primarySpecializations = const {'Car Mechanic', 'Car AC Repair'},
    this.vehicleCategories = const {
      'Four Wheeler / Car',
      'Two Wheeler / Bike',
      'Three Wheeler / Auto',
      'Commercial Vehicle',
    },
    this.vehicleTypes = const {'SUV', 'Sedan', 'Trucks', 'EV / Electric'},
    this.yearsOfExperience = '5-10 Yrs',
    this.availability = 'Full Time',
    this.brandsExperienced = const {'Maruti Suzuki', 'Hyundai'},
    this.serviceTypes = const {'Workshop Service', 'Doorstep Service'},
    this.workingDays = const {'Mon', 'Tue', 'Wed', 'Thur', 'Fri'},
    this.startTime = '09:00 AM',
    this.endTime = '09:00 PM',
    this.workingDistance = '15 Km',
    this.certifications = const {'ASE Certified', 'EV Certified'},
    this.jobsCompleted = 500,
  });

  final Set<String> primarySpecializations;
  final Set<String> vehicleCategories;
  final Set<String> vehicleTypes;
  final String yearsOfExperience;
  final String availability;
  final Set<String> brandsExperienced;
  final Set<String> serviceTypes;
  final Set<String> workingDays;
  final String startTime;
  final String endTime;
  final String workingDistance;
  final Set<String> certifications;
  final int? jobsCompleted;

  MechanicSpecializationModel copyWith({
    Set<String>? primarySpecializations,
    Set<String>? vehicleCategories,
    Set<String>? vehicleTypes,
    String? yearsOfExperience,
    String? availability,
    Set<String>? brandsExperienced,
    Set<String>? serviceTypes,
    Set<String>? workingDays,
    String? startTime,
    String? endTime,
    String? workingDistance,
    Set<String>? certifications,
    int? jobsCompleted,
  }) {
    return MechanicSpecializationModel(
      primarySpecializations:
          primarySpecializations ?? this.primarySpecializations,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      availability: availability ?? this.availability,
      brandsExperienced: brandsExperienced ?? this.brandsExperienced,
      serviceTypes: serviceTypes ?? this.serviceTypes,
      workingDays: workingDays ?? this.workingDays,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      workingDistance: workingDistance ?? this.workingDistance,
      certifications: certifications ?? this.certifications,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
    );
  }

  factory MechanicSpecializationModel.fromJson(Map<String, dynamic> json) {
    return MechanicSpecializationModel(
      primarySpecializations:
          (json['primary_specializations'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toSet() ??
              const {'Car Mechanic', 'Car AC Repair'},
      vehicleCategories: (json['vehicle_categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {
            'Four Wheeler / Car',
            'Two Wheeler / Bike',
            'Three Wheeler / Auto',
            'Commercial Vehicle',
          },
      vehicleTypes: (json['vehicle_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {'SUV', 'Sedan', 'Trucks', 'EV / Electric'},
      yearsOfExperience: json['years_of_experience'] as String? ?? '5-10 Yrs',
      availability: json['availability'] as String? ?? 'Full Time',
      brandsExperienced: (json['brands_experienced'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {'Maruti Suzuki', 'Hyundai'},
      serviceTypes: (json['service_types'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {'Workshop Service', 'Doorstep Service'},
      workingDays: (json['working_days'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {'Mon', 'Tue', 'Wed', 'Thur', 'Fri'},
      startTime: json['start_time'] as String? ?? '09:00 AM',
      endTime: json['end_time'] as String? ?? '09:00 PM',
      workingDistance: json['working_distance'] as String? ?? '15 Km',
      certifications: (json['certifications'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {'ASE Certified', 'EV Certified'},
      jobsCompleted: json['jobs_completed'] is num
          ? (json['jobs_completed'] as num).toInt()
          : (int.tryParse(json['jobs_completed']?.toString() ?? '') ?? 500),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primary_specializations': primarySpecializations.toList(),
      'vehicle_categories': vehicleCategories.toList(),
      'vehicle_types': vehicleTypes.toList(),
      'years_of_experience': yearsOfExperience,
      'availability': availability,
      'jobs_completed': jobsCompleted ?? 0,
      'brands_experienced': brandsExperienced.toList(),
      'service_types': serviceTypes.toList(),
      'working_days': workingDays.toList(),
      'start_time': startTime,
      'end_time': endTime,
      'working_distance': workingDistance,
      'certifications': certifications.toList(),
    };
  }
}

/// Represents the data payload inside data field from POST /api/mechanic/specialization
class MechanicSpecializationData {
  final dynamic mechanicId;
  final MechanicSpecializationModel? specializationData;

  const MechanicSpecializationData({
    this.mechanicId,
    this.specializationData,
  });

  factory MechanicSpecializationData.fromJson(Map<String, dynamic> json) {
    MechanicSpecializationModel? spec;
    if (json['specialization_data'] is Map<String, dynamic>) {
      spec = MechanicSpecializationModel.fromJson(
          json['specialization_data'] as Map<String, dynamic>);
    } else if (json['primary_specializations'] != null) {
      spec = MechanicSpecializationModel.fromJson(json);
    }

    return MechanicSpecializationData(
      mechanicId: json['mechanic_id'] ?? json['id'],
      specializationData: spec,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mechanic_id': mechanicId,
      'specialization_data': specializationData?.toJson(),
    };
  }
}

/// Standard response wrapper for POST /api/mechanic/specialization
class MechanicSpecializationResponse {
  final bool success;
  final String message;
  final MechanicSpecializationData? data;
  final Map<String, dynamic>? errors;

  const MechanicSpecializationResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory MechanicSpecializationResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : null;

    return MechanicSpecializationResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: dataMap != null
          ? MechanicSpecializationData.fromJson(dataMap)
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
