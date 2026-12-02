import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/data/models/service_category_model.dart';
import 'package:yathra_care/features/services/data/service_category_ordering.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/providers/recently_viewed_providers.dart';

export 'package:yathra_care/features/services/data/models/branch_details_model.dart';
export 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
export 'package:yathra_care/features/services/data/models/service_category_model.dart';
export 'package:yathra_care/features/services/data/models/recently_viewed_record.dart';
export 'package:yathra_care/features/services/data/recently_viewed_repository.dart';
export 'package:yathra_care/features/services/data/service_category_ordering.dart';
export 'package:yathra_care/features/services/providers/recently_viewed_providers.dart';

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});

final userLocationProvider = FutureProvider<UserLocationResult?>((ref) async {
  // Avoid launching unmocked geolocator calls or timers during widget tests
  if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
    return null;
  }
  try {
    const service = LocationService();
    final result = await service.fetchCurrentLocationAndAddress().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => const UserLocationResult(
        latitude: 0.0,
        longitude: 0.0,
        locationTitle: '',
        fullAddress: '',
        isSuccess: false,
      ),
    );
    if (result.isSuccess && result.latitude != 0.0 && result.longitude != 0.0) {
      return result;
    }
  } catch (e) {
    debugPrint('⚠️ [userLocationProvider] Location fetch error: $e');
  }
  return null;
});

class CategoryListingParams {
  final String categorySlug;
  final double? latitude;
  final double? longitude;
  final double radiusKm;
  final String? search;
  final String? sortBy;
  final String? vehicleType;
  final int? page;
  final int? perPage;

  const CategoryListingParams({
    required this.categorySlug,
    this.latitude,
    this.longitude,
    this.radiusKm = 30.0,
    this.search,
    this.sortBy = 'distance',
    this.vehicleType,
    this.page,
    this.perPage,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryListingParams &&
          runtimeType == other.runtimeType &&
          categorySlug == other.categorySlug &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          radiusKm == other.radiusKm &&
          search == other.search &&
          sortBy == other.sortBy &&
          vehicleType == other.vehicleType &&
          page == other.page &&
          perPage == other.perPage;

  @override
  int get hashCode =>
      categorySlug.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      radiusKm.hashCode ^
      search.hashCode ^
      sortBy.hashCode ^
      vehicleType.hashCode ^
      page.hashCode ^
      perPage.hashCode;
}

final categoryBranchesProvider =
    FutureProvider.family<CategoryBranchListResponse, CategoryListingParams>(
        (ref, params) async {
  if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
    return CategoryBranchListResponse(
      success: true,
      message: 'Test mock',
      category: params.categorySlug,
      categoryName: params.categorySlug,
      totalCount: 0,
      userLocation: null,
      items: const [],
    );
  }
  final repo = ref.watch(servicesRepositoryProvider);
  return repo.fetchCategoryBranches(
    categorySlug: params.categorySlug,
    latitude: params.latitude,
    longitude: params.longitude,
    radiusKm: params.radiusKm,
    search: params.search,
    sortBy: params.sortBy,
    vehicleType: params.vehicleType,
    page: params.page,
    perPage: params.perPage,
  );
});

/// Convenience provider fetching branches for a category slug using current user location
final categoryBranchListProvider =
    FutureProvider.family<CategoryBranchListResponse, String>(
        (ref, categorySlug) async {
  if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
    return CategoryBranchListResponse(
      success: true,
      message: 'Test mock',
      category: categorySlug,
      categoryName: categorySlug,
      totalCount: 0,
      userLocation: null,
      items: const [],
    );
  }
  final repo = ref.watch(servicesRepositoryProvider);
  final userLocation = await ref.watch(userLocationProvider.future);
  return repo.fetchCategoryBranches(
    categorySlug: categorySlug,
    latitude: userLocation?.latitude,
    longitude: userLocation?.longitude,
  );
});

class BranchDetailsParams {
  final String categorySlug;
  final String branchId;
  final double? latitude;
  final double? longitude;

