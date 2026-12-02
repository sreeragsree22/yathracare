import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/accessories/presentation/widgets/accessory_shop_card_widget.dart';
import 'package:yathra_care/features/ambulance/data/models/ambulance_service_model.dart';
import 'package:yathra_care/features/ambulance/presentation/screens/ambulance_details_screen.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/ev_charging/presentation/screens/ev_charging_station_details_screen.dart';
import 'package:yathra_care/features/marketplace/presentation/widgets/marketplace_card_widget.dart';
import 'package:yathra_care/features/pollution_check/data/models/pollution_check_model.dart';
import 'package:yathra_care/features/pollution_check/presentation/screens/pollution_check_details_screen.dart';
import 'package:yathra_care/features/rentals/presentation/screens/rental_details_screen.dart';
import 'package:yathra_care/features/rentals/presentation/widgets/rental_card_widget.dart';
import 'package:yathra_care/features/services/data/models/branch_details_model.dart';
import 'package:yathra_care/features/services/data/models/category_branch_item_model.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/taxi_service/data/models/taxi_model.dart';
import 'package:yathra_care/features/taxi_service/presentation/screens/taxi_details_screen.dart';
import 'package:yathra_care/features/towing/data/models/towing_service_model.dart';
import 'package:yathra_care/features/towing/presentation/screens/towing_service_details_screen.dart';
import 'package:yathra_care/features/tyre_replacement/data/models/tyre_service_model.dart';
import 'package:yathra_care/features/tyre_replacement/presentation/screens/tyre_replacement_details_screen.dart';

