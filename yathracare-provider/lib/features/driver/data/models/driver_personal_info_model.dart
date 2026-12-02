class DriverPersonalInfoModel {
  const DriverPersonalInfoModel({
    this.id,
    this.userId,
    this.profileImagePath = 'assets/images/driver.png',
    this.fullName = 'Arun Kumar',
    this.mobileNumber = '9887534574',
    this.emailAddress = 'arunkumar@gmail.com',
    this.gender = 'Male',
    this.address = '123, MG Road, Kochi, Kerala-682016',
    this.idNumber = '1234 5678 9012',
    this.yearsOfExperience = '5-10 years',
    this.availability = 'Full time',
    this.languages = const ['English', 'Malayalam'],
    this.brandsExperienced = const ['Maruti Suzuki', 'Hyundai'],
    this.aboutMe =
        'I am a professional car driver with 5+ years of experience in driving all types of vehicles. I ensure safe driving and customer satisfaction.',
    this.age = '28',
    this.servicesOffered = const [
      'Local Rides',
      'Outstation',
      'Airport Drop',
      'Cooperate Rides'
    ],
    this.safeAndTrusted = true,
    this.onTimeService = true,
    this.cleanAndHygiene = true,
    this.vehicleCategories = const ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
    this.latitude,
    this.longitude,
    this.isOnline = false,
    this.status,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final dynamic id;
  final dynamic userId;
  final String? profileImagePath;
  final String fullName;
  final String mobileNumber;
  final String emailAddress;
  final String age;
  final String gender;
  final String address;
  final String idNumber;
  final String yearsOfExperience;
  final String availability;
  final List<String> languages;
  final List<String> brandsExperienced;
  final List<String> servicesOffered;
  final bool safeAndTrusted;
  final bool onTimeService;
  final bool cleanAndHygiene;
  final List<String> vehicleCategories;
  final String aboutMe;
  final double? latitude;
  final double? longitude;
  final bool isOnline;
  final String? status;
  final String? rejectionReason;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  DriverPersonalInfoModel copyWith({
    dynamic id,
    dynamic userId,
    String? profileImagePath,
    String? fullName,
    String? mobileNumber,
    String? emailAddress,
    String? age,
    String? gender,
    String? address,
    String? idNumber,
    String? yearsOfExperience,
    String? availability,
    List<String>? languages,
    List<String>? brandsExperienced,
    List<String>? servicesOffered,
    bool? safeAndTrusted,
    bool? onTimeService,
    bool? cleanAndHygiene,
    List<String>? vehicleCategories,
    String? aboutMe,
    double? latitude,
    double? longitude,
    bool? isOnline,
    String? status,
    String? rejectionReason,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return DriverPersonalInfoModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      idNumber: idNumber ?? this.idNumber,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      availability: availability ?? this.availability,
      languages: languages ?? this.languages,
      brandsExperienced: brandsExperienced ?? this.brandsExperienced,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      safeAndTrusted: safeAndTrusted ?? this.safeAndTrusted,
      onTimeService: onTimeService ?? this.onTimeService,
      cleanAndHygiene: cleanAndHygiene ?? this.cleanAndHygiene,
      vehicleCategories: vehicleCategories ?? this.vehicleCategories,
      aboutMe: aboutMe ?? this.aboutMe,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory DriverPersonalInfoModel.fromJson(
    Map<String, dynamic> json, {
    DriverPersonalInfoModel? fallback,
  }) {
    return DriverPersonalInfoModel(
      id: json['id'],
      userId: json['user_id'],
      profileImagePath: json['profile_image_path'] as String? ??
          fallback?.profileImagePath ??
          'assets/images/driver.png',
      fullName:
          json['full_name'] as String? ?? fallback?.fullName ?? 'Arun Kumar',
      mobileNumber: json['mobile_number'] as String? ??
          fallback?.mobileNumber ??
          '9887534574',
      emailAddress: json['email_address'] as String? ??
          fallback?.emailAddress ??
          'arunkumar@gmail.com',
      age: json['age']?.toString() ?? fallback?.age ?? '28',
      gender: json['gender'] as String? ?? fallback?.gender ?? 'Male',
      address: json['address'] as String? ?? fallback?.address ?? '',
      idNumber: json['id_number'] as String? ?? fallback?.idNumber ?? '',
      yearsOfExperience: json['years_of_experience'] as String? ??
          fallback?.yearsOfExperience ??
          '5-10 years',
      availability: json['availability'] as String? ??
          fallback?.availability ??
          'Full time',
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          fallback?.languages ??
          const ['English', 'Malayalam'],
      brandsExperienced: (json['brands_experienced'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          fallback?.brandsExperienced ??
          const ['Maruti Suzuki', 'Hyundai'],
      servicesOffered: (json['services_offered'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          fallback?.servicesOffered ??
          const [
            'Local Rides',
            'Outstation',
            'Airport Drop',
            'Cooperate Rides'
          ],
      safeAndTrusted:
          json['safe_and_trusted'] as bool? ?? fallback?.safeAndTrusted ?? true,
      onTimeService:
          json['on_time_service'] as bool? ?? fallback?.onTimeService ?? true,
      cleanAndHygiene: json['clean_and_hygiene'] as bool? ??
          fallback?.cleanAndHygiene ??
          true,
      vehicleCategories: (json['vehicle_categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          fallback?.vehicleCategories ??
          const ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
      aboutMe: json['about_me'] as String? ?? fallback?.aboutMe ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? fallback?.latitude,
      longitude: (json['longitude'] as num?)?.toDouble() ?? fallback?.longitude,
      isOnline: json['is_online'] as bool? ?? fallback?.isOnline ?? false,
      status: json['status']?.toString() ?? fallback?.status,
      rejectionReason:
          json['rejection_reason']?.toString() ?? fallback?.rejectionReason,
      createdAt: json['created_at']?.toString() ?? fallback?.createdAt,
      updatedAt: json['updated_at']?.toString() ?? fallback?.updatedAt,
      deletedAt: json['deleted_at']?.toString() ?? fallback?.deletedAt,
    );
  }

  /// Serializes into the JSON body expected by POST /api/driver/profile
  Map<String, dynamic> toJson() {
    // If profileImagePath is a local asset or local filesystem path, send server-relative default
    final effectiveImagePath = (profileImagePath != null &&
            !profileImagePath!.startsWith('assets/') &&
            !profileImagePath!.startsWith('/'))
        ? profileImagePath!
        : 'uploads/drivers/profile_101.jpg';

    return {
      'full_name': fullName,
      'mobile_number': mobileNumber,
      'email_address': emailAddress,
      'age': age,
      'gender': gender,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'id_number': idNumber,
      'years_of_experience': yearsOfExperience,
      'availability': availability,
      'languages': languages,
      'brands_experienced': brandsExperienced,
      'vehicle_categories': vehicleCategories,
      'services_offered': servicesOffered,
      'safe_and_trusted': safeAndTrusted,
      'on_time_service': onTimeService,
      'clean_and_hygiene': cleanAndHygiene,
      'about_me': aboutMe,
      'profile_image_path': effectiveImagePath,
    };
  }
}

/// Standard response wrapper for POST /api/driver/profile
class DriverProfileResponse {
  final bool success;
  final String message;
  final DriverPersonalInfoModel? data;
  final Map<String, dynamic>? errors;

  const DriverProfileResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory DriverProfileResponse.fromJson(
    Map<String, dynamic> json, {
    DriverPersonalInfoModel? fallback,
  }) {
    return DriverProfileResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? DriverPersonalInfoModel.fromJson(
              json['data'] as Map<String, dynamic>,
              fallback: fallback,
            )
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
