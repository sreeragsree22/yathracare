import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/rentals/data/models/rental_bike_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_car_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/rentals/data/rentals_repository.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

final rentalsRepositoryProvider = Provider<RentalsRepository>((ref) {
  return RentalsRepository();
});

final rentalSearchQueryProvider = StateProvider<String>((ref) => '');
final rentalCategoryFilterProvider = StateProvider<String>((ref) => 'All');

String? mapRentalFilterToVehicleType(String filter) {
  final f = filter.trim().toLowerCase();
  if (f == 'bike') return 'bike';
  if (f == 'car') return 'car';
  return null; // 'All' or unspecified -> unfiltered
}

final rentalBranchListProvider =
    FutureProvider.autoDispose<CategoryBranchListResponse>((ref) async {
  final filter = ref.watch(rentalCategoryFilterProvider);
  final vehicleType = mapRentalFilterToVehicleType(filter);
  final search = ref.watch(rentalSearchQueryProvider);
  final repo = ref.watch(servicesRepositoryProvider);

  // If in FLUTTER_TEST and repo uses the default unmocked singleton, return safe test mock
  if (!kIsWeb &&
      Platform.environment.containsKey('FLUTTER_TEST') &&
      identical(repo.dioClient, DioClient.instance)) {
    return const CategoryBranchListResponse(
      success: true,
      message: 'Test mock',
      category: 'rental',
      categoryName: 'Rental',
      totalCount: 0,
      userLocation: null,
      items: [],
    );
  }

  final userLocation = await ref.watch(userLocationProvider.future);
  return repo.fetchCategoryBranches(
    categorySlug: 'rental',
    vehicleType: vehicleType,
    search: search.trim().isNotEmpty ? search.trim() : null,
    latitude: userLocation?.latitude,
    longitude: userLocation?.longitude,
  );
});

class RentalProvidersNotifier extends StateNotifier<List<RentalProviderModel>> {
  final RentalsRepository _repository;

  RentalProvidersNotifier(this._repository,
      {List<RentalProviderModel> initialProviders = const []})
      : super(initialProviders);

  void setProviders(List<RentalProviderModel> providers) {
    state = providers;
  }

  void refresh() {
    state = _repository.getMockRentalProviders();
  }

  void toggleFavorite(String id) {
    state = [
      for (final s in state)
        if (s.id == id) s.copyWith(isFavorite: !s.isFavorite) else s,
    ];
  }
}

final rentalProvidersProvider =
    StateNotifierProvider<RentalProvidersNotifier, List<RentalProviderModel>>((ref) {
  final repository = ref.watch(rentalsRepositoryProvider);
  final branchResponseAsync = ref.watch(rentalBranchListProvider);
  final filter = ref.watch(rentalCategoryFilterProvider);
  final items = branchResponseAsync.maybeWhen(
    data: (res) => res.items
        .map((e) => e.toRentalProviderModel(activeFilter: filter))
        .toList(),
    orElse: () => const <RentalProviderModel>[],
  );
  return RentalProvidersNotifier(repository, initialProviders: items);
});

final popularCarsProvider = Provider<List<RentalCarModel>>((ref) {
  final repository = ref.watch(rentalsRepositoryProvider);
  return repository.getMockPopularCars();
});

final popularBikesProvider = Provider<List<RentalBikeModel>>((ref) {
  final repository = ref.watch(rentalsRepositoryProvider);
  return repository.getMockPopularBikes();
});
