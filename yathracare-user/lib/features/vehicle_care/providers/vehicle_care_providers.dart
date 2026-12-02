import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/vehicle_care/data/models/vehicle_care_model.dart';
import 'package:yathra_care/features/vehicle_care/data/vehicle_care_repository.dart';

final vehicleCareRepositoryProvider = Provider<VehicleCareRepository>((ref) {
  return VehicleCareRepository();
});

final vehicleCareSearchQueryProvider = StateProvider<String>((ref) => '');
final vehicleCareCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class VehicleCareNotifier extends StateNotifier<List<VehicleCareModel>> {
  final VehicleCareRepository _repository;

  VehicleCareNotifier(this._repository,
      {List<VehicleCareModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<VehicleCareModel> services) {
    state = services;
  }

  void refresh() {
    state = _repository.getMockVehicleCareServices();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final vehicleCareServicesProvider =
    StateNotifierProvider<VehicleCareNotifier, List<VehicleCareModel>>((ref) {
  final repository = ref.watch(vehicleCareRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('vehicle_care'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toVehicleCareModel()).toList(),
    orElse: () => const <VehicleCareModel>[],
  );
  return VehicleCareNotifier(repository, initialServices: items);
});
