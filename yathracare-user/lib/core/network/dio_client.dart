import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/network/api_constants.dart';

void _log(String message) {
  // Use print directly to ensure log lines are never dropped or throttled by Flutter's debugPrintThrottled buffer
  // ignore: avoid_print
  print(message);
}

void _logLongString(String label, String data) {
  // If the string is long (e.g. large JSON responses), chunk into max 800 chars per line
  // to prevent Android Logcat buffer and terminal output truncation.
  if (data.length <= 800) {
    _log('$label $data');
    return;
  }
  _log('$label');
  final pattern = RegExp('.{1,800}', dotAll: true);
  for (final match in pattern.allMatches(data)) {
    _log('  ${match.group(0)}');
  }
}

void _logPayload(dynamic data) {
  if (data == null) {
    _log('📦 [Payload]: (none / empty)');
    return;
  }
  if (data is FormData) {
    final fields = data.fields.map((f) => '${f.key}: "${f.value}"').toList();
    final files = data.files.map((f) {
      final file = f.value;
      return '${f.key}: "${file.filename}" (${file.length} bytes, contentType: ${file.contentType ?? "unknown"})';
    }).toList();
    _log('📦 [Payload (Multipart/FormData)]:');
    _log('   Fields (${fields.length}): $fields');
    _log('   Files (${files.length}): $files');
    return;
  }
  if (data is Map || data is List) {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      _logLongString('📦 [Payload (JSON)]:\n', jsonStr);
      return;
    } catch (_) {}
  }
  _log('📦 [Payload]: $data');
}

void _logResponseData(dynamic data) {
  if (data == null) {
    _log('📦 [Data]: (empty response body)');
    return;
  }
  if (data is Map || data is List) {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      _logLongString('📦 [Data (JSON)]:\n', jsonStr);
      return;
    } catch (_) {}
  }
  _logLongString('📦 [Data]:', data.toString());
}

void _logErrorData(dynamic data) {
  if (data == null) return;
  if (data is Map || data is List) {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      _logLongString('📦 [Error Response Body]:\n', jsonStr);
      return;
    } catch (_) {}
  }
  _logLongString('📦 [Error Response Body]:', data.toString());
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
  static final DioClient instance = DioClient._internal();
  late final Dio _dio;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors(_dio);
  }

  DioClient.withDio(Dio dio) : _dio = dio {
    _setupInterceptors(_dio);
  }

  static void _setupInterceptors(Dio dio) {
    // 1. Request preprocessing & auth token injection
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final isPublic = options.path.contains('/auth/send-otp') ||
                options.path.contains('/auth/verify-otp') ||
                options.path.contains('/services/categories');
            if (!isPublic) {
              final token = await AuthSession.instance.getToken();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            }
            if (options.baseUrl.endsWith('/api') && options.path.startsWith('/api/')) {
              options.path = options.path.substring(4);
            }
          } catch (e) {
            _log('⚠️ [DioClient] Preprocessing error: $e');
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            _log('🔒 [DioClient] 401 Unauthorized encountered. Session cleared.');
            await AuthSession.instance.clearToken();
          }
          return handler.next(e);
        },
      ),
    );

    // 2. Comprehensive Logging interceptor for debugging network calls on terminal
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _log('-------------------- [DIO API REQUEST] --------------------');
          _log('🌐 [URL]: ${options.method.toUpperCase()} ${options.uri}');
          if (options.headers.isNotEmpty) {
            _log('📋 [Headers]: ${_sanitizeHeaders(options.headers)}');
          }
          if (options.queryParameters.isNotEmpty) {
            _log('🔍 [Query Parameters]: ${options.queryParameters}');
          }
          _logPayload(options.data);
          _log('-----------------------------------------------------------');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _log('-------------------- [DIO API RESPONSE] -------------------');
          _log('✅ [Status ${response.statusCode}]: ${response.requestOptions.method.toUpperCase()} ${response.requestOptions.uri}');
          _logResponseData(response.data);
          _log('-----------------------------------------------------------');
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _log('--------------------- [DIO API ERROR] ---------------------');
          _log('❌ [Status ${error.response?.statusCode ?? 'NO_STATUS'}]: ${error.requestOptions.method.toUpperCase()} ${error.requestOptions.uri}');
          _log('⚠️ [Type]: ${error.type}');
          _log('💬 [Message]: ${error.message}');
          if (error.error != null) {
            _log('🚨 [Error Details]: ${error.error}');
          }
          if (error.response?.data != null) {
            _logErrorData(error.response?.data);
          }
          _log('-----------------------------------------------------------');
          return handler.next(error);
        },
      ),
    );
  }

  Dio get client => _dio;
  Dio get dio => _dio;
}
