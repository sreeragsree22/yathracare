import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/towing/data/towing_repository.dart';

final towingRepositoryProvider = Provider<TowingRepository>((ref) {
  return TowingRepository();
});

final towingSearchQueryProvider = StateProvider<String>((ref) => '');
final towingCategoryFilterProvider = StateProvider<String>((ref) => 'Nearby');

class TowingServicesNotifier extends StateNotifier<List<TowingServiceModel>> {
  final TowingRepository _repository;

  TowingServicesNotifier(this._repository,
      {List<TowingServiceModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<TowingServiceModel> services) {
    state = services;
  }

  void refresh() {
    state = _repository.getMockTowingServices();
  }

  void toggleFavorite(String id) {
    state = [
      for (final service in state)
        if (service.id == id)
          service.copyWith(isFavorite: !service.isFavorite)
        else
          service
    ];
  }
}

final towingServicesProvider =
    StateNotifierProvider<TowingServicesNotifier, List<TowingServiceModel>>((ref) {
  final repository = ref.watch(towingRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('towing'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toTowingServiceModel()).toList(),
    orElse: () => const <TowingServiceModel>[],
  );
  return TowingServicesNotifier(repository, initialServices: items);
});
