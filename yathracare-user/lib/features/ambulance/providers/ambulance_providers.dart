import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final ambulanceSearchQueryProvider = StateProvider<String>((ref) => '');
final ambulanceCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class AmbulanceNotifier extends StateNotifier<List<AmbulanceServiceModel>> {
  AmbulanceNotifier({List<AmbulanceServiceModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<AmbulanceServiceModel> services) {
    state = services;
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final ambulanceServicesProvider =
    StateNotifierProvider<AmbulanceNotifier, List<AmbulanceServiceModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('ambulance'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toAmbulanceServiceModel()).toList(),
    orElse: () => const <AmbulanceServiceModel>[],
  );
  return AmbulanceNotifier(initialServices: items);
});
