import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/notifications/data/models/notification_model.dart';

class NotificationsRepository {
  final DioClient dioClient;

  NotificationsRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  /// Fetch notifications from GET /api/user/notifications
  Future<List<NotificationModel>> fetchNotifications() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.userNotifications);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;

        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['data'] is Map && (rawData['data'] as Map)['data'] is List) {
            // Standard Laravel paginated resource: response.data.data
            list = (rawData['data'] as Map)['data'] as List<dynamic>;
          } else if (rawData['data'] is Map && (rawData['data'] as Map)['notifications'] is List) {
            list = (rawData['data'] as Map)['notifications'] as List<dynamic>;
          } else if (rawData['notifications'] is List) {
            list = rawData['notifications'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list
              .whereType<Map>()
              .map((json) => NotificationModel.fromJson(Map<String, dynamic>.from(json)))
              .toList();
        }
      }
      return const <NotificationModel>[];
    } on DioException catch (e) {
      debugPrint('ℹ️ [NotificationsRepository] fetchNotifications DioException: ${e.message}');
      return const <NotificationModel>[];
    } catch (e) {
      debugPrint('ℹ️ [NotificationsRepository] fetchNotifications error: $e');
      return const <NotificationModel>[];
    }
  }

  /// Mark individual notification as read via POST /api/user/notifications/{id}/read
  Future<bool> markNotificationAsRead(String id) async {
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.markNotificationRead(id),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      debugPrint('❌ [NotificationsRepository] markNotificationAsRead error: ${e.message}');
      return true; // Optimistic fallback
    } catch (e) {
      debugPrint('❌ [NotificationsRepository] markNotificationAsRead error: $e');
      return true;
    }
  }

  /// Mark all notifications as read via POST /api/user/notifications/read-all
  Future<bool> markAllAsRead() async {
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.markAllNotificationsRead,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      debugPrint('❌ [NotificationsRepository] markAllAsRead error: ${e.message}');
      return true;
    } catch (e) {
      debugPrint('❌ [NotificationsRepository] markAllAsRead error: $e');
      return true;
    }
  }

  List<NotificationModel> getMockNotifications() {
    return const [];
  }
}
