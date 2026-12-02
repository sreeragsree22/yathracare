import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/debug/debug_log_service.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/network/dio_client.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_response_models.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';

abstract class AuthRepository {
  Future<SendOtpResponse> sendOtp(String phoneNumber);
  Future<VerifyOtpResponse> verifyOtp(String phoneNumber, String otp);
  Future<ProviderDataModel?> getCurrentProvider();
  Future<AuthUserModel?> getCurrentUser();
  Future<void> logout();
}

void _log(String message) {
  // ignore: avoid_print
  print(message);
  debugPrint(message);
  DebugLogService.instance.log(message);
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    _log('📱 [AuthRepository] sendOtp requested for mobile: $phoneNumber');
    try {
      final response = await _dio.post(
        ApiEndpoints.sendOtp,
        data: {'mobile': phoneNumber},
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final result = SendOtpResponse.fromJson(data);
        _log(
            '📱 [AuthRepository] sendOtp success: ${result.success}, otp: ${result.otp}, message: ${result.message}');
        return result;
      }
      _log('⚠️ [AuthRepository] sendOtp invalid response structure: $data');
      return const SendOtpResponse(
        success: false,
        message: 'Invalid response from server.',
      );
    } on DioException catch (e) {
      final message = _extractDioErrorMessage(e) ??
          'Failed to send OTP. Please check your connection.';
      _log(
          '❌ [AuthRepository] sendOtp DioException: $message (status: ${e.response?.statusCode})');
      return SendOtpResponse(
        success: false,
        message: message,
      );
    } catch (e) {
      _log('❌ [AuthRepository] sendOtp unexpected error: $e');
      return SendOtpResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(String phoneNumber, String otp) async {
    _log(
        '🔐 [AuthRepository] verifyOtp requested for mobile: $phoneNumber, otp: $otp');
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          'mobile': phoneNumber,
          'otp': otp,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final verifyResponse = VerifyOtpResponse.fromJson(data);
        _log(
            '🔐 [AuthRepository] verifyOtp success: ${verifyResponse.success}, token present: ${verifyResponse.token != null && verifyResponse.token!.isNotEmpty}');
        if (verifyResponse.success &&
            verifyResponse.token != null &&
            verifyResponse.token!.isNotEmpty) {
          var provider = verifyResponse.provider;
          if (provider != null && provider.mobile.isEmpty) {
            provider = provider.copyWith(mobile: phoneNumber);
          }
          await AuthSession.instance.saveAuthData(
            token: verifyResponse.token!,
            tokenType: verifyResponse.tokenType,
            provider: provider,
          );
        }
        return verifyResponse;
      }
      _log('⚠️ [AuthRepository] verifyOtp invalid response structure: $data');
      return const VerifyOtpResponse(
        success: false,
        message: 'Invalid response from server.',
      );
    } on DioException catch (e) {
      final message = _extractDioErrorMessage(e) ??
          'OTP verification failed. Please try again.';
      _log(
          '❌ [AuthRepository] verifyOtp DioException: $message (status: ${e.response?.statusCode})');
      return VerifyOtpResponse(
        success: false,
        message: message,
      );
    } catch (e) {
      _log('❌ [AuthRepository] verifyOtp unexpected error: $e');
      return VerifyOtpResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  @override
  Future<ProviderDataModel?> getCurrentProvider() async {
    return AuthSession.instance.provider;
  }

  @override
  Future<AuthUserModel?> getCurrentUser() async {
    final token = AuthSession.instance.token;
    if (token == null) return null;
    final provider = AuthSession.instance.provider;
    return AuthUserModel(
      id: provider?.id.toString() ?? '1',
      phoneNumber: provider?.mobile ?? '',
      token: token,
      role: 'provider',
      isVerified: true,
    );
  }

  @override
  Future<void> logout() async {
    _log('🚪 [AuthRepository] logging out...');
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (e) {
      _log('⚠️ [AuthRepository] logout endpoint call error: $e');
    } finally {
      await AuthSession.instance.clearSession();
      _log('🚪 [AuthRepository] logout completed');
    }
  }

  String? _extractDioErrorMessage(DioException e) {
    return NetworkErrorHandler.extractErrorMessage(e);
  }
}
