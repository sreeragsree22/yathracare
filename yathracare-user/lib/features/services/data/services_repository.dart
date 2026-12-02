import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/data/models/service_category_model.dart';
import 'package:yathra_care/features/services/data/service_category_ordering.dart';

class ServicesRepository {
  final DioClient dioClient;

  ServicesRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  Future<CategoryBranchListResponse> fetchCategoryBranches({
    required String categorySlug,
    double? latitude,
    double? longitude,
    double radiusKm = 30.0,
    String? search,
    String? sortBy = 'distance',
    String? vehicleType,
    int? page,
    int? perPage,
  }) async {
    final endpoint = ApiEndpoints.categoryBranches(categorySlug);
    final Map<String, dynamic> queryParams = {
      'radius_km': radiusKm,
      if (sortBy != null && sortBy.isNotEmpty) 'sort_by': sortBy,
      if (vehicleType != null && vehicleType.trim().isNotEmpty)
        'vehicle_type': vehicleType.trim().toLowerCase(),
      if (page != null) 'page': page,
      if (perPage != null) 'per_page': perPage,
    };
    if (latitude != null &&
        latitude != 0.0 &&
        longitude != null &&
        longitude != 0.0) {
      queryParams['latitude'] = latitude;
      queryParams['longitude'] = longitude;
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    debugPrint(
        '-------------------- [CATEGORY LISTING API REQUEST] --------------------');
    debugPrint('🌐 [CategoryListingRequest] Category: $categorySlug');
    debugPrint('📍 [CategoryListingRequest] Endpoint: $endpoint');
    debugPrint('📋 [CategoryListingRequest] Query Params: $queryParams');
    debugPrint(
        '------------------------------------------------------------------------');

    try {
      final response = await dioClient.client.get(
        endpoint,
        queryParameters: queryParams,
      );

      final statusCode = response.statusCode ?? 200;
      final rawData = response.data;
      final Map<String, dynamic> dataMap = (rawData is Map<String, dynamic>)
          ? rawData
          : <String, dynamic>{'success': false, 'data': rawData};

      final result = CategoryBranchListResponse.fromJson(dataMap);

      debugPrint(
          '-------------------- [CATEGORY LISTING API RESPONSE] -------------------');
      debugPrint(
          '✅ [CategoryListingResponse] Category: ${result.category} (${result.categoryName}) | HTTP $statusCode');
      debugPrint(
          '📊 [CategoryListingResponse] Total Count: ${result.totalCount}, Items Received: ${result.items.length}');
      if (result.userLocation != null) {
        debugPrint(
            '📍 [CategoryListingResponse] User Location: lat=${result.userLocation!.latitude}, lng=${result.userLocation!.longitude}');
      } else {
        debugPrint('📍 [CategoryListingResponse] User Location: null');
      }
      for (int i = 0; i < result.items.length; i++) {
        final it = result.items[i];
        debugPrint(
            '  [#${i + 1}] branch_id: "${it.branchId}", name: "${it.name}", dist: "${it.distanceText}" (km: ${it.distanceKm ?? 'null'}), img: ${it.imageUrl ?? 'null'}');
      }
      debugPrint(
          '------------------------------------------------------------------------');

      return result;
    } catch (e, stack) {
      debugPrint(
          '--------------------- [CATEGORY LISTING API ERROR] ---------------------');
      debugPrint('❌ [CategoryListingError] Category: $categorySlug');
      debugPrint('⚠️ [CategoryListingError] Error: $e\n$stack');
      debugPrint(
          '------------------------------------------------------------------------');
      return CategoryBranchListResponse(
        success: false,
        message: e.toString(),
        category: categorySlug,
        categoryName: categorySlug,
        totalCount: 0,
        items: const [],
      );
    }
  }

  Future<BranchDetailsResponse> fetchBranchDetails({
    required String categorySlug,
    required String branchId,
    double? latitude,
    double? longitude,
  }) async {
    final endpoint = ApiEndpoints.branchDetails(categorySlug, branchId);
    final Map<String, dynamic> queryParams = {};
    if (latitude != null &&
        latitude != 0.0 &&
        longitude != null &&
        longitude != 0.0) {
      queryParams['latitude'] = latitude;
      queryParams['longitude'] = longitude;
    }

    // ignore: avoid_print
    print(
        '-------------------- [BRANCH DETAILS API REQUEST] --------------------');
    // ignore: avoid_print
    print('🌐 [BranchDetailsRequest] Category: $categorySlug | Branch: $branchId');
    // ignore: avoid_print
    print('📍 [BranchDetailsRequest] Endpoint: $endpoint');
    // ignore: avoid_print
    print('📋 [BranchDetailsRequest] Query Params: $queryParams');
    // ignore: avoid_print
    print(
        '----------------------------------------------------------------------');

    try {
      final response = await dioClient.client.get(
        endpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      final statusCode = response.statusCode ?? 200;
      final rawData = response.data;
      final Map<String, dynamic> dataMap = (rawData is Map<String, dynamic>)
          ? rawData
          : <String, dynamic>{'success': false, 'data': rawData};

      final result = BranchDetailsResponse.fromJson(dataMap);
      final d = result.data;

      // ignore: avoid_print
      print(
          '-------------------- [BRANCH DETAILS API RESPONSE] -------------------');
      // ignore: avoid_print
      print(
          '✅ [BranchDetailsResponse] Category: $categorySlug | Branch: $branchId | HTTP $statusCode');
      if (d != null) {
        // ignore: avoid_print
        print(
            '🏷️ [BranchDetailsResponse] Name: "${d.name}" (Legal: "${d.legalName ?? ''}")');
        // ignore: avoid_print
        print(
            '📍 [BranchDetailsResponse] Location: "${d.location.address}" | Landmark: "${d.location.landmark ?? ''}" | Dist: "${d.location.distanceText}" | ETA: "${d.location.etaText}"');
        // ignore: avoid_print
        print(
            '📞 [BranchDetailsResponse] Phone: "${d.contact.phone}" | WhatsApp: "${d.contact.whatsapp}" | Email: "${d.contact.email}"');
        // ignore: avoid_print
        print(
            '⏰ [BranchDetailsResponse] Timings: "${d.timings.workingHours}" (${d.timings.workingDays}) | Open: ${d.timings.isOpenNow}');
        // ignore: avoid_print
        print(
            '⭐ [BranchDetailsResponse] Rating: ${d.ratingSummary.averageRating} (${d.ratingSummary.reviewCount} reviews)');
        // ignore: avoid_print
        print(
            '👥 [BranchDetailsResponse] Exp: ${d.experienceYears} yrs | Served: ${d.customersServed} customers');
        // ignore: avoid_print
        print('💳 [BranchDetailsResponse] Payments: ${d.paymentMethods}');
        // ignore: avoid_print
        print(
            '🛠️ [BranchDetailsResponse] Services Offered (${d.servicesOffered.length}): ${d.servicesOffered.map((s) => s.name).toList()}');
        // ignore: avoid_print
        print('🚗 [BranchDetailsResponse] Vehicles: ${d.supportedVehicles}');
        // ignore: avoid_print
        print('🚘 [BranchDetailsResponse] Brands: ${d.supportedBrands}');
        // ignore: avoid_print
        print('🗣️ [BranchDetailsResponse] Languages: ${d.languagesKnown}');
        // ignore: avoid_print
        print(
            '📦 [BranchDetailsResponse] CategorySpecificData Keys: ${d.categorySpecificData.keys.toList()}');
        // ignore: avoid_print
        print(
            '💬 [BranchDetailsResponse] Reviews Preview (${d.reviewsPreview.recentReviews.length} total=${d.reviewsPreview.totalReviews}, actual=${d.reviewsPreview.actualReviews.length})');
      } else {
        // ignore: avoid_print
        print('⚠️ [BranchDetailsResponse] Branch Data is null.');
      }
      // ignore: avoid_print
      print(
          '----------------------------------------------------------------------');
      return result;
    } catch (e, stack) {
      // ignore: avoid_print
      print(
          '--------------------- [BRANCH DETAILS API ERROR] ---------------------');
      // ignore: avoid_print
      print('❌ [BranchDetailsError] Category: $categorySlug | Branch: $branchId');
      // ignore: avoid_print
      print('⚠️ [BranchDetailsError] Error: $e\n$stack');
      // ignore: avoid_print
      print(
          '----------------------------------------------------------------------');
      return BranchDetailsResponse(
        success: false,
        message: e.toString(),
        data: null,
      );
    }
  }

  Future<List<ServiceCategoryModel>> fetchServicesCatalog() async {
    debugPrint('🔍 [ServicesRepository] Fetching categories from: ${ApiEndpoints.servicesCategories}');
    try {
      final response =
          await dioClient.client.get(ApiEndpoints.servicesCategories);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        final List<dynamic> list;
        if (data is Map<String, dynamic> && data['data'] is List) {
          list = data['data'] as List<dynamic>;
        } else if (data is List) {
          list = data;
        } else {
          list = [];
        }

        if (list.isNotEmpty) {
          final categories = list
              .map((item) =>
                  ServiceCategoryModel.fromJson(item as Map<String, dynamic>))
              .toList();
          final sorted = ServiceCategoryOrdering.sortCategories(categories);
          debugPrint(
              '✅ [ServicesRepository] Successfully loaded ${sorted.length} categories from API: ${sorted.map((c) => c.id).toList()}');
          return sorted;
        }
      }
      debugPrint('⚠️ [ServicesRepository] Empty or non-list response data. Using central fallback catalog.');
      return getAllServicesCatalog();
    } catch (e, stack) {
      debugPrint('⚠️ [ServicesRepository] Error fetching categories: $e\n$stack');
      debugPrint('⚠️ [ServicesRepository] Using central fallback catalog.');
      return getAllServicesCatalog();
    }
  }

  Future<List<ServiceCategoryModel>> fetchRoadsideServices() async {
    return getMockRoadsideServices();
  }

  Future<List<ServiceCategoryModel>> fetchMaintenanceServices() async {
    return getMockMaintenanceServices();
  }

  /// Central Service Catalog containing all 19 services in designated canonical order:
  /// 1. Workshop, 2. Mechanic, 3. Drivers, 4. Vehicle Care, 5. Parking,
  /// 6. Doorstep Service, 7. Service Station, 8. Fuels, 9. Marketplace,
  /// 10. Vehicle Scrap, 11. Tyre Repair, 12. Towing, 13. Taxi Service,
  /// 14. EV Charging Station, 15. Pollution Check, 16. Accessories,
  /// 17. Rental, 18. Ambulance, 19. Vehicle Detailing
  List<ServiceCategoryModel> getAllServicesCatalog() {
    return const [
      // 1. Workshop
      ServiceCategoryModel(
        id: 'workshop',
        slug: 'workshop',
        name: 'Workshop',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/workshop.png',
        imagePath: AppImages.allWorkshop,
        isWorkshop: true,
      ),
      // 2. Mechanic
      ServiceCategoryModel(
        id: 'mechanic',
        slug: 'mechanic',
        name: 'Mechanic',
        serviceType: 'on_demand_mechanic',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/mechanic.png',
        imagePath: AppImages.allMechanic,
      ),
      // 3. Drivers
      ServiceCategoryModel(
        id: 'drivers',
        slug: 'drivers',
        name: 'Drivers',
        serviceType: 'on_demand_driver',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/taxi-driver.png',
        imagePath: AppImages.allDrivers,
      ),
      // 4. Vehicle Care
      ServiceCategoryModel(
        id: 'vehicle_care',
        slug: 'vehicle_care',
        name: 'Vehicle Care',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/vehicle_care.png',
        imagePath: AppImages.allVehicleCare,
      ),
      // 5. Parking
      ServiceCategoryModel(
        id: 'parking',
        slug: 'parking',
        name: 'Parking',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/parking.png',
        imagePath: AppImages.allParking,
      ),
      // 6. Doorstep Service
      ServiceCategoryModel(
        id: 'doorstep_service',
        slug: 'doorstep_service',
        name: 'Doorstep Service',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/doorstep.png',
        imagePath: AppImages.allDoorstep,
      ),
      // 7. Service Station
      ServiceCategoryModel(
        id: 'service_station',
        slug: 'service_station',
        name: 'Service Station',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/service%20station.png',
        imagePath: AppImages.allServiceStation,
      ),
      // 8. Fuels
      ServiceCategoryModel(
        id: 'fuel',
        slug: 'fuel',
        name: 'Fuels',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/fuel.png',
        imagePath: AppImages.allFuel,
      ),
      // 9. Marketplace
      ServiceCategoryModel(
        id: 'market_place',
        slug: 'market_place',
        name: 'Marketplace',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/trade.png',
        imagePath: AppImages.allMarketplace,
        iconSize: 64.0,
      ),
      // 10. Vehicle Scrap
      ServiceCategoryModel(
        id: 'vehicle_scrap',
        slug: 'vehicle_scrap',
        name: 'Vehicle Scrap',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/vehicle_scrap.png',
        imagePath: AppImages.vehicleScrap,
        iconSize: 68.0,
      ),
      // 11. Tyre Repair
      ServiceCategoryModel(
        id: 'tyre_repair',
        slug: 'tyre_repair',
        name: 'Tyre Repair',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/tyre%20repair.png',
        imagePath: AppImages.allTyreRepair,
      ),
      // 12. Towing
      ServiceCategoryModel(
        id: 'towing',
        slug: 'towing',
        name: 'Towing',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/towing.png',
        imagePath: AppImages.allTowing,
      ),
      // 13. Taxi Service
      ServiceCategoryModel(
        id: 'taxi_service',
        slug: 'taxi_service',
        name: 'Taxi Service',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/taxi%20service.png',
        imagePath: AppImages.allTaxiService,
      ),
      // 14. EV Charging Station
      ServiceCategoryModel(
        id: 'ev_charging',
        slug: 'ev_charging',
        name: 'EV Charging Station',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/charging-station.png',
        imagePath: AppImages.allEvCharging,
        iconSize: 40.0,
      ),
      // 15. Pollution Check
      ServiceCategoryModel(
        id: 'pollution_check',
        slug: 'pollution_check',
        name: 'Pollution Check',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/vehicle-pollution.png',
        imagePath: AppImages.allPollutionCheck,
        iconSize: 40.0,
      ),
      // 16. Accessories
      ServiceCategoryModel(
        id: 'accessories',
        slug: 'accessories',
        name: 'Accessories',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/accessories.png',
        imagePath: AppImages.allAccessories,
      ),
      // 17. Rental
      ServiceCategoryModel(
        id: 'rental',
        slug: 'rental',
        name: 'Rental',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/rental.png',
        imagePath: AppImages.allRentals,
        isRental: true,
      ),
      // 18. Ambulance
      ServiceCategoryModel(
        id: 'ambulance',
        slug: 'ambulance',
        name: 'Ambulance',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/ambulance.png',
        imagePath: AppImages.allAmbulance,
      ),
      // 19. Vehicle Detailing
      ServiceCategoryModel(
        id: 'vehicle_detailing',
        slug: 'vehicle_detailing',
        name: 'Vehicle Detailing',
        serviceType: 'branch',
        iconUrl: 'https://relaxplzz.com/yatracare/icons/categories/vehicle%20details.png',
        imagePath: AppImages.allVehicleDetails,
      ),
    ];
  }

  List<ServiceCategoryModel> getRentalServices() {
    return const [
      ServiceCategoryModel(
        id: 'rental_car',
        title: 'Car',
        imagePath: AppImages.car,
        isRental: true,
      ),
      ServiceCategoryModel(
        id: 'rental_bike',
        title: 'Bike',
        imagePath: AppImages.bike,
        isRental: true,
      ),
    ];
  }

  List<ServiceCategoryModel> getDemoServices() {
    return const [
      ServiceCategoryModel(
        id: 'demo_car',
        title: 'Car',
        imagePath: AppImages.car,
        isDemo: true,
      ),
      ServiceCategoryModel(
        id: 'demo_bike',
        title: 'Bike',
        imagePath: AppImages.bike,
        isDemo: true,
      ),
      ServiceCategoryModel(
        id: 'demo_bus',
        title: 'Bus',
        imagePath: AppImages.bus,
        isDemo: true,
      ),
      ServiceCategoryModel(
        id: 'demo_truck',
        title: 'Truck',
        imagePath: AppImages.truck,
        isDemo: true,
      ),
    ];
  }

  List<ServiceCategoryModel> getMockRoadsideServices() {
    return const [
      ServiceCategoryModel(
        id: 'tyre_repair',
        title: 'Tyre Repair',
        imagePath: AppImages.allTyreRepair,
      ),
      ServiceCategoryModel(
        id: 'mechanic',
        title: 'Mechanic',
        imagePath: AppImages.allMechanic,
      ),
      ServiceCategoryModel(
        id: 'fuel',
        title: 'Fuel',
        imagePath: AppImages.allFuel,
      ),
      ServiceCategoryModel(
        id: 'doorstep_service',
        title: 'Doorstep Service',
        imagePath: AppImages.allDoorstep,
      ),
      ServiceCategoryModel(
        id: 'ambulance',
        title: 'Ambulance',
        imagePath: AppImages.allAmbulance,
      ),
      ServiceCategoryModel(
        id: 'towing',
        title: 'Towing',
        imagePath: AppImages.serviceCarTowing,
      ),
    ];
  }

  List<ServiceCategoryModel> getMockMaintenanceServices() {
    return const [
      ServiceCategoryModel(
        id: 'workshop',
        title: 'Workshop',
        imagePath: AppImages.allWorkshop,
        isWorkshop: true,
      ),
      ServiceCategoryModel(
        id: 'service_station',
        title: 'Service station',
        imagePath: AppImages.allServiceStation,
      ),
      ServiceCategoryModel(
        id: 'vehicle_care',
        title: 'Vehicle Care',
        imagePath: AppImages.allVehicleCare,
      ),
      ServiceCategoryModel(
        id: 'rental',
        title: 'Rentals',
        imagePath: AppImages.allRentals,
      ),
      ServiceCategoryModel(
        id: 'videos',
        title: 'Videos',
        imagePath: AppImages.allDemoVideos,
      ),
    ];
  }
}
