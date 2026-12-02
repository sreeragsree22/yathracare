import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/services/data/models/recently_viewed_record.dart';

class RecentlyViewedRepository {
  final DioClient _dioClient;

  // In-memory cache for fast deduplication of rapid successive calls
  String? _lastRecordedBranchId;
  DateTime? _lastRecordedTime;

  RecentlyViewedRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Fetch recently viewed services from GET /api/user/recently-viewed
  Future<List<RecentlyViewedRecord>> fetchRecentlyViewed() async {
    try {
      final response = await _dioClient.client.get(ApiEndpoints.recentlyViewed);

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;

        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list
              .whereType<Map<String, dynamic>>()
              .map((json) => RecentlyViewedRecord.fromJson(json))
              .toList();
        }
      }
      return const [];
    } on DioException catch (e) {
      debugPrint('ℹ️ [RecentlyViewedRepository] fetchRecentlyViewed DioException: ${e.message}');
      return const [];
    } catch (e) {
      debugPrint('❌ [RecentlyViewedRepository] fetchRecentlyViewed error: $e');
      return const [];
    }
  }

  /// Record a recently viewed service via POST /api/user/recently-viewed
  Future<bool> recordView({
    required String branchId,
    required String categoryId,
  }) async {
    final trimmedBranch = branchId.trim();
    final trimmedCategory = categoryId.trim();

    if (trimmedBranch.isEmpty) return false;

    // Deduplicate rapid successive duplicate calls (within 5 seconds)
    final now = DateTime.now();
    if (_lastRecordedBranchId == trimmedBranch &&
        _lastRecordedTime != null &&
        now.difference(_lastRecordedTime!).inSeconds < 5) {
      debugPrint('ℹ️ [RecentlyViewedRepository] Deduplicating rapid recordView for $trimmedBranch');
      return true;
    }

    _lastRecordedBranchId = trimmedBranch;
    _lastRecordedTime = now;

    try {
      final response = await _dioClient.client.post(
        ApiEndpoints.recentlyViewed,
        data: {
          'branch_id': trimmedBranch,
          'category_id': trimmedCategory,
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      debugPrint('ℹ️ [RecentlyViewedRepository] recordView DioException: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('❌ [RecentlyViewedRepository] recordView error: $e');
      return false;
    }
  }

  /// Clear recently viewed history via DELETE /api/user/recently-viewed
  Future<bool> clearRecentlyViewed() async {
    try {
      final response = await _dioClient.client.delete(ApiEndpoints.recentlyViewed);
      return response.statusCode == 200;
    } on DioException catch (e) {
      debugPrint('ℹ️ [RecentlyViewedRepository] clearRecentlyViewed DioException: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('❌ [RecentlyViewedRepository] clearRecentlyViewed error: $e');
      return false;
    }
  }

  /// In-memory helper to maintain backward compatibility if needed
  List<RecentlyViewedRecord> addViewedItem(
    List<RecentlyViewedRecord> currentList, {
    required String itemId,
    required String itemType,
  }) {
    final updated = List<RecentlyViewedRecord>.from(currentList);
    updated.removeWhere((r) => r.itemId == itemId && r.itemType == itemType);
    updated.insert(
      0,
      RecentlyViewedRecord(
        itemId: itemId,
        itemType: itemType,
        visitedAt: DateTime.now(),
      ),
    );
    if (updated.length > 6) {
      updated.removeRange(6, updated.length);
    }
    return updated;
  }
}
