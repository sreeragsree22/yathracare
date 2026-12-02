import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/auth/data/models/auth_models.dart';

class AuthRepository {
  final DioClient dioClient;

  AuthRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<SendOtpResponse> sendOtp(String mobile) async {
    debugPrint('📱 [AuthRepository] Sending OTP request for mobile: $mobile');
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.sendOtp,
        data: {'mobile': mobile.trim()},
      );
      if (response.data is Map<String, dynamic>) {
        final parsed =
            SendOtpResponse.fromJson(response.data as Map<String, dynamic>);
        debugPrint(
            '✅ [AuthRepository] Send OTP succeeded: success=${parsed.success}, mobile=${parsed.mobile}, expiresIn=${parsed.expiresIn}s, otp=${parsed.otp}');
        return parsed;
      }
      debugPrint('⚠️ [AuthRepository] Invalid response from server');
      return const SendOtpResponse(
        success: false,
        message: 'Invalid response from server',
      );
    } on DioException catch (e) {
      final msg =
          _extractErrorMessage(e) ?? 'Failed to send OTP. Please try again.';
      debugPrint('❌ [AuthRepository] DioException sending OTP: $msg');
      return SendOtpResponse(
        success: false,
        message: msg,
      );
    } catch (e) {
      debugPrint('❌ [AuthRepository] Unexpected error sending OTP: $e');
      return SendOtpResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  Future<VerifyOtpResponse> verifyOtp(String mobile, String otp) async {
    debugPrint('🔐 [AuthRepository] Verifying OTP: mobile=$mobile, otp=$otp');
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.verifyOtp,
        data: {
          'mobile': mobile.trim(),
          'otp': otp.trim(),
        },
      );
      if (response.data is Map<String, dynamic>) {
        final parsed =
            VerifyOtpResponse.fromJson(response.data as Map<String, dynamic>);
        debugPrint(
            '✅ [AuthRepository] Verify OTP response: success=${parsed.success}, token=${parsed.token != null ? "RECEIVED" : "NONE"}, user=${parsed.user?.id}');
        return parsed;
      }
      debugPrint('⚠️ [AuthRepository] Invalid response from server');
      return const VerifyOtpResponse(
        success: false,
        message: 'Invalid response from server',
      );
    } on DioException catch (e) {
      final msg =
          _extractErrorMessage(e) ?? 'Verification failed. Please check OTP.';
      debugPrint('❌ [AuthRepository] DioException verifying OTP: $msg');
      return VerifyOtpResponse(
        success: false,
        message: msg,
      );
    } catch (e) {
      debugPrint('❌ [AuthRepository] Unexpected error verifying OTP: $e');
      return VerifyOtpResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  String? _extractErrorMessage(DioException e) {
    if (e.response?.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      if (data['message'] != null) {
        return data['message'].toString();
      }
      if (data['error'] != null) {
        return data['error'].toString();
      }
      if (data['errors'] != null && data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
        return firstError.toString();
      }
    }
    return e.message;
  }
}
