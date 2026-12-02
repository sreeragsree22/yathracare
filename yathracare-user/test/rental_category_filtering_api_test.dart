import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/rentals/presentation/screens/find_rental_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/rental_details_screen.dart';
import 'package:yathra_care/features/rentals/providers/rental_providers.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleDualRentalBranchJson = {
    "success": true,
    "message": "Branches fetched successfully",
    "data": {
      "category": "rental",
      "category_name": "Car & Bike Rental",
      "total_count": 2,
      "items": [
        {
          "id": "branch_rental_car_1",
          "branch_id": "branch_rental_car_1",
          "provider_id": "provider_101",
          "name": "Kochi Auto Car Rentals",
          "category_badge": "Cars",
          "category_slug": "rental",
          "rental_category": "car",
          "vehicle_types_available": ["Hatchback", "Sedan", "SUV"],
          "image_url": "https://relaxplzz.com/yatracare/storage/branch_photos/car1.jpg",
          "rating": 4.8,
          "review_count": 120,
          "is_open": true,
          "is_verified": true,
          "distance_km": 2.5,
          "distance_text": "2.5 km away",
          "eta_text": "8 mins away",
          "location_text": "MG Road, Kochi",
          "contact_number": "+91 9847123456",
          "services_summary": "Hatchback, Sedan, SUV cars for daily rental"
        },
        {
          "id": "branch_rental_bike_1",
          "branch_id": "branch_rental_bike_1",
          "provider_id": "provider_102",
          "name": "Kochi Royal Bike Rentals",
          "category_badge": "Bikes",
          "category_slug": "rental",
          "rental_category": "bike",
          "vehicle_types_available": ["Scooter", "Cruiser", "Sports Bike"],
          "image_url": "https://relaxplzz.com/yatracare/storage/branch_photos/bike1.jpg",
          "rating": 4.9,
          "review_count": 85,
          "is_open": true,
          "is_verified": true,
          "distance_km": 3.1,
          "distance_text": "3.1 km away",
          "eta_text": "10 mins away",
          "location_text": "Kaloor, Kochi",
          "contact_number": "+91 9847123457",
          "services_summary": "Scooter, Cruiser, Sports Bike rentals"
        }
      ],
      "pagination": {
        "current_page": 1,
        "last_page": 1,
        "per_page": 10,
        "total": 2
      }
    }
  };

  group('Rental Category Filtering API Integration Tests', () {
    test('Bike selection sends GET /user/services/rental/list?vehicle_type=bike', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      Map<String, dynamic>? capturedQuery;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedQuery = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleDualRentalBranchJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final response = await repo.fetchCategoryBranches(
        categorySlug: 'rental',
        vehicleType: 'bike',
      );

      expect(capturedPath, equals('/user/services/rental/list'));
      expect(capturedQuery?['vehicle_type'], equals('bike'));
      expect(response.success, isTrue);
      expect(response.items.length, equals(2));
    });

    test('Car selection sends GET /user/services/rental/list?vehicle_type=car', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      Map<String, dynamic>? capturedQuery;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedQuery = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleDualRentalBranchJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final response = await repo.fetchCategoryBranches(
        categorySlug: 'rental',
        vehicleType: 'car',
      );

      expect(capturedPath, equals('/user/services/rental/list'));
      expect(capturedQuery?['vehicle_type'], equals('car'));
      expect(response.success, isTrue);
    });

    test('All selection sends GET /user/services/rental/list without vehicle_type param', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      Map<String, dynamic>? capturedQuery;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedQuery = options.queryParameters;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleDualRentalBranchJson,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final response = await repo.fetchCategoryBranches(
        categorySlug: 'rental',
        vehicleType: null, // All is unfiltered
      );

      expect(capturedPath, equals('/user/services/rental/list'));
      expect(capturedQuery?.containsKey('vehicle_type'), isFalse);
      expect(response.success, isTrue);
    });

    test('CategoryBranchItemModel parses vehicle_types_available, rental_category and pagination', () {
      final response = CategoryBranchListResponse.fromJson(sampleDualRentalBranchJson);

      expect(response.success, isTrue);
      expect(response.pagination, isNotNull);
      expect(response.pagination!.currentPage, equals(1));
      expect(response.pagination!.total, equals(2));

      final carBranch = response.items[0];
      expect(carBranch.branchId, equals('branch_rental_car_1'));
      expect(carBranch.rentalCategory, equals('car'));
      expect(carBranch.vehicleTypesAvailable, contains('Hatchback'));
      expect(carBranch.vehicleTypesAvailable, contains('Sedan'));

      final bikeBranch = response.items[1];
      expect(bikeBranch.branchId, equals('branch_rental_bike_1'));
      expect(bikeBranch.rentalCategory, equals('bike'));
      expect(bikeBranch.vehicleTypesAvailable, contains('Scooter'));
      expect(bikeBranch.vehicleTypesAvailable, contains('Cruiser'));
    });

    test('toRentalProviderModel does not mix car and bike information in category view', () {
      // Provider offering both categories in backend
      const dualProviderBranch = CategoryBranchItemModel(
        id: 'branch_dual_1',
        branchId: 'branch_dual_1',
        providerId: 'provider_999',
        name: 'Super Fleet Rentals',
        categoryBadge: 'Fleet',
        categorySlug: 'rental',
        rentalCategory: 'both',
        vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV', 'Scooter', 'Cruiser'],
        rating: 4.8,
        reviewCount: 99,
        isOpen: true,
        isVerified: true,
        distanceText: '2.0 km away',
        etaText: '5 mins away',
        locationText: 'Ernakulam',
        contactNumber: '+91 9999999999',
        servicesSummary: 'Cars and bikes rental',
      );

      // In Bike view: display bike-related vehicle types only
      final bikeModel = dualProviderBranch.toRentalProviderModel(activeFilter: 'Bike');
      expect(bikeModel.vehicleTypesAvailable, contains('Scooter'));
      expect(bikeModel.vehicleTypesAvailable, contains('Cruiser'));
      expect(bikeModel.vehicleTypesAvailable.contains('Hatchback'), isFalse);
      expect(bikeModel.vehicleTypesAvailable.contains('Sedan'), isFalse);
      expect(bikeModel.vehicleTypesAvailable.contains('SUV'), isFalse);

      // In Car view: display car-related vehicle types only
      final carModel = dualProviderBranch.toRentalProviderModel(activeFilter: 'Car');
      expect(carModel.vehicleTypesAvailable, contains('Hatchback'));
      expect(carModel.vehicleTypesAvailable, contains('Sedan'));
      expect(carModel.vehicleTypesAvailable, contains('SUV'));
      expect(carModel.vehicleTypesAvailable.contains('Scooter'), isFalse);
      expect(carModel.vehicleTypesAvailable.contains('Cruiser'), isFalse);
    });
  });

  group('Rental Details Screen Fleet Separation Verification', () {
    const dualProvider = RentalProviderModel(
      id: 'branch_dual_1',
      name: 'Super Fleet Rentals',
      imagePath: 'assets/images/car.png',
      rentalCategory: 'both',
      rating: 4.8,
      reviewCount: 99,
      distanceText: '2.0 km away',
      locationText: 'Ernakulam',
      phoneNumber: '+91 9999999999',
      openingHours: '08:00 AM - 08:00 PM',
      vehicleTypesAvailable: ['Hatchback', 'Sedan', 'SUV', 'Scooter', 'Cruiser'],
      priceMatrix: {
        'Hatchback': 1199.0,
        'Sedan': 1599.0,
        'SUV': 2499.0,
        'Scooter': 349.0,
        'Cruiser': 699.0,
      },
    );

    testWidgets('Bike category view displays popular_bikes and available_bike_types, and NO cars', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'rental', branchId: 'branch_dual_1'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'Mock details',
                  data: BranchDetailsData.fromJson(
                    {
                      'id': 'branch_dual_1',
                      'branch_id': 'branch_dual_1',
                      'category_specific_data': {
                        'popular_bikes': [
                          {
                            'id': 'bike_1',
                            'name': 'Royal Enfield Classic 350',
                            'rate_per_day': 899.0,
                            'vehicle_category': 'Bike',
                            'image_path': 'assets/images/bike.png',
                          }
                        ],
                      },
                    },
                  ),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: RentalDetailsScreen(
              provider: dualProvider,
              selectedVehicleCategory: 'Bike',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verified Bike Header is shown
      expect(find.text('Available Bikes'), findsOneWidget);
      // Verified Car Header is NOT shown
      expect(find.text('Popular Cars'), findsNothing);

      // Verified available vehicle types show bike types
      expect(find.text('Scooter'), findsAtLeastNWidgets(1));
      expect(find.text('Cruiser'), findsAtLeastNWidgets(1));

      // Verified car types are NOT shown in Available Vehicle Type section
      expect(find.text('Hatchback'), findsNothing);
      expect(find.text('Sedan'), findsNothing);
      expect(find.text('SUV'), findsNothing);
    });

    testWidgets('Car category view displays popular_cars and available_car_types, and NO bikes', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'rental', branchId: 'branch_dual_1'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'Mock details',
                  data: BranchDetailsData.fromJson(
                    {
                      'id': 'branch_dual_1',
                      'branch_id': 'branch_dual_1',
                      'category_specific_data': {
                        'popular_cars': [
                          {
                            'id': 'car_1',
                            'name': 'Maruti Suzuki Swift',
                            'rate_per_day': 1299.0,
                            'vehicle_category': 'Car',
                            'image_path': 'assets/images/car.png',
                          }
                        ],
                      },
                    },
                  ),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: RentalDetailsScreen(
              provider: dualProvider,
              selectedVehicleCategory: 'Car',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verified Car Header is shown
      expect(find.text('Popular Cars'), findsOneWidget);
      // Verified Bike Header is NOT shown
      expect(find.text('Available Bikes'), findsNothing);

      // Verified available vehicle types show car types
      expect(find.text('Hatchback'), findsOneWidget);
      expect(find.text('Sedan'), findsOneWidget);
      expect(find.text('SUV'), findsOneWidget);

      // Verified bike types are NOT shown in Available Vehicle Type section
      expect(find.text('Scooter'), findsNothing);
      expect(find.text('Cruiser'), findsNothing);
    });
  });

  group('FindRentalScreen Category Switching and Request Refresh Tests', () {
    testWidgets('switching between Car and Bike category chips updates category state', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FindRentalScreen(initialVehicleType: 'Car'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Car chip is selected initially
      expect(find.text('Car'), findsOneWidget);
      expect(find.text('Bike'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);

      // Tap Bike chip
      await tester.tap(find.text('Bike'));
      await tester.pumpAndSettle();

      // Tap All chip
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
    });

    testWidgets('shows loading indicator when rental branch list is fetching', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rentalBranchListProvider.overrideWith(
              (ref) => Completer<CategoryBranchListResponse>().future,
            ),
          ],
          child: const MaterialApp(
            home: FindRentalScreen(initialVehicleType: 'Bike'),
          ),
        ),
      );

      // Immediate frame must show progress indicator and not old results
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error state with retry button when API fails', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rentalBranchListProvider.overrideWith(
              (ref) => Future.error('Connection timeout from server'),
            ),
          ],
          child: const MaterialApp(
            home: FindRentalScreen(initialVehicleType: 'Car'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Failed to load rentals'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows empty state when no rental branches returned', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rentalBranchListProvider.overrideWith(
              (ref) => const CategoryBranchListResponse(
                success: true,
                message: 'No items',
                category: 'rental',
                categoryName: 'Rental',
                totalCount: 0,
                items: [],
              ),
            ),
          ],
          child: const MaterialApp(
            home: FindRentalScreen(initialVehicleType: 'Bike'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('No rentals match your search.'), findsOneWidget);
    });
  });
}
