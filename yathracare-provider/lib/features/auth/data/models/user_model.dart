class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.phoneNumber,
    this.name = '',
    this.token = '',
    this.role = 'provider',
    this.isVerified = false,
  });

  final String id;
  final String phoneNumber;
  final String name;
  final String token;
  final String role;
  final bool isVerified;

  AuthUserModel copyWith({
    String? id,
    String? phoneNumber,
    String? name,
    String? token,
    String? role,
    bool? isVerified,
  }) {
    return AuthUserModel(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      token: token ?? this.token,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      name: json['name'] as String? ?? '',
      token: json['token'] as String? ?? '',
      role: json['role'] as String? ?? 'provider',
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'name': name,
      'token': token,
      'role': role,
      'is_verified': isVerified,
    };
  }
}

class ProviderDataModel {
  const ProviderDataModel({
    required this.id,
    required this.mobile,
    this.status = 'INCOMPLETE',
    this.businessType,
  });

  final int id;
  final String mobile;
  final String status;
  final String? businessType;

  ProviderDataModel copyWith({
    int? id,
    String? mobile,
    String? status,
    String? businessType,
  }) {
    return ProviderDataModel(
      id: id ?? this.id,
      mobile: mobile ?? this.mobile,
      status: status ?? this.status,
      businessType: businessType ?? this.businessType,
    );
  }

  factory ProviderDataModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else if (rawId is num) {
      parsedId = rawId.toInt();
    } else if (rawId is String) {
      parsedId = int.tryParse(rawId) ?? 0;
    } else {
      parsedId = 0;
    }

    return ProviderDataModel(
      id: parsedId,
      mobile:
          json['mobile']?.toString() ?? json['phone_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'INCOMPLETE',
      businessType: json['business_type']?.toString() ??
          json['type']?.toString() ??
          json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile': mobile,
      'status': status,
      if (businessType != null) 'business_type': businessType,
    };
  }
}
