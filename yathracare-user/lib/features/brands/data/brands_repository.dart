import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/constants/app_icons.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_centre_model.dart';
import 'package:yathra_care/features/brands/data/models/brand_service_model.dart';
import 'package:yathra_care/features/home/data/models/workshop_model.dart';

class BrandsRepository {
  final DioClient _dioClient;

  BrandsRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Fetch all vehicle brands using GET /api/user/brands
  Future<List<BrandInfoModel>> getBrands({
    String? search,
    String? vehicleCategory,
  }) async {
    const url = ApiEndpoints.userBrands;
    final queryParams = <String, dynamic>{};

    if (vehicleCategory != null && vehicleCategory.trim().isNotEmpty) {
      queryParams['vehicle_category'] = vehicleCategory.trim();
    }

    debugPrint('-------------------- [BRANDS LIST API REQUEST] --------------------');
    debugPrint('🌐 [BrandsList] Endpoint: $url | Params: $queryParams');

    try {
      final response = await _dioClient.client.get(
        url,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        var list = (data['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(BrandInfoModel.fromJson)
            .toList();

        if (search != null && search.trim().isNotEmpty) {
          final q = search.trim().toLowerCase();
          list = list.where((b) {
            return b.name.toLowerCase().contains(q) ||
                b.slug.toLowerCase().contains(q);
          }).toList();
        }

        debugPrint('✅ [BrandsList] Loaded ${list.length} brands (HTTP ${response.statusCode})');
        return list;
      }
      return const [];
    } catch (e) {
      debugPrint('❌ [BrandsList] Failed to load brands: $e');
      return const [];
    }
  }

  /// Fetch brand service centres using GET /api/user/brands/{brand_slug}/service-centres
  Future<BrandServiceCentresResponse> getBrandServiceCentres({
    required String brandSlug,
    String category = 'all',
    double? latitude,
    double? longitude,
    double radiusKm = 50.0,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    final cleanSlug = brandSlug.trim().toLowerCase();
    final url = ApiEndpoints.brandServiceCentres(cleanSlug);

    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };

    if (category.isNotEmpty && category.toLowerCase() != 'all') {
      queryParams['category'] = category.trim().toLowerCase();
    }

    if (latitude != null &&
        longitude != null &&
        latitude != 0.0 &&
        longitude != 0.0) {
      queryParams['latitude'] = latitude;
      queryParams['longitude'] = longitude;
      queryParams['radius_km'] = radiusKm;
    }

    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    debugPrint('-------------------- [BRAND SERVICE CENTRES API REQUEST] --------------------');
    debugPrint('🌐 [BrandServiceCentres] Brand: $cleanSlug | Cat: $category | Page: $page (per_page: $perPage)');
    debugPrint('📍 [BrandServiceCentres] Endpoint: $url');
    debugPrint('📋 [BrandServiceCentres] Query Params: $queryParams');
    debugPrint('-----------------------------------------------------------------------------');

    try {
      final response = await _dioClient.client.get(
        url,
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = BrandServiceCentresResponse.fromJson(data);
        debugPrint('-------------------- [BRAND SERVICE CENTRES API RESPONSE] -------------------');
        debugPrint('✅ [BrandServiceCentres] Success! Centres: ${parsed.serviceCentres.length} | Total: ${parsed.pagination.total} (HTTP ${response.statusCode})');
        debugPrint('-----------------------------------------------------------------------------');
        return parsed;
      }

      return const BrandServiceCentresResponse(
        success: false,
        message: 'Invalid response format from server',
      );
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to load brand service centres');
      debugPrint('❌ [BrandServiceCentres] Dio Error: $errorMsg (Status: ${e.response?.statusCode})');
      return BrandServiceCentresResponse(
        success: false,
        message: errorMsg,
      );
    } catch (e) {
      debugPrint('❌ [BrandServiceCentres] Unexpected Error: $e');
      return BrandServiceCentresResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
  List<WorkshopModel> getBrandWorkshops(String brandName) {
    return [
      WorkshopModel(
        id: '${brandName.toLowerCase().replaceAll(' ', '_')}_w1',
        name: '$brandName Authorized Service Centre',
        imagePath: AppImages.workshopManoda,
        isVerified: true,
        rating: 4.8,
        reviewCount: 128,
        isOpen: true,
        servicesOffered: 'General Service, Engine, Tyre , Electrical',
        locationText: 'Vengode, TVM',
        distanceText: '2.4 km away',
        etaText: '15-20 mins',
        phoneNumber: '+919876543210',
      ),
      WorkshopModel(
        id: '${brandName.toLowerCase().replaceAll(' ', '_')}_w2',
        name: '$brandName Express Care Hub',
        imagePath: AppImages.workshopManoda,
        isVerified: true,
        rating: 4.6,
        reviewCount: 94,
        isOpen: true,
        servicesOffered: 'AC Repair, Battery, Alignment',
        locationText: 'Venjaramoodu, TVM',
        distanceText: '1.2 km away',
        etaText: '10-15 mins',
        phoneNumber: '+919876543211',
      ),
      WorkshopModel(
        id: '${brandName.toLowerCase().replaceAll(' ', '_')}_w3',
        name: '$brandName Master Workshop',
        imagePath: AppImages.workshopManoda,
        isVerified: true,
        rating: 4.7,
        reviewCount: 110,
        isOpen: true,
        servicesOffered: 'Dent & Paint, Diagnostics, Car Wash & Spa',
        locationText: 'Kazhakkoottam, TVM',
        distanceText: '3.8 km away',
        etaText: '20-25 mins',
        phoneNumber: '+919876543212',
      ),
    ];
  }

  List<BrandServiceModel> getBrandServices(String brandName) {
    return [
      const BrandServiceModel(
        id: '1',
        title: 'General Service',
        description: 'Comprehensive inspection, fluid top-up, air filter change & 40-point health check.',
        iconPath: AppIcons.generalService,
        startingPrice: 2999.0,
        originalPrice: 3499.0,
        durationText: '4 Hours',
        badgeTag: 'Popular',
        rating: 4.9,
        features: [
          'Engine Oil Replacement',
          'Oil Filter Replacement',
          'Air Filter Cleaning',
          '40 Point Checkup',
        ],
      ),
      const BrandServiceModel(
        id: '2',
        title: 'Oil Change',
        description: 'Synthetic engine oil replacement with genuine filter replacement.',
        iconPath: AppIcons.oilChange,
        startingPrice: 1299.0,
        originalPrice: 1599.0,
        durationText: '45 Mins',
        badgeTag: 'Essential',
        rating: 4.8,
        features: [
          'Engine Oil Replacement',
          'Oil Filter Replacement',
          'Fluid Level Check',
        ],
      ),
      const BrandServiceModel(
        id: '3',
        title: 'AC Service',
        description: 'Gas top-up, AC filter cleaning, condenser washing & cooling check.',
        iconPath: AppIcons.acIcon,
        startingPrice: 1499.0,
        originalPrice: 1899.0,
        durationText: '2 Hours',
        badgeTag: 'Best Value',
        rating: 4.7,
        features: [
          'AC Gas Top-Up',
          'Condenser Cleaning',
          'Cabin Filter Clean',
        ],
      ),
      const BrandServiceModel(
        id: '4',
        title: 'Brake Service',
        description: 'Brake pads inspection, disc skimming, fluid top-up & caliper cleaning.',
        iconPath: AppIcons.roentgenTyre,
        startingPrice: 999.0,
        originalPrice: 1299.0,
        durationText: '1.5 Hours',
        badgeTag: 'Safety',
        rating: 4.8,
        features: [
          'Front Brake Pads Cleaning',
          'Rear Brake Shoe Inspection',
          'Brake Fluid Top-Up',
        ],
      ),
      const BrandServiceModel(
        id: '5',
        title: 'Wheel Alignment',
        description: '3D computerized alignment, 4-wheel balancing & tyre rotation.',
        iconPath: AppIcons.tyre,
        startingPrice: 699.0,
        originalPrice: 899.0,
        durationText: '1 Hour',
        badgeTag: null,
        rating: 4.6,
        features: [
          '3D Alignment Check',
          'Wheel Balancing',
          'Tyre Rotation',
        ],
      ),
      const BrandServiceModel(
        id: '6',
        title: 'Battery Replacement',
        description: 'Authorized battery installation with doorstep check & warranty.',
        iconPath: AppIcons.battery,
        startingPrice: 3499.0,
        originalPrice: 3999.0,
        durationText: '30 Mins',
        badgeTag: 'Express',
        rating: 4.9,
        features: [
          'Free Installation',
          'Battery Voltage Check',
          'Old Battery Buyback Option',
        ],
      ),
      const BrandServiceModel(
        id: '7',
        title: 'Dent & Paint',
        description: 'Grade-A DuPont paint, panel straightening & scratch removal.',
        iconPath: AppIcons.roadsideAssistance,
        startingPrice: 1899.0,
        originalPrice: 2299.0,
        durationText: '1 Day',
        badgeTag: 'Quality Guarantee',
        rating: 4.8,
        features: [
          'Color Matching Guarantee',
          '2-Year Paint Warranty',
          'Clear Coat Finish',
        ],
      ),
      const BrandServiceModel(
        id: '8',
        title: 'Engine Diagnostics',
        description: 'Full OBD-II scanner test, sensor diagnostic & electrical troubleshooting.',
        iconPath: AppIcons.engine,
        startingPrice: 799.0,
        originalPrice: 999.0,
        durationText: '1 Hour',
        badgeTag: 'Tech-Check',
        rating: 4.7,
        features: [
          'Computerized OBD Scanning',
          'Error Code Clearing',
          'Health Report Sheet',
        ],
      ),
      const BrandServiceModel(
        id: '9',
        title: 'Car Wash & Spa',
        description: 'Foam wash, interior vacuuming, dashboard polish & tyre dressing.',
        iconPath: AppIcons.carWash,
        startingPrice: 499.0,
        originalPrice: 699.0,
        durationText: '1.5 Hours',
        badgeTag: 'Shine Special',
        rating: 4.9,
        features: [
          'High Pressure Pressure Wash',
          'Deep Interior Vacuuming',
          'Dashboard & Tyre Polish',
        ],
      ),
    ];
  }
}
