import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/presentation/screens/services_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/find_rental_screen.dart';
import 'package:yathra_care/features/rentals/providers/rental_providers.dart';
import 'package:yathra_care/features/vehicle_details/presentation/screens/vehicle_detailing_details_screen.dart';
import 'package:yathra_care/features/vehicle_details/providers/vehicle_details_providers.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Vehicle Detailing Working Days and Hours Verification', () {
    test('BranchTimingsModel defaults to empty strings without fabricating Mon-Sun', () {
      const timings = BranchTimingsModel();
      expect(timings.workingDays, isEmpty);
      expect(timings.workingHours, isEmpty);

      final fromEmptyJson = BranchTimingsModel.fromJson(null);
      expect(fromEmptyJson.workingDays, isEmpty);
      expect(fromEmptyJson.workingHours, isEmpty);
    });

    test('BranchTimingsModel parses actual API working days and hours', () {
      final fromJson = BranchTimingsModel.fromJson({
        'working_days': 'Mon - Sat',
        'working_hours': '08:30 AM - 07:30 PM',
        'closes_at_text': 'Closes at 07:30 PM',
      });
      expect(fromJson.workingDays, equals('Mon - Sat'));
      expect(fromJson.workingHours, equals('08:30 AM - 07:30 PM'));
      expect(fromJson.closesAtText, equals('Closes at 07:30 PM'));
    });

    test('BranchDetailsData extracts working days and hours from root and category_specific_data', () {
      final fromRootJson = BranchDetailsData.fromJson({
        'id': 'vd_1',
        'branch_id': 'vd_1',
        'name': 'Speed Detailing Studio',
        'working_days': 'Tuesday - Sunday',
        'working_hours': '09:00 AM - 08:00 PM',
      });
      expect(fromRootJson.timings.workingDays, equals('Tuesday - Sunday'));
      expect(fromRootJson.timings.workingHours, equals('09:00 AM - 08:00 PM'));

      final fromCatData = BranchDetailsData.fromJson({
        'id': 'vd_2',
        'branch_id': 'vd_2',
        'name': 'Gloss Works',
        'category_specific_data': {
          'working_days': 'Monday - Friday',
          'working_hours': '10:00 AM - 06:00 PM',
        },
      });
      expect(fromCatData.timings.workingDays, equals('Monday - Friday'));
      expect(fromCatData.timings.workingHours, equals('10:00 AM - 06:00 PM'));
    });

    test('CategoryBranchItemModel parses and maps workingDays and workingHours to VehicleDetailModel', () {
      final item = CategoryBranchItemModel.fromJson({
        'id': 'vd_item_1',
        'branch_id': 'vd_item_1',
        'name': 'Elite Car Detailing',
        'working_days': 'Mon - Sat',
        'working_hours': '08:00 AM - 08:00 PM',
      });

      expect(item.workingDays, equals('Mon - Sat'));
      expect(item.workingHours, equals('08:00 AM - 08:00 PM'));

      final detailModel = item.toVehicleDetailModel();
      expect(detailModel.workingDays, equals('Mon - Sat'));
      expect(detailModel.workingHours, equals('08:00 AM - 08:00 PM'));
    });

    testWidgets('VehicleDetailingDetailsScreen displays API working days and working hours', (tester) async {
      final branchItem = CategoryBranchItemModel.fromJson({
        'id': 'branch_vd_100',
        'branch_id': 'branch_vd_100',
        'name': 'Speed Ceramic Studio',
        'working_days': 'Mon - Sat',
        'working_hours': '08:00 AM - 07:00 PM',
      });

      final detailModel = branchItem.toVehicleDetailModel();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vehicleDetailsServicesProvider.overrideWith(
              (ref) => VehicleDetailsNotifier(
                ref.read(vehicleDetailsRepositoryProvider),
                initialServices: [detailModel],
              ),
            ),
            categoryBranchDetailsProvider(
              (categorySlug: 'vehicle_detailing', branchId: 'branch_vd_100'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'Success',
                  data: BranchDetailsData.fromJson({
                    'id': 'branch_vd_100',
                    'branch_id': 'branch_vd_100',
                    'name': 'Speed Ceramic Studio',
                    'timings': {
                      'working_days': 'Mon - Sat',
                      'working_hours': '08:00 AM - 07:00 PM',
                      'closes_at_text': 'Closes at 07:00 PM',
                    },
                  }),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: VehicleDetailingDetailsScreen(serviceId: 'branch_vd_100'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Working Days'), findsOneWidget);
      expect(find.text('Mon - Sat'), findsOneWidget);
      expect(find.text('Working Hours'), findsOneWidget);
      expect(find.text('08:00 AM - 07:00 PM'), findsOneWidget);
    });
  });

  group('Service Listing Search Placeholder Verification', () {
    testWidgets('ServicesScreen search bar hintText is exactly "Search"', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final searchTextField = find.byType(TextField);
      expect(searchTextField, findsOneWidget);
      final textFieldWidget = tester.widget<TextField>(searchTextField);
      expect(textFieldWidget.decoration?.hintText, equals('Search'));
    });
  });

  group('Rental Listing Filters and Zero-Mock Verification', () {
    const carOnlyBranch = CategoryBranchItemModel(
      id: 'car_1',
      branchId: 'car_1',
      providerId: 'p_1',
      name: 'Kochi Fast Car Rentals',
      categoryBadge: 'Cars',
      categorySlug: 'rental',
      rentalCategory: 'car',
      vehicleTypesAvailable: ['Hatchback', 'Sedan'],
      rating: 4.8,
      reviewCount: 50,
      isOpen: true,
      isVerified: true,
      distanceText: '2 km away',
      etaText: '5 mins',
      locationText: 'Kochi',
      contactNumber: '9999999991',
      servicesSummary: 'Cars for rent',
    );

    const bikeOnlyBranch = CategoryBranchItemModel(
      id: 'bike_1',
      branchId: 'bike_1',
      providerId: 'p_2',
      name: 'Kochi Speed Bike Rentals',
      categoryBadge: 'Bikes',
      categorySlug: 'rental',
      rentalCategory: 'bike',
      vehicleTypesAvailable: ['Scooter', 'Cruiser'],
      rating: 4.7,
      reviewCount: 40,
      isOpen: true,
      isVerified: true,
      distanceText: '3 km away',
      etaText: '8 mins',
      locationText: 'Kochi',
      contactNumber: '9999999992',
      servicesSummary: 'Bikes for rent',
    );

    const dualBranch = CategoryBranchItemModel(
      id: 'dual_1',
      branchId: 'dual_1',
      providerId: 'p_3',
      name: 'All Wheels Fleet Rentals',
      categoryBadge: 'Fleet',
      categorySlug: 'rental',
      rentalCategory: 'both',
      vehicleTypesAvailable: ['Hatchback', 'Scooter'],
      rating: 4.9,
      reviewCount: 60,
      isOpen: true,
      isVerified: true,
      distanceText: '1 km away',
      etaText: '3 mins',
      locationText: 'Kochi',
      contactNumber: '9999999993',
      servicesSummary: 'Cars and bikes for rent',
    );

    test('offersCar and offersBike correctly classify rental providers', () {
      expect(carOnlyBranch.offersCar, isTrue);
      expect(carOnlyBranch.offersBike, isFalse);

      expect(bikeOnlyBranch.offersCar, isFalse);
      expect(bikeOnlyBranch.offersBike, isTrue);

      expect(dualBranch.offersCar, isTrue);
      expect(dualBranch.offersBike, isTrue);
    });

    test('isEligibleForRentalFilter enforces exact category filter', () {
      // "All" shows both car and bike
      expect(carOnlyBranch.isEligibleForRentalFilter('All'), isTrue);
      expect(bikeOnlyBranch.isEligibleForRentalFilter('All'), isTrue);
      expect(dualBranch.isEligibleForRentalFilter('All'), isTrue);

      // "Car" filter only includes car providers
      expect(carOnlyBranch.isEligibleForRentalFilter('Car'), isTrue);
      expect(dualBranch.isEligibleForRentalFilter('Car'), isTrue);
      expect(bikeOnlyBranch.isEligibleForRentalFilter('Car'), isFalse);

      // "Bike" filter only includes bike providers
      expect(bikeOnlyBranch.isEligibleForRentalFilter('Bike'), isTrue);
      expect(dualBranch.isEligibleForRentalFilter('Bike'), isTrue);
      expect(carOnlyBranch.isEligibleForRentalFilter('Bike'), isFalse);
    });

    test('toRentalProviderModel does not fabricate mock vehicle types when empty', () {
      const emptyBranch = CategoryBranchItemModel(
        id: 'empty_1',
        branchId: 'empty_1',
        providerId: 'p_empty',
        name: 'Empty Types Rental',
        categoryBadge: 'Rental',
        categorySlug: 'rental',
        vehicleTypesAvailable: [],
        rating: 4.0,
        reviewCount: 5,
        isOpen: true,
        isVerified: true,
        distanceText: '5 km away',
        etaText: '15 mins',
        locationText: 'Kochi',
        contactNumber: '9999999990',
        servicesSummary: '',
      );

      final carFiltered = emptyBranch.toRentalProviderModel(activeFilter: 'Car');
      expect(carFiltered.vehicleTypesAvailable, isEmpty);

      final bikeFiltered = emptyBranch.toRentalProviderModel(activeFilter: 'Bike');
      expect(bikeFiltered.vehicleTypesAvailable, isEmpty);

      final allFiltered = emptyBranch.toRentalProviderModel(activeFilter: 'All');
      expect(allFiltered.vehicleTypesAvailable, isEmpty);
    });

    testWidgets('FindRentalScreen filter chips accurately filter providers', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rentalBranchListProvider.overrideWith(
              (ref) => Future.value(
                const CategoryBranchListResponse(
                  success: true,
                  message: 'Success',
                  category: 'rental',
                  categoryName: 'Rental',
                  totalCount: 3,
                  items: [carOnlyBranch, bikeOnlyBranch, dualBranch],
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: FindRentalScreen(initialVehicleType: 'All'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // In "All", all 3 providers should be visible
      expect(find.text('Kochi Fast Car Rentals'), findsOneWidget);
      expect(find.text('Kochi Speed Bike Rentals'), findsOneWidget);
      expect(find.text('All Wheels Fleet Rentals'), findsOneWidget);

      // Switch to "Car": only car providers visible, bike-only is excluded
      await tester.tap(find.text('Car'));
      await tester.pumpAndSettle();

      expect(find.text('Kochi Fast Car Rentals'), findsOneWidget);
      expect(find.text('All Wheels Fleet Rentals'), findsOneWidget);
      expect(find.text('Kochi Speed Bike Rentals'), findsNothing);

      // Switch to "Bike": only bike providers visible, car-only is excluded
      await tester.tap(find.text('Bike'));
      await tester.pumpAndSettle();

      expect(find.text('Kochi Speed Bike Rentals'), findsOneWidget);
      expect(find.text('All Wheels Fleet Rentals'), findsOneWidget);
      expect(find.text('Kochi Fast Car Rentals'), findsNothing);
    });
  });
}