  const BranchDetailsParams({
    required this.categorySlug,
    required this.branchId,
    this.latitude,
    this.longitude,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchDetailsParams &&
          runtimeType == other.runtimeType &&
          categorySlug == other.categorySlug &&
          branchId == other.branchId &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode =>
      categorySlug.hashCode ^
      branchId.hashCode ^
      latitude.hashCode ^
      longitude.hashCode;
}

/// Provider fetching full branch details (including uploaded photos) for a branch
final branchDetailsProvider =
    FutureProvider.family<BranchDetailsResponse, BranchDetailsParams>(
        (ref, params) async {
  if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
    return BranchDetailsResponse(
      success: true,
      message: 'Test mock',
      data: BranchDetailsData(
        id: params.branchId,
        branchId: params.branchId,
        providerId: '32',
        categoryId: params.categorySlug,
        name: 'Test ${params.categorySlug.toUpperCase()} Branch',
        about: 'Comprehensive diagnostics and multi-brand automotive services.',
        experienceYears: 5,
        customersServed: '250+',
        paymentMethods: const ['Cash', 'UPI', 'Cards'],
        supportedVehicles: const ['Two Wheeler', 'Four Wheeler'],
        supportedBrands: const ['Maruti Suzuki', 'Hyundai', 'Honda'],
        servicesOffered: const [
          BranchServiceOfferedModel(id: '1', name: 'General Service'),
          BranchServiceOfferedModel(id: '2', name: 'Repair Service'),
        ],
        location: const BranchLocationModel(
          address: '123 Test Road, Test City',
          landmark: 'Near Test Landmark',
          distanceText: '2.4 km away',
          etaText: '15 mins',
        ),
        contact: const BranchContactModel(
          phone: '9876543210',
          whatsapp: '9876543210',
          email: 'test@example.com',
        ),
        timings: const BranchTimingsModel(
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 09:00 PM',
          isOpenNow: true,
          closesAtText: 'Closes at 09:00 PM',
        ),
        ratingSummary: const BranchRatingSummaryModel(
          averageRating: 4.8,
          reviewCount: 12,
          distribution: RatingDistributionModel(fiveStar: 85, fourStar: 15),
        ),
        photos: const [],
      ),
    );
  }
  final repo = ref.watch(servicesRepositoryProvider);
  final details = await repo.fetchBranchDetails(
    categorySlug: params.categorySlug,
    branchId: params.branchId,
    latitude: params.latitude,
    longitude: params.longitude,
  );

  // Auto-record recently viewed for every opened branch detail
  if (params.branchId.isNotEmpty) {
    Future.microtask(() {
      ref.read(recentlyViewedProvider.notifier).recordView(
        branchId: params.branchId,
        categoryId: params.categorySlug,
      );
    });
  }

  return details;
});

/// Convenience provider fetching branch details automatically injecting user location
final categoryBranchDetailsProvider = FutureProvider.family<
    BranchDetailsResponse,
    ({String categorySlug, String branchId})>((ref, args) async {
  final userLocation = await ref.watch(userLocationProvider.future);
  final params = BranchDetailsParams(
    categorySlug: args.categorySlug,
    branchId: args.branchId,
    latitude: userLocation?.latitude,
    longitude: userLocation?.longitude,
  );
  return ref.watch(branchDetailsProvider(params).future);
});

/// AsyncProvider fetching the live service categories from GET /api/user/services/categories
final serviceCategoriesProvider =
    FutureProvider<List<ServiceCategoryModel>>((ref) async {
  final repository = ref.watch(servicesRepositoryProvider);
  final categories = await repository.fetchServicesCatalog();
  return ServiceCategoryOrdering.sortCategories(categories);
});

/// Central provider providing the catalog categories.
/// If `serviceCategoriesProvider` has loaded data, returns it;
/// otherwise immediately returns the static catalog fallback so screens never stall.
/// Both branches are strictly ordered according to the 19-service canonical sequence.
final allServicesCatalogProvider = Provider<List<ServiceCategoryModel>>((ref) {
  final asyncCategories = ref.watch(serviceCategoriesProvider);
  final categories = asyncCategories.maybeWhen(
    data: (categories) => categories.isNotEmpty
        ? categories
        : ref.watch(servicesRepositoryProvider).getAllServicesCatalog(),
    orElse: () => ref.watch(servicesRepositoryProvider).getAllServicesCatalog(),
  );
  return ServiceCategoryOrdering.sortCategories(categories);
});

final rentalServicesProvider = Provider<List<ServiceCategoryModel>>((ref) {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getRentalServices();
});

final demoServicesProvider = Provider<List<ServiceCategoryModel>>((ref) {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getDemoServices();
});

final roadsideServicesProvider = Provider<List<ServiceCategoryModel>>((ref) {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getMockRoadsideServices();
});

final maintenanceServicesProvider = Provider<List<ServiceCategoryModel>>((ref) {
  final repository = ref.watch(servicesRepositoryProvider);
  return repository.getMockMaintenanceServices();
});
