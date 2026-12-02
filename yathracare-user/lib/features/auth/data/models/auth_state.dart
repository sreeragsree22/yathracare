enum AuthStep { phoneInput, otpVerification, userDetails, authenticated }

class AuthState {
  final AuthStep step;
  final String mobile;
  final String otpCode;
  final int expiresIn;
  final bool isLoading;
  final String? errorMessage;
  final String? infoMessage;

  const AuthState({
    this.step = AuthStep.phoneInput,
    this.mobile = '',
    this.otpCode = '',
    this.expiresIn = 0,
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
  });

  bool get isOtpSent => step == AuthStep.otpVerification;
  bool get isUserDetails => step == AuthStep.userDetails;

  // Backward compatibility alias for any existing code
  String get phoneNumber => mobile;

  AuthState copyWith({
    AuthStep? step,
    String? mobile,
    String? otpCode,
    int? expiresIn,
    bool? isLoading,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? infoMessage,
    bool clearInfoMessage = false,
  }) {
    return AuthState(
      step: step ?? this.step,
      mobile: mobile ?? this.mobile,
      otpCode: otpCode ?? this.otpCode,
      expiresIn: expiresIn ?? this.expiresIn,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfoMessage ? null : (infoMessage ?? this.infoMessage),
    );
  }
}
