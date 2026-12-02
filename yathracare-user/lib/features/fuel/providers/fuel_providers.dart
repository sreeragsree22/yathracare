import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/fuel/data/fuel_repository.dart';
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  return FuelRepository();
});

final selectedFuelTypeFilterProvider = StateProvider<String>((ref) => 'Petrol');
final selectedFuelSortProvider = StateProvider<String>((ref) => 'Nearest');

class FuelStationsNotifier extends StateNotifier<List<FuelStationModel>> {
  final FuelRepository _repository;

  FuelStationsNotifier(this._repository,
      {List<FuelStationModel> initialStations = const []})
      : super(initialStations);

  void setStations(List<FuelStationModel> stations) {
    state = stations;
  }

  void refresh() {
    state = _repository.getMockFuelStations();
  }

  void toggleFavorite(String stationId) {
    state = [
      for (final s in state)
        if (s.id == stationId) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final fuelStationsProvider =
    StateNotifierProvider<FuelStationsNotifier, List<FuelStationModel>>((ref) {
  final repository = ref.watch(fuelRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('fuel'));
  final stations = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toFuelStationModel()).toList(),
    orElse: () => const <FuelStationModel>[],
  );
  return FuelStationsNotifier(repository, initialStations: stations);
});
