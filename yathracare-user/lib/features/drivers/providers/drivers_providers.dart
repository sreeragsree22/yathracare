import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';
import 'package:yathra_care/features/drivers/data/drivers_repository.dart';

final driversRepositoryProvider = Provider<DriversRepository>((ref) {
  return DriversRepository();
});

final driversSearchQueryProvider = StateProvider<String>((ref) => '');
final driversCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class DriversNotifier extends StateNotifier<List<DriverModel>> {
  final DriversRepository _repository;

  DriversNotifier(this._repository) : super(_repository.getMockDrivers());

  void refresh() {
    state = _repository.getMockDrivers();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final driversServicesProvider =
    StateNotifierProvider<DriversNotifier, List<DriverModel>>((ref) {
  final repository = ref.watch(driversRepositoryProvider);
  return DriversNotifier(repository);
});
