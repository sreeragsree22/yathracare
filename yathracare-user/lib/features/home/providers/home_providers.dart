import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/home/data/home_repository.dart';
import 'package:yathra_care/features/home/data/models/home_banner_model.dart';
import 'package:yathra_care/features/home/data/models/service_model.dart';
import 'package:yathra_care/features/home/data/models/vehicle_model.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

final vehiclesProvider = Provider<List<VehicleModel>>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.getVehicleTypes();
});

final servicesProvider = Provider<List<ServiceModel>>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.getServices();
});

final workshopsProvider = Provider<List<WorkshopModel>>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.getPopularWorkshops();
});

final currentTabProvider = StateProvider<int>((ref) => 0);
final searchQueryProvider = StateProvider<String>((ref) => '');

final homeBannersProvider = FutureProvider<List<HomeBannerModel>>((ref) async {
  final repository = ref.watch(homeRepositoryProvider);
  final city = ref.watch(userCurrentCityProvider);
  return repository.fetchBanners(city: city);
});