void main() {
  group('Listing Card Timings Mapping & Display', () {
    final branchItem = CategoryBranchItemModel.fromJson({
      'id': 'b1',
      'branch_id': 'b1',
      'name': 'Test Branch',
      'rating': 4.5,
      'review_count': 12,
      'is_open': true,
      'location_text': 'TVM',
      'distance_text': '1.5 km',
      'working_days': 'Mon - Sat',
      'working_hours': '09:00 AM - 08:00 PM',
      'closes_at_text': 'Closes at 08:00 PM',
    });

    testWidgets('MarketplaceCardWidget displays mapped working hours', (tester) async {
      final item = branchItem.toMarketplaceItemModel();
      expect(item.openingHours, '09:00 AM - 08:00 PM');

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MarketplaceCardWidget(item: item, onTap: () {}),
            ),
          ),
        ),
      );
      expect(find.text('09:00 AM - 08:00 PM'), findsOneWidget);
    });

    testWidgets('RentalCardWidget displays mapped closesAtText', (tester) async {
      final provider = branchItem.toRentalProviderModel();
      expect(provider.closesAtText, 'Closes at 08:00 PM');

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: RentalCardWidget(
                provider: provider,
                onTapCall: () {},
                onTapView: () {},
                onTapFavorite: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('Closes at 08:00 PM'), findsOneWidget);
    });

    testWidgets('AccessoryShopCardWidget displays mapped closesAtText', (tester) async {
      final shop = branchItem.toAccessoryShopModel();
      expect(shop.closesAtText, 'Closes at 08:00 PM');

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: AccessoryShopCardWidget(
                shop: shop,
                onTap: () {},
                onTapCall: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('Closes at 08:00 PM'), findsOneWidget);
    });
  });

  group('Hide Generic Supported Vehicles & Brands on Non-Applicable Categories', () {
    BranchDetailsResponse makeResponse(String id) {
      return BranchDetailsResponse(
        success: true,
        message: 'OK',
        data: BranchDetailsData.fromJson({
          'id': id,
          'branch_id': id,
          'name': 'Test $id',
          'supported_vehicles': ['Two Wheeler', 'Four Wheeler'],
          'supported_brands': ['Honda', 'Maruti Suzuki'],
          'category_specific_data': {
            'supported_tyre_brands': ['MRF', 'CEAT'],
          },
        }),
      );
    }

    testWidgets('TyreReplacementDetailsScreen hides generic sections but keeps Supported Tyre Brands', (tester) async {
      const service = TyreServiceModel(
        id: 'tyre_1',
        name: 'Tyre Hub',
        logoPath: 'assets/images/car.png',
        imagePath: 'assets/images/car.png',
        rating: 4.5,
        reviewCount: 10,
        distanceText: '1 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '09:00 AM - 08:00 PM',
        priceStartsFrom: 100,
        servicesOffered: ['Wheel Alignment'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'tyre_repair', branchId: 'tyre_1'),
            ).overrideWith((ref) async => makeResponse('tyre_1')),
          ],
          child: const MaterialApp(
            home: TyreReplacementDetailsScreen(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Vehicle Brands'), findsNothing);
      expect(find.text('Supported Tyre Brands'), findsOneWidget);
      expect(find.text('MRF'), findsOneWidget);
    });

    testWidgets('TowingServiceDetailsScreen hides Supported Vehicles and Supported Brands', (tester) async {
      const service = TowingServiceModel(
        id: 'tow_1',
        name: 'Fast Tow',
        rating: 4.5,
        reviewCount: 10,
        etaText: '10 mins',
        distanceText: '2 km',
        locationText: 'TVM',
        isOpen: true,
        imagePath: 'assets/images/car.png',
        servicesOffered: ['Flatbed Towing'],
        vehicleSupported: ['Four Wheeler'],
        phoneNumber: '+91 99999 00000',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'towing', branchId: 'tow_1'),
            ).overrideWith((ref) async => makeResponse('tow_1')),
          ],
          child: const MaterialApp(
            home: TowingServiceDetailsScreen(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vehicles Supported'), findsNothing);
      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Brands'), findsNothing);
    });

    testWidgets('EvChargingStationDetailsScreen hides Supported Vehicles and Supported Brands', (tester) async {
      const station = EvChargingStationModel(
        id: 'ev_1',
        name: 'EV Charge',
        imagePath: 'assets/images/car.png',
        rating: 4.5,
        reviewCount: 10,
        distanceText: '1 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '24 Hours',
        totalSlots: 4,
        availableSlots: 2,
        chargerTypes: ['CCS2'],
        amenities: ['WiFi'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'ev_charging', branchId: 'ev_1'),
            ).overrideWith((ref) async => makeResponse('ev_1')),
          ],
          child: const MaterialApp(
            home: EvChargingStationDetailsScreen(station: station),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Brands'), findsNothing);
    });

    testWidgets('PollutionCheckDetailsScreen hides Supported Vehicles and Supported Brands', (tester) async {
      const service = PollutionCheckModel(
        id: 'pol_1',
        name: 'PUC Center',
        imagePath: 'assets/images/car.png',
        rating: 4.5,
        reviewCount: 10,
        distanceText: '1 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '09:00 AM - 06:00 PM',
        vehicleTypesSupported: ['Car', 'Bike'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'pollution_check', branchId: 'pol_1'),
            ).overrideWith((ref) async => makeResponse('pol_1')),
          ],
          child: const MaterialApp(
            home: PollutionCheckDetailsScreen(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Brands'), findsNothing);
    });

    testWidgets('AmbulanceDetailsScreen hides Supported Vehicles and Supported Brands', (tester) async {
      const service = AmbulanceServiceModel(
        id: 'amb_1',
        name: 'Care Ambulance',
        imagePath: 'assets/images/car.png',
        rating: 4.8,
        reviewCount: 12,
        distanceText: '1 km',
        locationText: 'TVM',
        phoneNumber: '+91 99999 00000',
        openingHours: '24 Hours',
        ambulanceTypes: ['ICU'],
        isOpen24Hours: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'ambulance', branchId: 'amb_1'),
            ).overrideWith((ref) async => makeResponse('amb_1')),
          ],
          child: const MaterialApp(
            home: AmbulanceDetailsScreen(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Brands'), findsNothing);
    });
  });

  group('RentalDetailsScreen & TaxiDetailsScreen fixes', () {
    testWidgets('RentalDetailsScreen displays API timing above About, nested available_car_types, and hides generic sections', (tester) async {
      final branch = CategoryBranchItemModel.fromJson({
        'id': 'rent_1',
        'branch_id': 'rent_1',
        'name': 'City Rentals',
        'rating': 4.7,
        'review_count': 15,
        'is_open': true,
        'location_text': 'TVM',
        'distance_text': '2 km',
      }).toRentalProviderModel();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'rental', branchId: 'rent_1'),
            ).overrideWith(
              (ref) async => BranchDetailsResponse(
                success: true,
                message: 'OK',
                data: BranchDetailsData.fromJson({
                  'id': 'rent_1',
                  'branch_id': 'rent_1',
                  'name': 'City Rentals',
                  'about': 'Reliable rental cars.',
                  'timings': {
                    'working_days': 'Mon - Sat',
                    'working_hours': '08:00 AM - 08:00 PM',
                    'closes_at_text': 'Closes at 08:00 PM',
                  },
                  'supported_vehicles': ['Four Wheeler'],
                  'supported_brands': ['Suzuki'],
                  'category_specific_data': {
                    'car_rental': {
                      'available_car_types': ['Sedan', 'SUV'],
                    },
                  },
                }),
              ),
            ),
          ],
          child: MaterialApp(
            home: RentalDetailsScreen(
              provider: branch,
              selectedVehicleCategory: 'Car',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Closes at 08:00 PM'), findsOneWidget);
      expect(find.text('Reliable rental cars.'), findsOneWidget);
      expect(find.text('Available Vehicle Type'), findsOneWidget);
      expect(find.text('Sedan'), findsOneWidget);
      expect(find.text('Supported Vehicles'), findsNothing);
      expect(find.text('Supported Brands'), findsNothing);
    });

    testWidgets('TaxiDetailsScreen shows About heading and parses API taxi_fleet_cars', (tester) async {
      const taxi = TaxiModel(
        id: 'taxi_1',
        name: 'Quick Cab',
        rating: 4.6,
        category: 'Sedan',
        seatsCount: 4,
        distanceText: '1 km',
        etaText: '5 mins',
        imagePath: 'assets/images/car.png',
        driverName: 'Ravi',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'taxi_service', branchId: 'taxi_1'),
            ).overrideWith(
              (ref) async => BranchDetailsResponse(
                success: true,
                message: 'OK',
                data: BranchDetailsData.fromJson({
                  'id': 'taxi_1',
                  'branch_id': 'taxi_1',
                  'name': 'Quick Cab',
                  'about': '24/7 city and airport cab service.',
                  'category_specific_data': {
                    'taxi_fleet_cars': ['Swift Dzire', 'Innova Crysta'],
                  },
                }),
              ),
            ),
          ],
          child: const MaterialApp(
            home: TaxiDetailsScreen(taxi: taxi),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('About'), findsOneWidget);
      expect(find.text('About Quick Cab'), findsNothing);
      expect(find.text('24/7 city and airport cab service.'), findsOneWidget);
      expect(find.text('Available Cars (2)'), findsOneWidget);
      expect(find.text('Swift Dzire'), findsNWidgets(2));
      expect(find.text('Innova Crysta'), findsOneWidget);
    });

    testWidgets('TaxiDetailsScreen excludes Fleet/Taxi Vehicles from Details card, selects first car by default, and switches details on tap', (tester) async {
      const taxi = TaxiModel(
        id: 'taxi_2',
        name: 'Quick Cab',
        rating: 4.6,
        category: 'Sedan',
        seatsCount: 4,
        distanceText: '1 km',
        etaText: '5 mins',
        imagePath: 'assets/images/car.png',
        driverName: 'Ravi',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoryBranchDetailsProvider(
              (categorySlug: 'taxi_service', branchId: 'taxi_2'),
            ).overrideWith(
              (ref) async => BranchDetailsResponse(
                success: true,
                message: 'OK',
                data: BranchDetailsData.fromJson({
                  'id': 'taxi_2',
                  'branch_id': 'taxi_2',
                  'name': 'Quick Cab',
                  'about': null,
                  'fleet_vehicles': [
                    {
                      'id': 'v1',
                      'name': 'Mahindra',
                      'model_name': 'Marazzo',
                      'license_plate': '',
                      'category': 'Sedan',
                      'seating_capacity': 4,
                      'color': 'White',
                      'is_available': true,
                    },
                    {
                      'id': 'v2',
                      'name': 'Toyota Innova',
                      'model_name': 'Crysta',
                      'license_plate': 'KL-01-XY-9999',
                      'category': 'SUV',
                      'seating_capacity': 7,
                      'color': 'Silver',
                      'is_available': false,
                    },
                  ],
                  'taxi_vehicles': [
                    {'id': 'v1', 'name': 'Mahindra'},
                  ],
                }),
              ),
            ),
          ],
          child: const MaterialApp(
            home: TaxiDetailsScreen(taxi: taxi),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // About hidden when null
      expect(find.text('About'), findsNothing);
      // Fleet Vehicles & Taxi Vehicles excluded from Details card
      expect(find.text('Fleet Vehicles'), findsNothing);
      expect(find.text('Taxi Vehicles'), findsNothing);
      // First car selected by default
      expect(find.text('Available Cars (2)'), findsOneWidget);
      expect(find.text('4 Seats'), findsOneWidget);
      expect(find.text('White'), findsOneWidget);
      expect(find.text('License Plate'), findsNothing);

      // Tap second car
      await tester.tap(find.text('Toyota Innova').first);
      await tester.pumpAndSettle();

      // Details replaced with second car
      expect(find.text('KL-01-XY-9999'), findsOneWidget);
      expect(find.text('7 Seats'), findsOneWidget);
      expect(find.text('Silver'), findsOneWidget);
      expect(find.text('Not Available'), findsOneWidget);
      expect(find.text('4 Seats'), findsNothing);
    });
  });
}
