import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/workshops/data/workshops_repository.dart';

final workshopsRepositoryProvider = Provider<WorkshopsRepository>((ref) {
  return WorkshopsRepository();
});

final workshopCategoriesProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final repository = ref.watch(workshopsRepositoryProvider);
  return repository.fetchWorkshopCategories();
});

final selectedCategoryFilterProvider = StateProvider<String>((ref) => 'All');
final selectedVehicleTypeFilterProvider = StateProvider<String?>((ref) => null);
final selectedSortProvider = StateProvider<String>((ref) => 'Nearest');

final workshopListProvider = Provider<List<WorkshopModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('workshop'));
  return branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((item) => item.toWorkshopModel()).toList(),
    orElse: () => const [],
  );
});
