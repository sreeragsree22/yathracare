import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_constants.dart';

void _log(String message) {
  // debugPrint is hooked by DebugLogService to ingest logs in debug mode.
  // Invoking debugPrint alone prevents duplicate entry creation in DebugLogService.
  debugPrint(message);
}

Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
  final sanitized = Map<String, dynamic>.from(headers);
  sanitized.updateAll((key, value) {
    if (key.toLowerCase() == 'authorization') {
      final str = value.toString();
      if (str.startsWith('Bearer ') && str.length > 15) {
        return 'Bearer ${str.substring(7, 12)}... (token masked)';
      }
      return '*** (token masked)';
    }
    return value;
  });
  return sanitized;
}

class DioClient {
  DioClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout:
            const Duration(milliseconds: ApiConstants.connectTimeoutMs),
        receiveTimeout:
            const Duration(milliseconds: ApiConstants.receiveTimeoutMs),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final isPublic = options.path.contains('/auth/send-otp') ||
              options.path.contains('/auth/verify-otp');
          if (!isPublic) {
            final String? token = AuthSession.instance.token;
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          if (options.baseUrl.endsWith('/api') &&
              options.path.startsWith('/api/')) {
            options.path = options.path.substring(4);
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final isPublic =
                error.requestOptions.path.contains('/auth/send-otp') ||
                    error.requestOptions.path.contains('/auth/verify-otp');
            if (!isPublic && AuthSession.instance.isAuthenticated) {
              debugPrint(
                  '🔒 [DioClient] 401 Unauthorized encountered. Session expired or rejected.');
              await AuthSession.instance.clearSession();
              AppRouter.navigatorKey.currentState?.pushNamedAndRemoveUntil(
                AppRouter.login,
                (route) => false,
              );
            }
          }
          return handler.next(error);
        },
      ),
    );

    // Logging interceptor for debugging network calls
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _log('-------------------- [DIO API REQUEST] --------------------');
          _log('🌐 [URL]: ${options.method} ${options.uri}');
          if (options.headers.isNotEmpty) {
            _log('📋 [Headers]: ${_sanitizeHeaders(options.headers)}');
          }
          if (options.queryParameters.isNotEmpty) {
            _log('🔍 [Query]: ${options.queryParameters}');
          }
          if (options.data != null) {
            _log('📦 [Payload]: ${options.data}');
          }
          _log('-----------------------------------------------------------');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _log('-------------------- [DIO API RESPONSE] -------------------');
          _log(
              '✅ [Status ${response.statusCode}]: ${response.requestOptions.method} ${response.requestOptions.uri}');
          _log('📦 [Data]: ${response.data}');
          _log('-----------------------------------------------------------');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _log('--------------------- [DIO API ERROR] ---------------------');
          _log(
              '❌ [Status ${error.response?.statusCode ?? 'NO_STATUS'}]: ${error.requestOptions.method} ${error.requestOptions.uri}');
          _log('⚠️ [Type]: ${error.type}');
          _log('💬 [Message]: ${error.message}');
          if (error.error != null) {
            _log('🚨 [Error Details]: ${error.error}');
          }
          if (error.response?.data != null) {
            _log('📦 [Response Data]: ${error.response?.data}');
          }
          _log('-----------------------------------------------------------');
          return handler.next(error);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._();
  late final Dio _dio;

  Dio get dio => _dio;
}
