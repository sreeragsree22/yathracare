import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/accessories/data/models/accessory_shop_model.dart';
import 'package:yathra_care/features/accessories/presentation/screens/accessory_details_screen.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  const sampleListResponseJson = {
    "success": true,
    "message": "Branches fetched successfully",
    "data": {
      "category": "workshop",
      "category_name": "Workshop",
      "total_count": 2,
      "user_location": {
        "latitude": 10.10842,
        "longitude": 76.35621
      },
      "items": [
        {
          "id": "branch_1793776544_352",
          "branch_id": "branch_1793776544_352",
          "provider_id": 30,
          "name": "Kalamassery Auto Hub",
          "category_badge": "Workshop",
          "category_slug": "workshop",
          "image_url": "https://relaxplzz.com/yatracare/storage/branch_photos/hub.jpg",
          "rating": 4.8,
          "review_count": 12,
          "is_open": true,
          "is_verified": true,
          "distance_km": 2.45,
          "distance_text": "2.5 km",
          "eta_text": "7 mins",
          "location_text": "Kalamassery, Kochi",
          "contact_number": "+919876543210",
          "services_summary": "Full Service, Oil Change, Brake Repair"
        },
        {
          "id": "branch_1793776544_353",
          "branch_id": "branch_1793776544_353",
          "provider_id": 31,
          "name": "Aluva Express Garage",
          "category_badge": "Workshop",
          "category_slug": "workshop",
          "image_url": null,
          "rating": 4.5,
          "review_count": 8,
          "is_open": false,
          "is_verified": false,
          "distance_km": null,
          "distance_text": "Location unavailable",
          "eta_text": "-- mins",
          "location_text": "Aluva Bypass",
          "contact_number": null,
          "services_summary": "Towing, Diagnostics"
        }
      ]
    }
  };

  group('CategoryBranchListResponse & CategoryBranchItemModel Parsing Tests', () {
    test('parses full JSON response with items and user_location', () {
      final response = CategoryBranchListResponse.fromJson(sampleListResponseJson);

      expect(response.success, isTrue);
      expect(response.category, equals('workshop'));
      expect(response.categoryName, equals('Workshop'));
      expect(response.totalCount, equals(2));
      expect(response.userLocation, isNotNull);
      expect(response.userLocation!.latitude, equals(10.10842));
      expect(response.userLocation!.longitude, equals(76.35621));
      expect(response.items.length, equals(2));

      final first = response.items[0];
      expect(first.id, equals('branch_1793776544_352'));
      expect(first.branchId, equals('branch_1793776544_352'));
      expect(first.providerId, equals('30'));
      expect(first.name, equals('Kalamassery Auto Hub'));
      expect(first.categoryBadge, equals('Workshop'));
      expect(first.categorySlug, equals('workshop'));
      expect(first.imageUrl, equals('https://relaxplzz.com/yatracare/storage/branch_photos/hub.jpg'));
      expect(first.rating, equals(4.8));
      expect(first.reviewCount, equals(12));
      expect(first.isOpen, isTrue);
      expect(first.isVerified, isTrue);
      expect(first.distanceKm, equals(2.45));
      expect(first.distanceText, equals('2.5 km'));
      expect(first.etaText, equals('7 mins'));
      expect(first.locationText, equals('Kalamassery, Kochi'));
      expect(first.contactNumber, equals('+919876543210'));
      expect(first.servicesSummary, equals('Full Service, Oil Change, Brake Repair'));

      final second = response.items[1];
      expect(second.branchId, equals('branch_1793776544_353'));
      expect(second.imageUrl, isNull);
      expect(second.isOpen, isFalse);
      expect(second.isVerified, isFalse);
      expect(second.distanceKm, isNull);
      expect(second.distanceText, equals('Location unavailable'));
      expect(second.contactNumber, isEmpty);
    });

    test('handles empty or malformed JSON gracefully', () {
      final emptyResponse = CategoryBranchListResponse.fromJson(const {});
      expect(emptyResponse.success, isFalse);
      expect(emptyResponse.category, equals(''));
      expect(emptyResponse.totalCount, equals(0));
      expect(emptyResponse.items, isEmpty);
      expect(emptyResponse.userLocation, isNull);
    });

    test('item domain adapters map fields properly for domain screens', () {
      final dataMap = sampleListResponseJson['data']! as Map<String, dynamic>;
      final itemsList = dataMap['items']! as List<dynamic>;
      final item = CategoryBranchItemModel.fromJson(
        itemsList[0] as Map<String, dynamic>,
      );

      // WorkshopModel adapter
      final workshop = item.toWorkshopModel();
      expect(workshop.id, equals('branch_1793776544_352'));
      expect(workshop.name, equals('Kalamassery Auto Hub'));
      expect(workshop.rating, equals(4.8));
      expect(workshop.distanceText, equals('2.5 km'));
      expect(workshop.imagePath, equals(AppImages.workshopManoda));
      expect(workshop.servicesOffered, equals('Full Service, Oil Change, Brake Repair'));

      // FuelStationModel adapter
      final fuel = item.toFuelStationModel();
      expect(fuel.id, equals('branch_1793776544_352'));
      expect(fuel.name, equals('Kalamassery Auto Hub'));
      expect(fuel.isOpen, isTrue);
      expect(fuel.imagePath, equals(AppImages.oil));
      expect(fuel.logoPath, equals(AppImages.oil));

      // TaxiModel adapter
      final taxi = item.toTaxiModel();
      expect(taxi.id, equals('branch_1793776544_352'));
      expect(taxi.name, equals('Kalamassery Auto Hub'));
      expect(taxi.imagePath, equals(AppImages.car));

      // TowingServiceModel adapter
      final towing = item.toTowingServiceModel();
      expect(towing.id, equals('branch_1793776544_352'));
      expect(towing.imagePath, equals(AppImages.towing));

      // RentalProviderModel adapter
      final rental = item.toRentalProviderModel();
      expect(rental.id, equals('branch_1793776544_352'));
      expect(rental.imagePath, equals(AppImages.car));
    });
  });

  group('ServicesRepository.fetchCategoryBranches API Integration Tests', () {
    test('calls correct category endpoint and sends valid query parameters', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedUrl;
      Map<String, dynamic>? capturedQueryParams;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedUrl = options.path;
            capturedQueryParams = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleListResponseJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final response = await repo.fetchCategoryBranches(
        categorySlug: 'workshop',
        latitude: 10.108420,
        longitude: 76.356210,
        radiusKm: 30.0,
        search: 'Kalamassery',
        sortBy: 'distance',
      );

      expect(capturedUrl, contains('/user/services/workshop/list'));
      expect(capturedQueryParams?['latitude'], equals(10.108420));
      expect(capturedQueryParams?['longitude'], equals(76.356210));
      expect(capturedQueryParams?['radius_km'], equals(30.0));
      expect(capturedQueryParams?['search'], equals('Kalamassery'));
      expect(capturedQueryParams?['sort_by'], equals('distance'));

      expect(response.success, isTrue);
      expect(response.items.length, equals(2));
      expect(response.items.first.branchId, equals('branch_1793776544_352'));
    });

    test('omits latitude and longitude when null or 0.0 without blocking', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      Map<String, dynamic>? capturedQueryParams;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedQueryParams = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleListResponseJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      await repo.fetchCategoryBranches(
        categorySlug: 'fuel',
        latitude: null,
        longitude: null,
      );

      expect(capturedQueryParams?.containsKey('latitude'), isFalse);
      expect(capturedQueryParams?.containsKey('longitude'), isFalse);
      expect(capturedQueryParams?['radius_km'], equals(30.0));
      expect(capturedQueryParams?['sort_by'], equals('distance'));
    });

    test('handles API network failure gracefully returning fallback response', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: 'Connection timeout',
                type: DioExceptionType.connectionTimeout,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final response = await repo.fetchCategoryBranches(categorySlug: 'towing');

      expect(response.success, isFalse);
      expect(response.category, equals('towing'));
      expect(response.items, isEmpty);
      expect(response.totalCount, equals(0));
    });
  });

  group('Category Riverpod Providers Integration', () {
    test('categoryBranchesProvider with overrides delivers response to listeners', () async {
      final container = ProviderContainer(
        overrides: [
          categoryBranchesProvider.overrideWith((ref, params) async {
            return CategoryBranchListResponse.fromJson(sampleListResponseJson);
          }),
        ],
      );
      addTearDown(container.dispose);

      const params = CategoryListingParams(categorySlug: 'workshop');
      final res = await container.read(categoryBranchesProvider(params).future);

      expect(res.success, isTrue);
      expect(res.category, equals('workshop'));
      expect(res.items.length, equals(2));
      expect(res.items.first.name, equals('Kalamassery Auto Hub'));
    });
  });

  group('BranchDetailsResponse & fetchBranchDetails Tests', () {
    const sampleDetailsJson = {
      "success": true,
      "message": "Branch details fetched successfully",
      "data": {
        "id": "branch_1793268321_444",
        "branch_id": "branch_1793268321_444",
        "provider_id": 30,
        "category_id": "parking",
        "name": "Metro Parking Hub",
        "thumbnail_url": "https://relaxplzz.com/yatracare/storage/thumbnails/thumb.jpg",
        "photos": [
          "https://relaxplzz.com/yatracare/storage/provider_photos/photo1.jpg",
          "https://relaxplzz.com/yatracare/storage/provider_photos/photo2.jpg"
        ]
      }
    };

    test('parses BranchDetailsResponse with photos and thumbnail_url', () {
      final response = BranchDetailsResponse.fromJson(sampleDetailsJson);
      expect(response.success, isTrue);
      expect(response.message, equals('Branch details fetched successfully'));
      expect(response.data, isNotNull);
      expect(response.data!.branchId, equals('branch_1793268321_444'));
      expect(response.data!.providerId, equals('30'));
      expect(response.data!.categoryId, equals('parking'));
      expect(response.data!.thumbnailUrl, equals('https://relaxplzz.com/yatracare/storage/thumbnails/thumb.jpg'));
      expect(response.data!.photos.length, equals(2));
      expect(response.data!.photos.first, contains('photo1.jpg'));
    });

    test('fetchBranchDetails calls /user/services/{category}/details/{branchId}', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleDetailsJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final details = await repo.fetchBranchDetails(
        categorySlug: 'parking',
        branchId: 'branch_1793268321_444',
      );

      expect(capturedPath, equals('/user/services/parking/details/branch_1793268321_444'));
      expect(details.success, isTrue);
      expect(details.data?.photos.length, equals(2));
    });

    test('fetchBranchDetails handles error gracefully without throwing', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: 'Not found',
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final details = await repo.fetchBranchDetails(
        categorySlug: 'workshop',
        branchId: 'invalid_branch',
      );

      expect(details.success, isFalse);
      expect(details.data, isNull);
    });
  });

  group('Rental Car & Bike Filtering and Mapping Tests', () {
    test('general rental mapping includes both car and bike types', () {
      const generalItem = CategoryBranchItemModel(
        id: 'rental_1',
        branchId: 'branch_rental_1',
        providerId: '30',
        name: 'Kerala Self Drive Rentals',
        categoryBadge: 'Rental',
        categorySlug: 'rental',
        imageUrl: 'https://relaxplzz.com/yatracare/rental.jpg',
        rating: 4.8,
        reviewCount: 20,
        isOpen: true,
        isVerified: true,
        distanceKm: 3.5,
        distanceText: '3.5 km',
        etaText: '10 mins',
        locationText: 'Kochi',
        contactNumber: '9876543210',
        servicesSummary: 'Rental',
      );

      final rentalModel = generalItem.toRentalProviderModel();
      expect(rentalModel.id, equals('branch_rental_1'));
      expect(rentalModel.vehicleTypesAvailable, contains('Hatchback'));
      expect(rentalModel.vehicleTypesAvailable, contains('Bike'));
      expect(rentalModel.vehicleTypesAvailable, contains('Scooter'));
    });

    test('explicit bike rental mapping includes bike types', () {
      const bikeItem = CategoryBranchItemModel(
        id: 'rental_2',
        branchId: 'branch_rental_2',
        providerId: '31',
        name: 'Royal Enfield Bike Rentals',
        categoryBadge: 'Rental',
        categorySlug: 'rental',
        imageUrl: null,
        rating: 4.6,
        reviewCount: 15,
        isOpen: true,
        isVerified: true,
        distanceKm: 5.0,
        distanceText: '5.0 km',
        etaText: '15 mins',
        locationText: 'Fort Kochi',
        contactNumber: '9876543211',
        servicesSummary: 'Bike Rental, Scooter Rental',
      );

      final bikeModel = bikeItem.toRentalProviderModel();
      expect(bikeModel.vehicleTypesAvailable, contains('Scooter'));
      expect(bikeModel.vehicleTypesAvailable, contains('Cruiser'));
      expect(bikeModel.vehicleTypesAvailable, isNot(contains('Hatchback')));
    });

    test('explicit car rental mapping includes car types', () {
      const carItem = CategoryBranchItemModel(
        id: 'rental_3',
        branchId: 'branch_rental_3',
        providerId: '32',
        name: 'City Car Rentals',
        categoryBadge: 'Rental',
        categorySlug: 'rental',
        imageUrl: null,
        rating: 4.7,
        reviewCount: 25,
        isOpen: true,
        isVerified: true,
        distanceKm: 4.0,
        distanceText: '4.0 km',
        etaText: '12 mins',
        locationText: 'Edappally',
        contactNumber: '9876543212',
        servicesSummary: 'Self Drive Cars, Sedan, SUV',
      );

      final carModel = carItem.toRentalProviderModel();
      expect(carModel.vehicleTypesAvailable, contains('Sedan'));
      expect(carModel.vehicleTypesAvailable, contains('SUV'));
      expect(carModel.vehicleTypesAvailable, isNot(contains('Bike')));
    });
  });

  group('Accessories Details - Removal of Services Offered Section', () {
    testWidgets('AccessoryDetailsScreen does not render Services Offered section', (tester) async {
      const sampleShop = AccessoryShopModel(
        id: 'branch_acc_1',
        name: 'Super Car Accessories',
        locationText: 'MG Road, Kochi',
        distanceText: '2.5 km',
        closesAtText: 'Closes at 8:30 PM',
        rating: '4.8',
        reviewCount: '(30)',
        imagePath: 'assets/images/placeholder.png',
        isOpen: true,
        isFavorite: false,
        servicesOffered: ['Seat Covers', 'Audio Systems'],
        workingDays: 'Mon - Sat',
        workingHours: '09:00 AM - 08:30 PM',
        vehicleSupported: ['Two Wheeler / Bike', 'Four Wheeler / Car'],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AccessoryDetailsScreen(shop: sampleShop),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify "Services Offered" is completely removed
      expect(find.text('Services Offered'), findsNothing);
      expect(find.text('Car Accessories'), findsNothing);
      expect(find.text('Alloy Wheel'), findsNothing);

      // Verify other legitimate sections are preserved
      expect(find.text('Brands'), findsOneWidget);
      expect(find.text('Customer Reviews'), findsOneWidget);
    });
  });
}

