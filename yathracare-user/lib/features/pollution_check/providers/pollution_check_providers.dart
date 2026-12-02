import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/pollution_check/data/models/pollution_check_model.dart';
import 'package:yathra_care/features/pollution_check/data/pollution_check_repository.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final pollutionCheckRepositoryProvider = Provider<PollutionCheckRepository>((ref) {
  return PollutionCheckRepository();
});

final pollutionCheckSearchQueryProvider = StateProvider<String>((ref) => '');
final pollutionCheckCategoryFilterProvider = StateProvider<String>((ref) => 'All');

class PollutionCheckNotifier extends StateNotifier<List<PollutionCheckModel>> {
  final PollutionCheckRepository _repository;

  PollutionCheckNotifier(this._repository,
      {List<PollutionCheckModel> initialServices = const []})
      : super(initialServices);

  void setServices(List<PollutionCheckModel> services) {
    state = services;
  }

  void refresh() {
    state = _repository.getMockPollutionCheckServices();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final pollutionCheckServicesProvider =
    StateNotifierProvider<PollutionCheckNotifier, List<PollutionCheckModel>>((ref) {
  final repository = ref.watch(pollutionCheckRepositoryProvider);
  final branchResponseAsync = ref.watch(categoryBranchListProvider('pollution_check'));
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((e) => e.toPollutionCheckModel()).toList(),
    orElse: () => const <PollutionCheckModel>[],
  );
  return PollutionCheckNotifier(repository, initialServices: items);
});
