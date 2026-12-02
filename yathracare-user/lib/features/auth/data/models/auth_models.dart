class SendOtpResponse {
  final bool success;
  final String message;
  final String mobile;
  final int expiresIn;
  final String otp;

  const SendOtpResponse({
    required this.success,
    required this.message,
    this.mobile = '',
    this.expiresIn = 300,
    this.otp = '',
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 300,
      otp: json['otp']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'mobile': mobile,
    'expires_in': expiresIn,
    'otp': otp,
  };
}

class AuthUserInfo {
  final dynamic id;
  final String mobile;
  final String status;

  const AuthUserInfo({
    this.id,
    this.mobile = '',
    this.status = '',
  });

  factory AuthUserInfo.fromJson(Map<String, dynamic> json) {
    return AuthUserInfo(
      id: json['id'],
      mobile: json['mobile']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'mobile': mobile,
    'status': status,
  };
}

class VerifyOtpResponse {
  final bool success;
  final String message;
  final String? token;
  final String? tokenType;
  final AuthUserInfo? user;

  const VerifyOtpResponse({
    required this.success,
    required this.message,
    this.token,
    this.tokenType,
    this.user,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    final userData = json['provider'] is Map<String, dynamic>
        ? json['provider'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null);

    return VerifyOtpResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString(),
      tokenType: json['token_type']?.toString(),
      user: userData != null ? AuthUserInfo.fromJson(userData) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'token': token,
    'token_type': tokenType,
    if (user != null) 'provider': user!.toJson(),
  };
}

