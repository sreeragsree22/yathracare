import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/vehicle_details/data/models/vehicle_detail_model.dart';
import 'package:yathra_care/features/vehicle_details/data/vehicle_details_repository.dart';

final vehicleDetailsRepositoryProvider = Provider<VehicleDetailsRepository>((ref) {
  return VehicleDetailsRepository();
});

final vehicleDetailsSearchQueryProvider = StateProvider<String>((ref) => '');
final vehicleDetailsCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class VehicleDetailsNotifier extends StateNotifier<List<VehicleDetailModel>> {
  final VehicleDetailsRepository _repository;

  VehicleDetailsNotifier(this._repository,
      {List<VehicleDetailModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<VehicleDetailModel> services) {
    state = services;
  }

  void refresh() {
    state = _repository.getMockVehicleDetailingServices();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final vehicleDetailsServicesProvider =
    StateNotifierProvider<VehicleDetailsNotifier, List<VehicleDetailModel>>((ref) {
  final repository = ref.watch(vehicleDetailsRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('vehicle_detailing'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toVehicleDetailModel()).toList(),
    orElse: () => const <VehicleDetailModel>[],
  );
  return VehicleDetailsNotifier(repository, initialServices: items);
});
