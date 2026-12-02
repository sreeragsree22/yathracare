import 'package:yathra_care/core/utils/image_url_normalizer.dart';

class EmergencyContactModel {
  final String fullName;
  final String relationship;
  final String phone;

  const EmergencyContactModel({
    required this.fullName,
    required this.relationship,
    required this.phone,
  });

  EmergencyContactModel copyWith({
    String? fullName,
    String? relationship,
    String? phone,
  }) {
    return EmergencyContactModel(
      fullName: fullName ?? this.fullName,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
    );
  }

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      fullName: json['name']?.toString() ?? json['full_name']?.toString() ?? '',
      relationship: json['relationship']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': fullName,
    'relationship': relationship,
    'phone': phone,
  };
}

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String dob;
  final String gender;
  final String phone;
  final String? profileImageUrl;
  final String? createdAt;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final EmergencyContactModel emergencyContact;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.dob = '',
    this.gender = '',
    required this.phone,
    this.profileImageUrl,
    this.createdAt,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
    this.emergencyContact = const EmergencyContactModel(
      fullName: '',
      relationship: '',
      phone: '',
    ),
  });

  String get name => fullName;
  String get mobile => phone;
  String? get avatarUrl => normalizeImageUrl(profileImageUrl);

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? dob,
    String? gender,
    String? phone,
    String? profileImageUrl,
    String? createdAt,
    bool? isPhoneVerified,
    bool? isEmailVerified,
    EmergencyContactModel? emergencyContact,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      emergencyContact: emergencyContact ?? this.emergencyContact,
    );
  }

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackName,
    String? fallbackPhone,
    String? fallbackDob,
    String? fallbackGender,
  }) {
    final rawId = json['id']?.toString() ?? '';
    String name = json['name']?.toString() ?? json['full_name']?.toString() ?? '';
    if ((name.trim().isEmpty || name.trim() == 'Provider User') &&
        fallbackName != null &&
        fallbackName.trim().isNotEmpty) {
      name = fallbackName.trim();
    }
    final email = json['email']?.toString() ?? '';
    String phone = json['mobile']?.toString() ?? json['phone']?.toString() ?? '';
    if (phone.trim().isEmpty && fallbackPhone != null && fallbackPhone.trim().isNotEmpty) {
      phone = fallbackPhone.trim();
    }
    String dob = json['dob']?.toString() ?? json['date_of_birth']?.toString() ?? '';
    if (dob.trim().isEmpty && fallbackDob != null && fallbackDob.trim().isNotEmpty) {
      dob = fallbackDob.trim();
    }
    String gender = json['gender']?.toString() ?? '';
    if (gender.trim().isEmpty && fallbackGender != null && fallbackGender.trim().isNotEmpty) {
      gender = fallbackGender.trim();
    }
    final avatar = json['avatar_url']?.toString() ?? json['avatar']?.toString() ?? json['profile_image_url']?.toString();
    final normalizedAvatar = normalizeImageUrl(avatar);
    final createdAt = json['created_at']?.toString();
    final isPhoneVerified = json['is_phone_verified'] == true || json['is_phone_verified'] == 1;
    final isEmailVerified = json['is_email_verified'] == true || json['is_email_verified'] == 1;

    EmergencyContactModel emergency;
    if (json['emergency_contact'] is Map<String, dynamic>) {
      emergency = EmergencyContactModel.fromJson(json['emergency_contact'] as Map<String, dynamic>);
    } else {
      emergency = const EmergencyContactModel(
        fullName: '',
        relationship: '',
        phone: '',
      );
    }

    return UserModel(
      id: rawId,
      fullName: name,
      email: email,
      dob: dob,
      gender: gender,
      phone: phone,
      profileImageUrl: normalizedAvatar,
      createdAt: createdAt,
      isPhoneVerified: isPhoneVerified,
      isEmailVerified: isEmailVerified,
      emergencyContact: emergency,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': fullName,
    'email': email,
    'mobile': phone,
    'avatar_url': profileImageUrl,
    'created_at': createdAt,
    'is_phone_verified': isPhoneVerified,
    'is_email_verified': isEmailVerified,
  };
}
