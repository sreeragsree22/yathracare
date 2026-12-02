import 'package:yathracare_provider/features/auth/data/models/user_model.dart';

enum AuthStatus { initial, otpSent, authenticating, authenticated, error }

class AuthStateModel {
  const AuthStateModel({
    this.phoneNumber = '',
    this.otp = '',
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.isLoading = false,
    this.expiresIn = 300,
    this.token,
    this.tokenType,
    this.provider,
    this.debugOtp,
  });

  final String phoneNumber;
  final String otp;
  final AuthStatus status;
  final String? errorMessage;
  final String? successMessage;
  final bool isLoading;
  final int expiresIn;
  final String? token;
  final String? tokenType;
  final ProviderDataModel? provider;
  final String? debugOtp;

  AuthStateModel copyWith({
    String? phoneNumber,
    String? otp,
    AuthStatus? status,
    String? errorMessage,
    String? successMessage,
    bool? isLoading,
    int? expiresIn,
    String? token,
    String? tokenType,
    ProviderDataModel? provider,
    String? debugOtp,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearDebugOtp = false,
  }) {
    return AuthStateModel(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: otp ?? this.otp,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      isLoading: isLoading ?? this.isLoading,
      expiresIn: expiresIn ?? this.expiresIn,
      token: token ?? this.token,
      tokenType: tokenType ?? this.tokenType,
      provider: provider ?? this.provider,
      debugOtp: clearDebugOtp ? null : (debugOtp ?? this.debugOtp),
    );
  }
}
