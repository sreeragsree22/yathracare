import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/doorstep/data/models/doorstep_service_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final doorstepSearchQueryProvider = StateProvider<String>((ref) => '');
final doorstepCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class DoorstepServicesNotifier extends StateNotifier<List<DoorstepServiceModel>> {
  DoorstepServicesNotifier({List<DoorstepServiceModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<DoorstepServiceModel> services) {
    state = services;
  }

  void toggleFavorite(String serviceId) {
    state = [
      for (final s in state)
        if (s.id == serviceId) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final doorstepServicesProvider =
    StateNotifierProvider<DoorstepServicesNotifier, List<DoorstepServiceModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('doorstep_service'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toDoorstepServiceModel()).toList(),
    orElse: () => const <DoorstepServiceModel>[],
  );
  return DoorstepServicesNotifier(initialServices: items);
});
