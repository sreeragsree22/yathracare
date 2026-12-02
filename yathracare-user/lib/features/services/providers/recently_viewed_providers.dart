import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/data/models/recently_viewed_record.dart';
import 'package:yathra_care/features/services/data/recently_viewed_repository.dart';

final recentlyViewedRepositoryProvider = Provider<RecentlyViewedRepository>((ref) {
  return RecentlyViewedRepository();
});

final recentlyViewedLoadingProvider = StateProvider<bool>((ref) => false);

class RecentlyViewedNotifier extends StateNotifier<List<RecentlyViewedRecord>> {
  final RecentlyViewedRepository _repository;
  final Ref? _ref;

  RecentlyViewedNotifier(this._repository, [this._ref]) : super(const []) {
    Future.microtask(() => loadHistory());
  }

  /// Loads dynamic recently viewed list from the API
  Future<void> loadHistory() async {
    try {
      _ref?.read(recentlyViewedLoadingProvider.notifier).state = true;
      final list = await _repository.fetchRecentlyViewed();
      if (mounted) {
        state = list;
      }
    } catch (e) {
      debugPrint('❌ [RecentlyViewedNotifier] loadHistory error: $e');
    } finally {
      _ref?.read(recentlyViewedLoadingProvider.notifier).state = false;
    }
  }

  /// Records navigation to a service details page (POST /api/user/recently-viewed)
  Future<void> recordView({
    String? branchId,
    String? categoryId,
    String? itemId,
    String? itemType,
  }) async {
    final bId = (branchId != null && branchId.trim().isNotEmpty)
        ? branchId.trim()
        : (itemId?.trim() ?? '');
    final cId = (categoryId != null && categoryId.trim().isNotEmpty)
        ? categoryId.trim()
        : (itemType?.trim() ?? '');

    if (bId.isEmpty) return;

    final success = await _repository.recordView(
      branchId: bId,
      categoryId: cId,
    );

    if (success) {
      await loadHistory();
    }
  }

  /// Clears recently viewed history (DELETE /api/user/recently-viewed)
  Future<void> clearHistory() async {
    state = const [];
    try {
      await _repository.clearRecentlyViewed();
    } catch (e) {
      debugPrint('❌ [RecentlyViewedNotifier] clearHistory error: $e');
    }
  }
}

final recentlyViewedProvider =
    StateNotifierProvider<RecentlyViewedNotifier, List<RecentlyViewedRecord>>((ref) {
  final repo = ref.watch(recentlyViewedRepositoryProvider);
  return RecentlyViewedNotifier(repo, ref);
});
