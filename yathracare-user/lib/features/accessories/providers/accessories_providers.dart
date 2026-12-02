import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/accessories/data/accessories_repository.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final accessoriesRepositoryProvider = Provider<AccessoriesRepository>((ref) {
  return AccessoriesRepository();
});

class AccessoryShopsNotifier extends StateNotifier<List<AccessoryShopModel>> {
  AccessoryShopsNotifier({List<AccessoryShopModel> initialShops = const []})
      : super(initialShops);

  void setShops(List<AccessoryShopModel> shops) {
    state = shops;
  }

  void toggleFavorite(String id) {
    state = [
      for (final shop in state)
        if (shop.id == id)
          shop.copyWith(isFavorite: !shop.isFavorite)
        else
          shop,
    ];
  }
}

final accessoryShopsProvider =
    StateNotifierProvider<AccessoryShopsNotifier, List<AccessoryShopModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('accessories'));
  final shops = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toAccessoryShopModel()).toList(),
    orElse: () => const <AccessoryShopModel>[],
  );
  return AccessoryShopsNotifier(initialShops: shops);
});
