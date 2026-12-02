import 'mechanic_specialization_model.dart';

class MechanicPersonalInfoModel {
  const MechanicPersonalInfoModel({
    this.id,
    this.profileImagePath = 'assets/images/mechnanic.png',
    this.fullName = 'Arun Kumar',
    this.mobileNumber = '1234',
    this.contactNumber = '1234',
    this.whatsappNumber = '1234',
    this.workAreaName = 'Kochi, Kerala',
    this.emailAddress = 'arunkumar@gmail.com',
    this.gender = 'Male',
    this.address = '123, MG Road, Kochi, Kerala- 682016',
    this.idType = 'Aadhar Card',
    this.idNumber = '1234 5678 9012',
    this.languages = const ['English', 'Malayalam'],
    this.ownsVehicle = true,
    this.aboutMe =
        'I am a professional car mechanic with 5+ years of experience in repairing and servicing all types of vehicles. I ensure quality work and customer satisfaction.',
    this.latitude,
    this.longitude,
    this.isOnline = false,
    this.status,
  });

  final dynamic id;
  final String? profileImagePath;
  final String fullName;
  final String mobileNumber;
  final String contactNumber;
  final String whatsappNumber;
  final String workAreaName;
  final String emailAddress;
  final String gender;
  final String address;
  final String idType;
  final String idNumber;
  final List<String> languages;
  final bool ownsVehicle;
  final String aboutMe;
  final double? latitude;
  final double? longitude;
  final bool isOnline;
  final String? status;

  MechanicPersonalInfoModel copyWith({
    dynamic id,
    String? profileImagePath,
    String? fullName,
    String? mobileNumber,
    String? contactNumber,
    String? whatsappNumber,
    String? workAreaName,
    String? emailAddress,
    String? gender,
    String? address,
    String? idType,
    String? idNumber,
    List<String>? languages,
    bool? ownsVehicle,
    String? aboutMe,
    double? latitude,
    double? longitude,
    bool? isOnline,
    String? status,
  }) {
    return MechanicPersonalInfoModel(
      id: id ?? this.id,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      contactNumber: contactNumber ?? this.contactNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      workAreaName: workAreaName ?? this.workAreaName,
      emailAddress: emailAddress ?? this.emailAddress,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      languages: languages ?? this.languages,
      ownsVehicle: ownsVehicle ?? this.ownsVehicle,
      aboutMe: aboutMe ?? this.aboutMe,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
    );
  }

  factory MechanicPersonalInfoModel.fromJson(
    Map<String, dynamic> json, {
    MechanicPersonalInfoModel? fallback,
  }) {
    final mob = json['mobile_number'] as String? ?? fallback?.mobileNumber ?? '';
    final contact = json['contact_number'] as String? ??
        (mob.isNotEmpty ? mob : (fallback?.contactNumber ?? '1234'));
    final whatsapp = json['whatsapp_number'] as String? ??
        (contact.isNotEmpty ? contact : (fallback?.whatsappNumber ?? '1234'));

    return MechanicPersonalInfoModel(
      id: json['id'] ?? fallback?.id,
      profileImagePath: json['profile_image_path'] as String? ??
          fallback?.profileImagePath ??
          'assets/images/mechnanic.png',
      fullName: json['full_name'] as String? ??
          fallback?.fullName ??
          'Arun Kumar',
      mobileNumber: mob,
      contactNumber: contact,
      whatsappNumber: whatsapp,
      workAreaName: json['work_area_name'] as String? ??
          fallback?.workAreaName ??
          'Kochi, Kerala',
      emailAddress: json['email_address'] as String? ??
          fallback?.emailAddress ??
          'arunkumar@gmail.com',
      gender: json['gender'] as String? ?? fallback?.gender ?? 'Male',
      address: json['address'] as String? ?? fallback?.address ?? '',
      idType: json['id_type'] as String? ?? fallback?.idType ?? 'Aadhar Card',
      idNumber: json['id_number'] as String? ?? fallback?.idNumber ?? '',
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          fallback?.languages ??
          const ['English', 'Malayalam'],
      ownsVehicle: json['owns_vehicle'] as bool? ??
          fallback?.ownsVehicle ??
          true,
      aboutMe: json['about_me'] as String? ?? fallback?.aboutMe ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? fallback?.latitude,
      longitude: (json['longitude'] as num?)?.toDouble() ?? fallback?.longitude,
      isOnline: json['is_online'] as bool? ?? fallback?.isOnline ?? false,
      status: json['status'] as String? ?? fallback?.status,
    );
  }

  /// Serializes into the JSON body expected by POST /api/mechanic/profile
  Map<String, dynamic> toJson() {
    final effectiveImagePath = (profileImagePath != null &&
            !profileImagePath!.startsWith('assets/') &&
            !profileImagePath!.startsWith('/') &&
            !profileImagePath!.contains('\\') &&
            !profileImagePath!.startsWith('file:'))
        ? profileImagePath!
        : 'uploads/mechanics/profile_101.jpg';

    return {
      'full_name': fullName,
      'contact_number': contactNumber.isNotEmpty ? contactNumber : mobileNumber,
      'whatsapp_number':
          whatsappNumber.isNotEmpty ? whatsappNumber : contactNumber,
      'work_area_name': workAreaName,
      'email_address': emailAddress,
      'gender': gender,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'id_type': idType,
      'id_number': idNumber,
      'languages': languages,
      'owns_vehicle': ownsVehicle,
      'about_me': aboutMe,
      'profile_image_path': effectiveImagePath,
    };
  }
}

/// Data payload returned inside data field from POST /api/mechanic/profile
class MechanicProfileData {
  final dynamic id;
  final String? fullName;
  final String? workAreaName;
  final bool isOnline;
  final String? status;

  const MechanicProfileData({
    this.id,
    this.fullName,
    this.workAreaName,
    this.isOnline = false,
    this.status,
  });

  factory MechanicProfileData.fromJson(Map<String, dynamic> json) {
    return MechanicProfileData(
      id: json['id'],
      fullName: json['full_name'] as String?,
      workAreaName: json['work_area_name'] as String?,
      isOnline: json['is_online'] as bool? ?? false,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'work_area_name': workAreaName,
      'is_online': isOnline,
      'status': status,
    };
  }
}

/// Standard response wrapper for POST /api/mechanic/profile
class MechanicProfileResponse {
  final bool success;
  final String message;
  final MechanicProfileData? data;
  final MechanicPersonalInfoModel? profileModel;
  final MechanicSpecializationModel? specializationData;
  final Map<String, dynamic>? errors;

  const MechanicProfileResponse({
    required this.success,
    required this.message,
    this.data,
    this.profileModel,
    this.specializationData,
    this.errors,
  });

  factory MechanicProfileResponse.fromJson(
    Map<String, dynamic> json, {
    MechanicPersonalInfoModel? fallback,
  }) {
    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : null;
    final specRaw = dataMap?['specialization_data'];
    final specModel = specRaw is Map<String, dynamic>
        ? MechanicSpecializationModel.fromJson(specRaw)
        : null;

    return MechanicProfileResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: dataMap != null ? MechanicProfileData.fromJson(dataMap) : null,
      profileModel: dataMap != null
          ? MechanicPersonalInfoModel.fromJson(dataMap, fallback: fallback)
          : null,
      specializationData: specModel,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
