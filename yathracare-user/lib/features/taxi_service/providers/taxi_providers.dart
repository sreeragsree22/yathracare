import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/taxi_service/data/taxi_repository.dart';

final taxiRepositoryProvider = Provider<TaxiRepository>((ref) {
  return TaxiRepository();
});

final taxiSearchQueryProvider = StateProvider<String>((ref) => '');
final taxiCategoryFilterProvider = StateProvider<String>((ref) => 'Nearby');

final taxiListProvider = Provider<List<TaxiModel>>((ref) {
  final branchResponseAsync = ref.watch(categoryBranchListProvider('taxi_service'));
  return branchResponseAsync.maybeWhen(
    data: (res) => res.items.map((item) => item.toTaxiModel()).toList(),
    orElse: () => const [],
  );
});

final taxiPartnerProvider = Provider.family<TaxiPartnerModel, String>((ref, partnerId) {
  final repository = ref.watch(taxiRepositoryProvider);
  return repository.getMockTaxiPartner(partnerId);
});
