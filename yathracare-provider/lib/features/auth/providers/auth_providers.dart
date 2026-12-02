import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/debug/debug_log_service.dart';
import 'package:yathracare_provider/features/auth/data/auth_repository.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_state_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

final debugLogServiceProvider = Provider<DebugLogService>((ref) {
  return DebugLogService.instance;
});

void _log(String message) {
  // ignore: avoid_print
  print(message);
  debugPrint(message);
  DebugLogService.instance.log(message);
}

class AuthNotifier extends StateNotifier<AuthStateModel> {
  AuthNotifier(this._repository) : super(_getInitialState());

  final AuthRepository _repository;

  static AuthStateModel _getInitialState() {
    final session = AuthSession.instance;
    if (session.isAuthenticated) {
      return AuthStateModel(
        status: AuthStatus.authenticated,
        token: session.token,
        tokenType: session.tokenType,
        provider: session.provider,
        phoneNumber: session.provider?.mobile ?? '',
      );
    }
    return const AuthStateModel();
  }

  void restoreSession() {
    state = _getInitialState();
  }

  void setPhoneNumber(String phone) {
    state = state.copyWith(
      phoneNumber: phone,
      clearError: true,
      clearSuccess: true,
    );
  }

  void setOtp(String otp) {
    state = state.copyWith(
      otp: otp,
      clearError: true,
      clearSuccess: true,
    );
  }

  void fillDebugOtp([String? otp]) {
    final effectiveOtp =
        otp ?? state.debugOtp ?? DebugLogService.instance.latestOtp;
    if (effectiveOtp != null && effectiveOtp.isNotEmpty) {
      setOtp(effectiveOtp);
    }
  }

  Future<bool> sendOtp() async {
    final phone = state.phoneNumber.trim();
    _log('🚀 [AuthNotifier] Initiating sendOtp for $phone');
    if (phone.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter your mobile number',
        clearSuccess: true,
      );
      return false;
    }
    if (phone.length < 10 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
      state = state.copyWith(
        errorMessage: 'Please enter a valid 10-digit mobile number',
        clearSuccess: true,
      );
      return false;
    }

    state =
        state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final response = await _repository.sendOtp(phone);
      if (response.success) {
        final capturedOtp = response.otp ?? DebugLogService.instance.latestOtp;
        if (response.otp != null) {
          DebugLogService.instance.setLatestOtp(response.otp);
        }
        _log(
            '🚀 [AuthNotifier] sendOtp succeeded, status set to otpSent, captured OTP: $capturedOtp');
        state = state.copyWith(
          isLoading: false,
          status: AuthStatus.otpSent,
          expiresIn: response.expiresIn > 0 ? response.expiresIn : 300,
          debugOtp: capturedOtp,
          successMessage: response.message.isNotEmpty
              ? response.message
              : 'OTP generated successfully',
        );
        return true;
      } else {
        _log('⚠️ [AuthNotifier] sendOtp failed: ${response.message}');
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message.isNotEmpty
              ? response.message
              : 'Failed to send OTP. Please try again.',
        );
        return false;
      }
    } catch (e) {
      _log('❌ [AuthNotifier] sendOtp exception: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred while sending OTP.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp() async {
    final phone = state.phoneNumber.trim();
    final otp = state.otp.trim();
    _log('🚀 [AuthNotifier] Initiating verifyOtp for $phone with otp $otp');

    if (phone.isEmpty) {
      state = state.copyWith(
        errorMessage:
            'Mobile number is missing. Please go back and enter your mobile number.',
      );
      return false;
    }
    if (otp.isEmpty) {
      state = state.copyWith(errorMessage: 'Please enter the OTP');
      return false;
    }
    if (otp.length != 6) {
      state =
          state.copyWith(errorMessage: 'Please enter the complete 6-digit OTP');
      return false;
    }

    state =
        state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    try {
      final response = await _repository.verifyOtp(phone, otp);
      if (response.success &&
          response.token != null &&
          response.token!.isNotEmpty) {
        _log(
            '🚀 [AuthNotifier] verifyOtp succeeded, authenticated provider id: ${response.provider?.id}');
        state = state.copyWith(
          isLoading: false,
          status: AuthStatus.authenticated,
          token: response.token,
          tokenType: response.tokenType,
          provider: response.provider,
          phoneNumber: phone,
          successMessage: response.message.isNotEmpty
              ? response.message
              : 'OTP verified successfully',
        );
        return true;
      } else {
        _log('⚠️ [AuthNotifier] verifyOtp failed: ${response.message}');
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message.isNotEmpty
              ? response.message
              : 'Invalid OTP entered. Please try again.',
        );
        return false;
      }
    } catch (e) {
      _log('❌ [AuthNotifier] verifyOtp exception: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Verification failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> loginAndContinue() async {
    return verifyOtp();
  }

  Future<bool> resendOtp() async {
    return sendOtp();
  }

  /// Update provider status in Riverpod state and persisted session.
  /// Call this after a successful onboarding submission to reflect UNDER_REVIEW.
  Future<void> updateProviderStatus(String newStatus) async {
    final currentProvider = state.provider;
    if (currentProvider == null) return;
    final updated = currentProvider.copyWith(status: newStatus);
    await AuthSession.instance.updateProvider(updated);
    state = state.copyWith(provider: updated);
    _log('✅ [AuthNotifier] Provider status updated to $newStatus');
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.logout();
    } catch (e) {
      _log('⚠️ [AuthNotifier] logout exception: $e');
    } finally {
      state = const AuthStateModel();
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthStateModel>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
