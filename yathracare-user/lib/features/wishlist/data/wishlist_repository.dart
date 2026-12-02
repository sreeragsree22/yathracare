import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/wishlist/data/models/favorite_item_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';

class WishlistRepository {
  final DioClient _dioClient;
  final List<WishlistItemModel> _items = [];

  WishlistRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  List<WishlistItemModel> getInitialWishlist() {
    return List.unmodifiable(_items);
  }

  Future<List<WishlistItemModel>> getWishlist() async {
    return List.unmodifiable(_items);
  }

  Future<void> addToWishlist(WishlistItemModel item) async {
    if (!_items.any((i) => i.id == item.id)) {
      _items.add(item);
    }
  }

  Future<void> removeFromWishlist(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  /// Retrieves the list of branches bookmarked by the authenticated user.
  /// GET /api/user/favorites
  Future<UserFavoritesResponse> fetchUserFavorites() async {
    const url = ApiEndpoints.userFavorites;

    debugPrint('-------------------- [USER FAVORITES API REQUEST] --------------------');
    debugPrint('🌐 [UserFavoritesRequest] Endpoint: $url');
    debugPrint('----------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.get(url);
      final data = response.data;

      if (data is Map<String, dynamic>) {
        final parsed = UserFavoritesResponse.fromJson(data);
        debugPrint('-------------------- [USER FAVORITES API RESPONSE] -------------------');
        debugPrint('✅ [UserFavoritesResponse] Loaded ${parsed.data.length} favorites (HTTP ${response.statusCode})');
        for (int i = 0; i < parsed.data.length; i++) {
          final f = parsed.data[i];
          debugPrint('  [#${i + 1}] branch_id: "${f.branchId}", category: "${f.categoryId}", name: "${f.branchName}"');
        }
        debugPrint('----------------------------------------------------------------------');
        return parsed;
      }

      return const UserFavoritesResponse(
        success: false,
        message: 'Invalid response format',
        data: [],
      );
    } catch (e) {
      debugPrint('--------------------- [USER FAVORITES API ERROR] ---------------------');
      debugPrint('❌ [UserFavoritesError] Error: $e');
      debugPrint('----------------------------------------------------------------------');

      if (e is DioException && e.response?.data is Map<String, dynamic>) {
        try {
          return UserFavoritesResponse.fromJson(
            e.response!.data as Map<String, dynamic>,
          );
        } catch (_) {}
      }

      return UserFavoritesResponse(
        success: false,
        message: e.toString(),
        data: const [],
      );
    }
  }

  /// Adds a branch to favorites if not already bookmarked; removes it if already present.
  /// POST /api/user/favorites/toggle
  Future<ToggleFavoriteResponse> toggleFavorite({
    required String branchId,
    required String categoryId,
  }) async {
    final cleanBranchId = branchId.trim();
    final cleanCategoryId = categoryId.trim();
    const url = ApiEndpoints.toggleFavorite;
    final payload = {
      'branch_id': cleanBranchId,
      'category_id': cleanCategoryId,
    };

    debugPrint('-------------------- [TOGGLE FAVORITE API REQUEST] --------------------');
    debugPrint('🌐 [ToggleFavoriteRequest] Branch: $cleanBranchId | Category: $cleanCategoryId');
    debugPrint('📍 [ToggleFavoriteRequest] Endpoint: $url');
    debugPrint('📦 [ToggleFavoriteRequest] Body: $payload');
    debugPrint('----------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.post(
        url,
        data: payload,
      );
      final data = response.data;

      if (data is Map<String, dynamic>) {
        final parsed = ToggleFavoriteResponse.fromJson(data);
        debugPrint('-------------------- [TOGGLE FAVORITE API RESPONSE] -------------------');
        debugPrint('✅ [ToggleFavoriteResponse] Branch: $cleanBranchId | isFavorite: ${parsed.isFavorite} | Msg: "${parsed.message}" (HTTP ${response.statusCode})');
        debugPrint('----------------------------------------------------------------------');
        return parsed;
      }

      return const ToggleFavoriteResponse(
        success: false,
        isFavorite: false,
        message: 'Invalid response format',
      );
    } catch (e) {
      debugPrint('--------------------- [TOGGLE FAVORITE API ERROR] ---------------------');
      debugPrint('❌ [ToggleFavoriteError] Branch: $cleanBranchId | Category: $cleanCategoryId');
      debugPrint('⚠️ [ToggleFavoriteError] Error: $e');
      debugPrint('----------------------------------------------------------------------');

      if (e is DioException && e.response?.data is Map<String, dynamic>) {
        try {
          return ToggleFavoriteResponse.fromJson(
            e.response!.data as Map<String, dynamic>,
          );
        } catch (_) {}
      }

      return ToggleFavoriteResponse(
        success: false,
        isFavorite: false,
        message: e.toString(),
      );
    }
  }
}
