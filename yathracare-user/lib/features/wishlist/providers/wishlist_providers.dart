import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/wishlist/data/models/favorite_item_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/data/wishlist_repository.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository();
});

final wishlistLoadingProvider = StateProvider<bool>((ref) => false);
final wishlistErrorProvider = StateProvider<String?>((ref) => null);
final wishlistSearchQueryProvider = StateProvider<String>((ref) => '');

class WishlistNotifier extends StateNotifier<List<WishlistItemModel>> {
  final WishlistRepository _repository;
  final Ref _ref;
  final Set<String> _pendingToggles = {};

  WishlistNotifier(this._repository, this._ref)
      : super(_repository.getInitialWishlist()) {
    bool isTest = false;
    try {
      isTest = Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {}

    if (!isTest) {
      Future.microtask(() {
        if (mounted) {
          fetchFavorites();
        }
      });
    }
  }

  Set<String> get pendingToggles => Set.unmodifiable(_pendingToggles);

  /// Helper to normalize various legacy category keys to standard API category slugs
  static String normalizeCategorySlug(String input) {
    return WishlistItemModel.normalizeCategoryKey(input);
  }

  /// Checks if a branch and service category is bookmarked as favorite
  bool isFavorite(String targetId, [String? categoryId]) {
    final cleanTarget = targetId.trim();
    if (cleanTarget.isEmpty) return false;
    final cleanCategory =
        categoryId != null ? normalizeCategorySlug(categoryId) : null;
    final targetUniqueId = cleanCategory != null && cleanCategory.isNotEmpty
        ? '${cleanCategory}_$cleanTarget'
        : null;

    return state.any((item) {
      final itemCat = normalizeCategorySlug(item.categoryKey);

      // Exact match on composite uniqueId
      if (targetUniqueId != null && item.uniqueId == targetUniqueId) {
        return true;
      }
      if (item.uniqueId == cleanTarget) {
        if (cleanCategory == null || cleanCategory.isEmpty) return true;
        return itemCat == cleanCategory;
      }

      // Branch id match with category scoping
      if (item.id == cleanTarget) {
        if (cleanCategory == null || cleanCategory.isEmpty) return true;
        return itemCat == cleanCategory;
      }
      return false;
    });
  }

  /// Retrieves user favorites from GET /api/user/favorites and syncs Riverpod state
  Future<void> fetchFavorites() async {
    if (!mounted) return;
    _ref.read(wishlistLoadingProvider.notifier).state = true;
    _ref.read(wishlistErrorProvider.notifier).state = null;

    try {
      final response = await _repository.fetchUserFavorites();
      if (!mounted) return;
      if (response.success) {
        final items = response.data
            .map((fav) => WishlistItemModel.fromFavorite(fav))
            .toList();
        state = items;
        _ref.read(wishlistErrorProvider.notifier).state = null;
      } else {
        _ref.read(wishlistErrorProvider.notifier).state =
            response.message.isNotEmpty
                ? response.message
                : 'Failed to load favorites';
      }
    } catch (e) {
      if (!mounted) return;
      _ref.read(wishlistErrorProvider.notifier).state = e.toString();
    } finally {
      if (mounted) {
        _ref.read(wishlistLoadingProvider.notifier).state = false;
      }
    }
  }

  /// Toggles favorite for a WishlistItemModel
  Future<bool> toggleFavorite(WishlistItemModel item) async {
    return toggleBranchFavorite(
      branchId: item.id,
      categoryId: item.categoryKey,
      itemFallback: item,
    );
  }

  /// Adds a branch to favorites if not already bookmarked; removes it if already present.
  /// POST /api/user/favorites/toggle
  Future<bool> toggleBranchFavorite({
    required String branchId,
    required String categoryId,
    WishlistItemModel? itemFallback,
  }) async {
    final cleanBranchId = branchId.trim();
    final cleanCategory = normalizeCategorySlug(categoryId);
    if (cleanBranchId.isEmpty) return false;
    final toggleKey = '${cleanCategory}_$cleanBranchId';

    // Prevent duplicate requests while in flight for this specific service & branch
    if (_pendingToggles.contains(toggleKey)) {
      return isFavorite(cleanBranchId, cleanCategory);
    }
    _pendingToggles.add(toggleKey);

    final wasFav = isFavorite(cleanBranchId, cleanCategory);
    final previousState = List<WishlistItemModel>.from(state);
    final targetCat = normalizeCategorySlug(cleanCategory);
    final targetUniqueId = '${targetCat}_$cleanBranchId';

    // Optimistic UI state update (scoped strictly to target branch AND category)
    if (wasFav) {
      state = state
          .where((i) =>
              i.uniqueId != targetUniqueId &&
              !(i.id == cleanBranchId &&
                  normalizeCategorySlug(i.categoryKey) == targetCat))
          .toList();
    } else if (itemFallback != null) {
      state = [...state, itemFallback.copyWith(isFavorite: true)];
    }

    try {
      final response = await _repository.toggleFavorite(
        branchId: cleanBranchId,
        categoryId: cleanCategory,
      );

      if (response.success) {
        if (response.isFavorite) {
          if (!state.any((i) =>
              i.uniqueId == targetUniqueId ||
              (i.id == cleanBranchId &&
                  normalizeCategorySlug(i.categoryKey) == targetCat))) {
            final newItem = itemFallback ??
                WishlistItemModel.fromFavorite(
                  FavoriteItemModel(
                    id: 0,
                    branchId: cleanBranchId,
                    categoryId: cleanCategory,
                    branchName: 'Service Branch',
                    address: '',
                  ),
                );
            state = [...state, newItem.copyWith(isFavorite: true)];
          }
        } else {
          state = state
              .where((i) =>
                  i.uniqueId != targetUniqueId &&
                  !(i.id == cleanBranchId &&
                      normalizeCategorySlug(i.categoryKey) == targetCat))
              .toList();
        }
        return response.isFavorite;
      } else {
        // API returned success == false -> Rollback to previous state
        state = previousState;
        return wasFav;
      }
    } catch (e) {
      // Network/request error -> Rollback to previous state
      state = previousState;
      return wasFav;
    } finally {
      _pendingToggles.remove(toggleKey);
    }
  }

  void remove(String targetId) {
    state = state
        .where((i) => i.id != targetId && i.uniqueId != targetId)
        .toList();
  }

  void add(WishlistItemModel item) {
    if (!isFavorite(item.uniqueId) && !isFavorite(item.id, item.categoryKey)) {
      state = [...state, item.copyWith(isFavorite: true)];
    }
  }
}

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, List<WishlistItemModel>>((ref) {
  final repository = ref.watch(wishlistRepositoryProvider);
  return WishlistNotifier(repository, ref);
});

final isBranchFavoriteProvider =
    Provider.family<bool, String>((ref, branchId) {
  final items = ref.watch(wishlistProvider);
  final clean = branchId.trim();
  return items.any((i) =>
      i.id == clean ||
      i.uniqueId == clean ||
      i.uniqueId.endsWith('_$clean'));
});

final isServiceFavoriteProvider =
    Provider.family<bool, ({String branchId, String categorySlug})>((ref, arg) {
  final items = ref.watch(wishlistProvider);
  final cleanBranch = arg.branchId.trim();
  final cleanCategory = WishlistNotifier.normalizeCategorySlug(arg.categorySlug);
  final targetUniqueId = '${cleanCategory}_$cleanBranch';
  return items.any((i) =>
      i.uniqueId == targetUniqueId ||
      (i.id == cleanBranch &&
          WishlistNotifier.normalizeCategorySlug(i.categoryKey) == cleanCategory));
});

final userFavoritesRawProvider =
    FutureProvider<List<FavoriteItemModel>>((ref) async {
  final repo = ref.watch(wishlistRepositoryProvider);
  final res = await repo.fetchUserFavorites();
  return res.data;
});
