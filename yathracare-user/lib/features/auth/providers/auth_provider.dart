import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/features/auth/data/auth_repository.dart';
import 'package:yathra_care/features/auth/data/models/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState());

  void setMobile(String mobile) {
    state = state.copyWith(mobile: mobile, clearErrorMessage: true, clearInfoMessage: true);
  }

  // Alias for backward compatibility
  void setPhoneNumber(String phone) => setMobile(phone);

  void setOtpCode(String code) {
    state = state.copyWith(otpCode: code, clearErrorMessage: true);
  }

  Future<void> sendOtp() async {
    final cleanMobile = state.mobile.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanMobile.length < 10) {
      state = state.copyWith(errorMessage: 'Please enter a valid 10-digit mobile number');
      return;
    }

    if (state.isLoading) return; // Prevent duplicate API submissions

    state = state.copyWith(isLoading: true, clearErrorMessage: true, clearInfoMessage: true);

    try {
      final response = await _repository.sendOtp(cleanMobile);
      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          step: AuthStep.otpVerification,
          mobile: cleanMobile,
          otpCode: response.otp, // Automatically prefill the returned OTP
          expiresIn: response.expiresIn,
          infoMessage: response.message.isNotEmpty
              ? response.message
              : 'OTP generated successfully',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message.isNotEmpty
              ? response.message
              : 'Failed to send OTP. Please try again.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  Future<bool> verifyOtp() async {
    final cleanMobile = state.mobile.trim().replaceAll(RegExp(r'[^0-9]'), '');
    final cleanOtp = state.otpCode.trim();

    if (cleanMobile.isEmpty) {
      state = state.copyWith(errorMessage: 'Mobile number cannot be empty');
      return false;
    }

    if (cleanOtp.isEmpty) {
      state = state.copyWith(errorMessage: 'Please enter the OTP');
      return false;
    }

    if (state.isLoading) return false; // Prevent duplicate API submissions

    state = state.copyWith(isLoading: true, clearErrorMessage: true, clearInfoMessage: true);

    try {
      final response = await _repository.verifyOtp(cleanMobile, cleanOtp);
      if (response.success && response.token != null && response.token!.isNotEmpty) {
        // Securely store authentication token
        await AuthSession.instance.saveToken(response.token!);
        // Securely store authenticated mobile number
        await AuthSession.instance.saveMobile(cleanMobile);

        // Securely store returned user/provider information
        if (response.user != null) {
          await AuthSession.instance.saveUser(response.user!.toJson());
        }

        state = state.copyWith(
          isLoading: false,
          step: AuthStep.userDetails,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message.isNotEmpty
              ? response.message
              : 'Invalid OTP. Please check and try again.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Verification failed. Please try again.',
      );
      return false;
    }
  }

  void backToPhoneInput() {
    state = state.copyWith(
      step: AuthStep.phoneInput,
      otpCode: '',
      clearErrorMessage: true,
      clearInfoMessage: true,
    );
  }

  void completeUserDetails() {
    state = state.copyWith(step: AuthStep.authenticated);
  }

  Future<void> logout() async {
    await AuthSession.instance.clearSession();
    state = const AuthState();
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
