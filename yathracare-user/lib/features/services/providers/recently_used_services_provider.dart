import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/services/data/models/recently_used_item_model.dart';

class RecentlyUsedServicesNotifier extends StateNotifier<List<RecentlyUsedItemModel>> {
  RecentlyUsedServicesNotifier()
      : super([
          RecentlyUsedItemModel(
            id: 'tyrehub_auto_care',
            title: 'TyreHub Auto Care',
            rating: '4.8',
            reviews: '126 reviews',
            location: 'Vengode, Kerala',
            imagePath: AppImages.serviceCentre,
            serviceType: 'workshop',
            visitedAt: DateTime.now().subtract(const Duration(minutes: 10)),
          ),
          RecentlyUsedItemModel(
            id: 'drivex_rentals',
            title: 'DriveX Rentals',
            rating: '4.8',
            reviews: '126 reviews',
            location: 'Vengode, Kerala',
            imagePath: AppImages.car,
            serviceType: 'rental',
            visitedAt: DateTime.now().subtract(const Duration(minutes: 30)),
          ),
        ]);

  /// Records a visited business/item detail page.
  /// Deduplicates existing entry, moves it to top (index 0 - most recent first),
  /// and limits the list to the latest 6 items.
  void recordItemVisit(RecentlyUsedItemModel item) {
    final currentList = List<RecentlyUsedItemModel>.from(state);

    // Remove duplicate entry if present (matching by id or normalized title)
    currentList.removeWhere((existing) =>
        existing.id == item.id ||
        existing.title.trim().toLowerCase() == item.title.trim().toLowerCase());

    // Insert at top (index 0 - most recent first)
    currentList.insert(0, item);

    // Enforce max limit of 6 entries
    if (currentList.length > 6) {
      currentList.removeRange(6, currentList.length);
    }

    state = currentList;
  }

  /// Clears recently viewed items history
  void clearHistory() {
    state = const [];
  }
}

final recentlyUsedServicesProvider =
    StateNotifierProvider<RecentlyUsedServicesNotifier, List<RecentlyUsedItemModel>>((ref) {
  return RecentlyUsedServicesNotifier();
});
