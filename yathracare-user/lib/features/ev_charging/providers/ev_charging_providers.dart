import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/ev_charging/data/ev_charging_repository.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final evChargingRepositoryProvider = Provider<EvChargingRepository>((ref) {
  return EvChargingRepository();
});

class EvChargingNotifier extends StateNotifier<List<EvChargingStationModel>> {
  final EvChargingRepository _repository;

  EvChargingNotifier(this._repository,
      {List<EvChargingStationModel> initialStations = const []})
      : super(initialStations);

  void setStations(List<EvChargingStationModel> stations) {
    state = stations;
  }

  void refresh() {
    state = _repository.getMockEvChargingStations();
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

final evChargingStationsProvider = StateNotifierProvider<EvChargingNotifier,
    List<EvChargingStationModel>>((ref) {
  final repo = ref.watch(evChargingRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('ev_charging'));
  final stations = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toEvChargingStationModel()).toList(),
    orElse: () => const <EvChargingStationModel>[],
  );
  return EvChargingNotifier(repo, initialStations: stations);
});
