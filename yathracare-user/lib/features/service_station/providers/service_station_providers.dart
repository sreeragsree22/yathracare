import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/service_station/data/models/service_station_model.dart';
import 'package:yathra_care/features/service_station/data/service_station_repository.dart';

final serviceStationRepositoryProvider = Provider<ServiceStationRepository>((ref) {
  return ServiceStationRepository();
});

final serviceStationSearchQueryProvider = StateProvider<String>((ref) => '');
final serviceStationCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class ServiceStationsNotifier extends StateNotifier<List<ServiceStationModel>> {
  final ServiceStationRepository _repository;

  ServiceStationsNotifier(this._repository,
      {List<ServiceStationModel> initialStations = const []})
      : super(initialStations);

  void setStations(List<ServiceStationModel> stations) {
    state = stations;
  }

  void refresh() {
    state = _repository.getMockServiceStations();
  }

  void toggleFavorite(String stationId) {
    state = [
      for (final s in state)
        if (s.id == stationId) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final serviceStationsProvider =
    StateNotifierProvider<ServiceStationsNotifier, List<ServiceStationModel>>((ref) {
  final repository = ref.watch(serviceStationRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('service_station'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toServiceStationModel()).toList(),
    orElse: () => const <ServiceStationModel>[],
  );
  return ServiceStationsNotifier(repository, initialStations: items);
});
