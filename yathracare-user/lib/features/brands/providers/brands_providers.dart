import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/brands/data/brands_repository.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_model.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

export 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';

final brandsRepositoryProvider = Provider<BrandsRepository>((ref) {
  return BrandsRepository();
});

/// Fetches all active vehicle brands from the backend GET /api/user/brands
final allBrandsProvider = FutureProvider<List<BrandInfoModel>>((ref) async {
  final repo = ref.watch(brandsRepositoryProvider);
  return repo.getBrands();
});

/// Dynamically filters brands from the backend brand list based on search query
final searchBrandsProvider = Provider.family<List<BrandInfoModel>, String>((ref, query) {
  final allBrands = ref.watch(allBrandsProvider).valueOrNull ?? const [];
  if (query.trim().isEmpty) return allBrands;
  final clean = query.trim().toLowerCase();
  return allBrands.where((b) {
    return b.name.toLowerCase().contains(clean) ||
        b.slug.toLowerCase().contains(clean);
  }).toList();
});

/// Tracks the selected brand slug in the home search flow
final homeSelectedBrandSlugProvider = StateProvider<String?>((ref) => null);

class BrandServiceCentresState {
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final BrandInfoModel? brand;
  final List<BrandServiceCentreItem> serviceCentres;
  final BrandPaginationModel pagination;
  final String selectedCategory;
  final String searchQuery;

  const BrandServiceCentresState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.brand,
    this.serviceCentres = const [],
    this.pagination = const BrandPaginationModel(),
    this.selectedCategory = 'all',
    this.searchQuery = '',
  });

  bool get hasMore => pagination.hasMore;

  BrandServiceCentresState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    BrandInfoModel? brand,
    List<BrandServiceCentreItem>? serviceCentres,
    BrandPaginationModel? pagination,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return BrandServiceCentresState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      brand: brand ?? this.brand,
      serviceCentres: serviceCentres ?? this.serviceCentres,
      pagination: pagination ?? this.pagination,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class BrandServiceCentresNotifier extends StateNotifier<BrandServiceCentresState> {
  final Ref _ref;
  final String _brandSlug;

  BrandServiceCentresNotifier(this._ref, this._brandSlug)
      : super(const BrandServiceCentresState()) {
    loadInitial();
  }

  BrandsRepository get _repo => _ref.read(brandsRepositoryProvider);

  Future<void> loadInitial({
    String? category,
    String? search,
  }) async {
    final cat = category ?? state.selectedCategory;
    final q = search ?? state.searchQuery;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      selectedCategory: cat,
      searchQuery: q,
    );

    double? lat;
    double? lng;
    try {
      final loc = _ref.read(userLocationProvider).valueOrNull;
      if (loc != null && loc.isSuccess && loc.latitude != 0.0 && loc.longitude != 0.0) {
        lat = loc.latitude;
        lng = loc.longitude;
      }
    } catch (_) {}

    final response = await _repo.getBrandServiceCentres(
      brandSlug: _brandSlug,
      category: cat,
      latitude: lat,
      longitude: lng,
      search: q,
      page: 1,
      perPage: 15,
    );

    if (response.success) {
      state = state.copyWith(
        isLoading: false,
        clearError: true,
        brand: response.brand,
        serviceCentres: response.serviceCentres,
        pagination: response.pagination,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: response.message ?? 'Failed to load service centres',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    double? lat;
    double? lng;
    try {
      final loc = _ref.read(userLocationProvider).valueOrNull;
      if (loc != null && loc.isSuccess && loc.latitude != 0.0 && loc.longitude != 0.0) {
        lat = loc.latitude;
        lng = loc.longitude;
      }
    } catch (_) {}

    final nextPage = state.pagination.currentPage + 1;
    final response = await _repo.getBrandServiceCentres(
      brandSlug: _brandSlug,
      category: state.selectedCategory,
      latitude: lat,
      longitude: lng,
      search: state.searchQuery,
      page: nextPage,
      perPage: state.pagination.perPage,
    );

    if (response.success) {
      // Append without duplicating existing branch_ids
      final existingIds = state.serviceCentres.map((c) => c.branchId).toSet();
      final newCentres = response.serviceCentres
          .where((c) => !existingIds.contains(c.branchId))
          .toList();

      state = state.copyWith(
        isLoadingMore: false,
        serviceCentres: [...state.serviceCentres, ...newCentres],
        pagination: response.pagination,
      );
    } else {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void setCategory(String category) {
    if (state.selectedCategory == category) return;
    loadInitial(category: category);
  }

  void setSearch(String search) {
    if (state.searchQuery == search) return;
    loadInitial(search: search);
  }

  void refresh() {
    loadInitial();
  }
}

final brandServiceCentresNotifierProvider = StateNotifierProvider.family<
    BrandServiceCentresNotifier, BrandServiceCentresState, String>((ref, brandSlug) {
  return BrandServiceCentresNotifier(ref, brandSlug);
});

// Legacy Providers kept for backward compatibility
final selectedBrandNameProvider = StateProvider<String>((ref) => 'Maruti Suzuki');
final brandServicesCategoryFilterProvider = StateProvider<String>((ref) => 'All');
final brandServicesSearchQueryProvider = StateProvider<String>((ref) => '');

final brandWorkshopsProvider = Provider.family<List<WorkshopModel>, String>((ref, brandName) {
  final repo = ref.watch(brandsRepositoryProvider);
  final searchQuery = ref.watch(brandServicesSearchQueryProvider).toLowerCase();
  final workshops = repo.getBrandWorkshops(brandName);

  return workshops.where((w) {
    if (searchQuery.isEmpty) return true;
    return w.name.toLowerCase().contains(searchQuery) ||
        w.servicesOffered.toLowerCase().contains(searchQuery) ||
        w.locationText.toLowerCase().contains(searchQuery);
  }).toList();
});

final brandServicesProvider = Provider.family<List<BrandServiceModel>, String>((ref, brandName) {
  final repo = ref.watch(brandsRepositoryProvider);
  final searchQuery = ref.watch(brandServicesSearchQueryProvider).toLowerCase();
  final categoryFilter = ref.watch(brandServicesCategoryFilterProvider);
  final services = repo.getBrandServices(brandName);

  return services.where((service) {
    final matchesSearch = searchQuery.isEmpty ||
        service.title.toLowerCase().contains(searchQuery) ||
        service.description.toLowerCase().contains(searchQuery);

    bool matchesCategory = true;
    if (categoryFilter == 'Periodic') {
      matchesCategory = service.title.contains('General') || service.title.contains('Oil');
    } else if (categoryFilter == 'AC & Electrical') {
      matchesCategory = service.title.contains('AC') || service.title.contains('Battery');
    } else if (categoryFilter == 'Brakes & Wheels') {
      matchesCategory = service.title.contains('Brake') || service.title.contains('Wheel');
    } else if (categoryFilter == 'Spa & Body') {
      matchesCategory = service.title.contains('Wash') || service.title.contains('Dent');
    }

    return matchesSearch && matchesCategory;
  }).toList();
});
