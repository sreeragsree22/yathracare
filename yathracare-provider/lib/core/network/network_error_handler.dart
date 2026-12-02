import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Centralized utility for detecting network offline states and extracting user-friendly error messages.
class NetworkErrorHandler {
  const NetworkErrorHandler._();

  /// Canonical offline message required across all screens.
  static const String noInternetMessage =
      'No internet connection. Please turn on Wi-Fi or mobile data and try again.';

  /// Identifies whether the error is due to a lack of network connectivity, DNS failure, or socket failure.
  static bool isNoInternetError(dynamic error) {
    if (error == null) return false;

    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return true;
      }

      final inner = error.error;
      if (inner != null) {
        if (inner is SocketException) return true;
        final innerStr = inner.toString().toLowerCase();
        if (innerStr.contains('socketexception') ||
            innerStr.contains('failed host lookup') ||
            innerStr.contains('network is unreachable') ||
            innerStr.contains('connection refused') ||
            innerStr.contains('connection reset') ||
            innerStr.contains('software caused connection abort') ||
            innerStr.contains('handshakeexception') ||
            innerStr.contains('timed out')) {
          return true;
        }
      }

      final msg = error.message?.toLowerCase() ?? '';
      if (msg.contains('socketexception') ||
          msg.contains('failed host lookup') ||
          msg.contains('network is unreachable') ||
          msg.contains('connection refused') ||
          msg.contains('network error') ||
          msg.contains('timed out')) {
        return true;
      }
    }

    if (error is SocketException) return true;

    final str = error.toString().toLowerCase();
    if (str.contains('no internet connection') ||
        str.contains('socketexception') ||
        str.contains('failed host lookup') ||
        str.contains('network is unreachable') ||
        str.contains('network connection error')) {
      return true;
    }

    return false;
  }

  /// Extracts a human-readable error message distinguishing network failures, HTTP statuses, and backend responses.
  static String extractErrorMessage(
    dynamic error, {
    String defaultMessage = 'An unexpected error occurred. Please try again.',
  }) {
    if (error == null) return defaultMessage;

    if (isNoInternetError(error)) {
      return noInternetMessage;
    }

    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;

      // Extract specific backend message if available
      if (data is Map<String, dynamic>) {
        if (data['message'] != null && data['message'].toString().trim().isNotEmpty) {
          return data['message'].toString().trim();
        }
        if (data['error'] != null && data['error'].toString().trim().isNotEmpty) {
          return data['error'].toString().trim();
        }
        if (data['errors'] is Map<String, dynamic>) {
          final errors = data['errors'] as Map<String, dynamic>;
          if (errors.isNotEmpty) {
            final firstVal = errors.values.first;
            if (firstVal is List && firstVal.isNotEmpty) {
              return firstVal.first.toString();
            }
            return firstVal.toString();
          }
        }
      }

      if (statusCode != null) {
        if (statusCode == 401) {
          return 'Session expired or unauthorized. Please log in again.';
        } else if (statusCode == 403) {
          return 'Access denied. You do not have permission to perform this action.';
        } else if (statusCode == 404) {
          return 'The requested resource was not found.';
        } else if (statusCode == 422) {
          return 'The submitted data was invalid. Please review and try again.';
        } else if (statusCode >= 500) {
          return 'Server encountered an error. Please try again later.';
        }
      }

      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!.trim();
      }
    }

    if (error is String && error.trim().isNotEmpty) {
      return error.trim();
    }

    if (error is Exception) {
      final clean = error.toString().replaceFirst('Exception: ', '').trim();
      if (clean.isNotEmpty) {
        return clean;
      }
    }

    return defaultMessage;
  }

  /// Actively probes real network connectivity by attempting a fast DNS lookup.
  /// Does not throw; returns false if device cannot resolve or connect.
  static Future<bool> hasInternetConnection() async {
    if (kIsWeb) return true;
    try {
      final results = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return results.isNotEmpty && results[0].rawAddress.isNotEmpty;
    } catch (_) {
      try {
        final fallback = await InternetAddress.lookup('1.1.1.1')
            .timeout(const Duration(seconds: 2));
        return fallback.isNotEmpty && fallback[0].rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }
}
