import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/doorstep/data/models/doorstep_service_model.dart';
import 'package:yathra_care/features/doorstep/presentation/screens/doorstep_service_details_screen.dart';
import 'package:yathra_care/features/fuel/data/models/fuel_station_model.dart';
import 'package:yathra_care/features/fuel/presentation/screens/fuel_station_details_screen.dart';
import 'package:yathra_care/features/marketplace/data/models/marketplace_item_model.dart';
import 'package:yathra_care/features/marketplace/presentation/screens/marketplace_details_screen.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  group('MarketplaceDetailsScreen fixes', () {
    const item = MarketplaceItemModel(
      id: 'mkt_1',
      name: 'AutoTrust Motors',
      imagePath: 'assets/images/car.png',
      rating: 4.8,
      reviewCount: 20,
      locationText: 'Vengode, TVM',
      distanceText: '2.0 km',
      phoneNumber: '+91 98765 43210',
      openingHours: '',
      sundayHours: '',
      vehicleTypesAvailable: ['Hatchback', 'SUV'],
      aboutText: 'Trusted spare parts.',
      workingDays: '',
      workingHours: '',
    );

    testWidgets('displays API timings under landmark and only one Supported Vehicles section', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'market_place', branchId: 'mkt_1'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: BranchDetailsData.fromJson({
                    'id': 'mkt_1',
                    'branch_id': 'mkt_1',
                    'name': 'AutoTrust Motors',
                    'timings': {
                      'working_days': 'Mon - Sat',
                      'working_hours': '09:00 AM - 08:00 PM',
                      'is_open_now': true,
                      'closes_at_text': 'Closes at 08:00 PM',
                    },
                    'supported_vehicles': ['Four Wheeler', 'Two Wheeler'],
                  }),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: MarketplaceDetailsScreen(item: item),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Working time under landmark
      expect(find.text('Closes at 08:00 PM'), findsOneWidget);
      // Duplicate Available Vehicle Type removed; Supported Vehicles retained once
      expect(find.text('Available Vehicle Type'), findsNothing);
      expect(find.text('Supported Vehicles'), findsOneWidget);
    });
  });

  group('DoorstepServiceDetailsScreen fix', () {
    const service = DoorstepServiceModel(
      id: 'ds_1',
      name: 'QuickDoor Auto',
      rating: 4.7,
      reviewCount: 15,
      etaText: '15 mins',
      distanceText: '1.5 km',
      locationText: 'Kazhakkoottam',
      isOpen: true,
      imagePath: 'assets/images/car.png',
      servicesOffered: ['Full Body Wash'],
      vehicleSupported: ['Four Wheeler'],
      phoneNumber: '+91 98765 43210',
      aboutText: 'Doorstep car care.',
      workingDays: 'Mon - Sun',
      workingHours: '08:00 AM - 08:00 PM',
    );

    testWidgets('displays About Doorstep Service instead of About Service Station', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'doorstep_service', branchId: 'ds_1'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: BranchDetailsData.fromJson({
                    'id': 'ds_1',
                    'branch_id': 'ds_1',
                    'name': 'QuickDoor Auto',
                  }),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: DoorstepServiceDetailsScreen(service: service),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('About Doorstep Service'), findsOneWidget);
      expect(find.text('About Service Station'), findsNothing);
    });
  });

  group('FuelStationDetailsScreen fix', () {
    const station = FuelStationModel(
      id: 'fuel_1',
      name: 'HP Fuel Hub',
      brandLogoPath: 'assets/images/car.png',
      imagePath: 'assets/images/car.png',
      rating: 4.6,
      reviewCount: 40,
      distanceText: '1.0 km',
      locationText: 'Technopark',
      phoneNumber: '+91 98765 43210',
      openingHours: '24 Hours',
      fuelsAvailable: ['Petrol', 'Diesel'],
      fuelPrices: {'Petrol': 107.0, 'Diesel': 96.0},
      amenities: ['Air Filling'],
    );

    testWidgets('does not display Supported Vehicles section even if API returns supported_vehicles', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'fuel', branchId: 'fuel_1'),
            ).overrideWith(
              (ref) => Future.value(
                BranchDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: BranchDetailsData.fromJson({
                    'id': 'fuel_1',
                    'branch_id': 'fuel_1',
                    'name': 'HP Fuel Hub',
                    'supported_vehicles': ['Two Wheeler', 'Four Wheeler'],
                  }),
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            home: FuelStationDetailsScreen(station: station),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Vehicles Supported'), findsNothing);
    });
  });
}
