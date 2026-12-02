import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/parking/data/models/parking_spot_model.dart';
import 'package:yathra_care/features/parking/data/parking_repository.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  return ParkingRepository();
});

class ParkingSpotsNotifier extends StateNotifier<List<ParkingSpotModel>> {
  ParkingSpotsNotifier({List<ParkingSpotModel> initialSpots = const []})
      : super(initialSpots);

  void setSpots(List<ParkingSpotModel> spots) {
    state = spots;
  }

  void toggleFavorite(String id) {
    state = [
      for (final spot in state)
        if (spot.id == id)
          spot.copyWith(isFavorite: !spot.isFavorite)
        else
          spot,
    ];
  }
}

final parkingSpotsProvider =
    StateNotifierProvider<ParkingSpotsNotifier, List<ParkingSpotModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('parking'));
  final spots = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toParkingSpotModel()).toList(),
    orElse: () => const <ParkingSpotModel>[],
  );
  return ParkingSpotsNotifier(initialSpots: spots);
});
