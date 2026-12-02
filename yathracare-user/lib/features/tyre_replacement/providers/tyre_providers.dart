import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/tyre_replacement/data/tyre_repository.dart';

final tyreRepositoryProvider = Provider<TyreRepository>((ref) {
  return TyreRepository();
});

final tyreSearchQueryProvider = StateProvider<String>((ref) => '');
final tyreCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class TyreServicesNotifier extends StateNotifier<List<TyreServiceModel>> {
  final TyreRepository _repository;

  TyreServicesNotifier(this._repository,
      {List<TyreServiceModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<TyreServiceModel> services) {
    state = services;
  }

  void refresh() {
    state = _repository.getMockTyreServices();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final tyreServicesProvider =
    StateNotifierProvider<TyreServicesNotifier, List<TyreServiceModel>>((ref) {
  final repository = ref.watch(tyreRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('tyre_repair'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toTyreServiceModel()).toList(),
    orElse: () => const <TyreServiceModel>[],
  );
  return TyreServicesNotifier(repository, initialServices: items);
});
