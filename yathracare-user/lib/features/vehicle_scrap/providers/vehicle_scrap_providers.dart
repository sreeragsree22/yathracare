import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/vehicle_scrap/data/vehicle_scrap_repository.dart';

final vehicleScrapRepositoryProvider = Provider<VehicleScrapRepository>((ref) {
  return VehicleScrapRepository();
});

class VehicleScrapServicesNotifier extends StateNotifier<List<VehicleScrapModel>> {
  final VehicleScrapRepository repository;

  VehicleScrapServicesNotifier(this.repository,
      {List<VehicleScrapModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<VehicleScrapModel> services) {
    state = services;
  }

  void toggleFavorite(String id) {
    state = [
      for (final service in state)
        if (service.id == id)
          service.copyWith(isAvailable: service.isAvailable)
        else
          service
    ];
  }
}

final vehicleScrapServicesProvider =
    StateNotifierProvider<VehicleScrapServicesNotifier, List<VehicleScrapModel>>((ref) {
  final repo = ref.watch(vehicleScrapRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('vehicle_scrap'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toVehicleScrapModel()).toList(),
    orElse: () => const <VehicleScrapModel>[],
  );
  return VehicleScrapServicesNotifier(repo, initialServices: items);
});

final vehicleScrapFilterCategoryProvider = StateProvider<String>((ref) => 'Nearby');
final vehicleScrapSearchQueryProvider = StateProvider<String>((ref) => '');
