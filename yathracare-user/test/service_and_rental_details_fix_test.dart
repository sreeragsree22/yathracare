import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/rentals/data/models/rental_car_model.dart';
import 'package:yathra_care/features/rentals/data/models/rental_provider_model.dart';
import 'package:yathra_care/features/rentals/presentation/screens/rental_details_screen.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/presentation/widgets/category_detail_sections_widget.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  group('Service Details - CategorySpecificSection filtering', () {
    testWidgets(
      'excludes brands_supported and vehicles_supported from Details card',
      (tester) async {
        final categorySpecificData = <String, dynamic>{
          'brands_supported': ['Honda', 'Toyota'],
          'vehicles_supported': ['Two Wheeler', 'Four Wheeler'],
          'supported_brands': ['Suzuki'],
          'supported_vehicles': ['SUV'],
          'service_radius': '15km',
        };

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => SingleChildScrollView(
                  child: CategoryDetailSectionsWidget.buildCategorySpecificSection(
                    context,
                    categorySpecificData,
                    excludedKeys: const {
                      'brands_supported',
                      'vehicles_supported',
                      'supported_brands',
                      'supported_vehicles',
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.text('Details'), findsOneWidget);
        expect(find.text('Service Radius'), findsOneWidget);
        expect(find.text('15km'), findsOneWidget);
        expect(find.text('Brands Supported'), findsNothing);
        expect(find.text('Vehicles Supported'), findsNothing);
        expect(find.text('Supported Brands'), findsNothing);
        expect(find.text('Supported Vehicles'), findsNothing);
      },
    );
  });

  group('RentalCarModel.fromJson', () {
    test('parses rate_per_day, vehicle_category, and does not fabricate fallback price or fuelType', () {
      final car = RentalCarModel.fromJson({
        'id': 'c1',
        'name': 'Swift',
        'rate_per_day': 1500,
        'vehicle_category': 'Hatchback',
      });
      expect(car.name, 'Swift');
      expect(car.pricePerDay, 1500.0);
      expect(car.category, 'Hatchback');
      expect(car.fuelType, '');

      final carNoPrice = RentalCarModel.fromJson({
        'id': 'c2',
        'name': 'Innova',
      });
      expect(carNoPrice.pricePerDay, 0.0);
      expect(carNoPrice.fuelType, '');
    });
  });

  group('RentalDetailsScreen - Languages Known & Popular Cars API mapping', () {
    const baseProvider = RentalProviderModel(
      id: 'branch_rental_1',
      name: 'Test Rentals',
      imagePath: 'assets/images/car.png',
      rating: 4.5,
      reviewCount: 10,
      distanceText: '1.2 km',
      locationText: 'TVM',
      phoneNumber: '+91 99999 00000',
      openingHours: '09:00 AM - 08:00 PM',
      etaText: '5 mins',
      isOpen: true,
      vehicleTypesAvailable: ['Hatchback', 'SUV'],
      priceMatrix: {},
      deliveryAvailable: true,
      photoCount: 1,
      languagesKnown: [],
    );

    testWidgets(
      'displays languages_known and popular_rental_cars from API category_specific_data',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              categoryBranchDetailsProvider(
                (categorySlug: 'rental', branchId: 'branch_rental_1'),
              ).overrideWith(
                (ref) => Future.value(
                  BranchDetailsResponse(
                    success: true,
                    message: 'OK',
                    data: BranchDetailsData.fromJson({
                      'id': 'branch_rental_1',
                      'branch_id': 'branch_rental_1',
                      'name': 'Test Rentals',
                      'category_specific_data': {
                        'languages_known': ['English', 'Malayalam', 'Hindi'],
                        'car_rental': {
                          'popular_rental_cars': ['Maruti Swift', 'Toyota Innova'],
                        },
                      },
                    }),
                  ),
                ),
              ),
            ],
            child: const MaterialApp(
              home: RentalDetailsScreen(
                provider: baseProvider,
                selectedVehicleCategory: 'Car',
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Languages Known'), findsOneWidget);
        expect(find.text('English, Malayalam, Hindi'), findsOneWidget);
        expect(find.text('Popular Cars'), findsOneWidget);
        expect(find.text('Maruti Swift'), findsOneWidget);
        expect(find.text('Toyota Innova'), findsOneWidget);
      },
    );

    testWidgets(
      'hides Languages Known and Popular Cars when API does not return them (no mock fallback)',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              categoryBranchDetailsProvider(
                (categorySlug: 'rental', branchId: 'branch_rental_1'),
              ).overrideWith(
                (ref) => Future.value(
                  BranchDetailsResponse(
                    success: true,
                    message: 'OK',
                    data: BranchDetailsData.fromJson({
                      'id': 'branch_rental_1',
                      'branch_id': 'branch_rental_1',
                      'name': 'Test Rentals',
                      'category_specific_data': {},
                    }),
                  ),
                ),
              ),
            ],
            child: const MaterialApp(
              home: RentalDetailsScreen(
                provider: baseProvider,
                selectedVehicleCategory: 'Car',
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Languages Known'), findsNothing);
        expect(find.text('Popular Cars'), findsNothing);
      },
    );
  });
}
