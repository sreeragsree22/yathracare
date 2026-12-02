import 'package:yathracare_provider/features/auth/data/models/user_model.dart';

class SendOtpResponse {
  const SendOtpResponse({
    required this.success,
    required this.message,
    this.mobile = '',
    this.otp,
    this.expiresIn = 300,
  });

  final bool success;
  final String message;
  final String mobile;
  final String? otp;
  final int expiresIn;

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    final rawExpires = json['expires_in'];
    final int parsedExpires;
    if (rawExpires is int) {
      parsedExpires = rawExpires;
    } else if (rawExpires is num) {
      parsedExpires = rawExpires.toInt();
    } else if (rawExpires is String) {
      parsedExpires = int.tryParse(rawExpires) ?? 300;
    } else {
      parsedExpires = 300;
    }

    String? parsedOtp = json['otp']?.toString();
    if (parsedOtp == null && json['data'] is Map) {
      parsedOtp = (json['data'] as Map)['otp']?.toString();
    }
    if (parsedOtp == null && json['message'] is String) {
      final match =
          RegExp(r'\b\d{4,6}\b').firstMatch(json['message'] as String);
      if (match != null) {
        parsedOtp = match.group(0);
      }
    }

    return SendOtpResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      otp: parsedOtp,
      expiresIn: parsedExpires,
    );
  }
}

class VerifyOtpResponse {
  const VerifyOtpResponse({
    required this.success,
    required this.message,
    this.token,
    this.tokenType = 'Bearer',
    this.provider,
  });

  final bool success;
  final String message;
  final String? token;
  final String? tokenType;
  final ProviderDataModel? provider;

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString(),
      tokenType: json['token_type']?.toString() ?? 'Bearer',
      provider: json['provider'] is Map<String, dynamic>
          ? ProviderDataModel.fromJson(json['provider'] as Map<String, dynamic>)
          : null,
    );
  }
}
