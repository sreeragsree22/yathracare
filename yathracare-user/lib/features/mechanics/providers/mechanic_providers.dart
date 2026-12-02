import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/mechanics/data/mechanics_repository.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';

final mechanicsRepositoryProvider = Provider<MechanicsRepository>((ref) {
  return MechanicsRepository();
});

final mechanicCategoriesProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final repository = ref.watch(mechanicsRepositoryProvider);
  return repository.fetchMechanicCategories();
});

final selectedMechanicCategoryFilterProvider = StateProvider<String>((ref) => 'All');
final selectedMechanicSortProvider = StateProvider<String>((ref) => 'Nearest');
final selectedVehicleTypeFilterProvider = StateProvider<String?>((ref) => null);

class MechanicsNotifier extends StateNotifier<List<MechanicModel>> {
  final MechanicsRepository _repository;

  MechanicsNotifier(this._repository) : super(_repository.getMockMechanics());

  void refresh() {
    state = _repository.getMockMechanics();
  }

  void toggleFavorite(String mechanicId) {
    state = [
      for (final m in state)
        if (m.id == mechanicId) m.copyWith(isFavorite: !m.isFavorite) else m,
    ];
  }
}

final mechanicsProvider =
    StateNotifierProvider<MechanicsNotifier, List<MechanicModel>>((ref) {
  final repository = ref.watch(mechanicsRepositoryProvider);
  return MechanicsNotifier(repository);
});
