import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/marketplace/data/marketplace_repository.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_vehicle_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepository();
});

final marketplaceSearchQueryProvider = StateProvider<String>((ref) => '');
final marketplaceCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class MarketplaceItemsNotifier extends StateNotifier<List<MarketplaceItemModel>> {
  final MarketplaceRepository repository;

  MarketplaceItemsNotifier(this.repository,
      {List<MarketplaceItemModel> initialItems = const []})
      : super(initialItems);

  void setItems(List<MarketplaceItemModel> items) {
    state = items;
  }

  void toggleFavorite(String id) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(isFavorite: !item.isFavorite)
        else
          item,
    ];
  }
}

final marketplaceItemsProvider =
    StateNotifierProvider<MarketplaceItemsNotifier, List<MarketplaceItemModel>>((ref) {
  final repo = ref.watch(marketplaceRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('market_place'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toMarketplaceItemModel()).toList(),
    orElse: () => const <MarketplaceItemModel>[],
  );
  return MarketplaceItemsNotifier(repo, initialItems: items);
});

final popularMarketplaceVehiclesProvider = Provider<List<MarketplaceVehicleModel>>((ref) {
  final repo = ref.watch(marketplaceRepositoryProvider);
  return repo.getPopularVehicles();
});
