import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/drivers/presentation/screens/find_drivers_screen.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/find_mechanic_screen.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/presentation/screens/services_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';
import 'package:yathra_care/features/workshops/presentation/screens/find_workshop_screen.dart';

void main() {
  const sampleApiResponse = {
    "success": true,
    "data": [
      {
        "id": "workshop",
        "slug": "workshop",
        "name": "Workshop",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/workshop.png"
      },
      {
        "id": "fuel",
        "slug": "fuel",
        "name": "Fuel Service",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/fuel.png"
      },
      {
        "id": "taxi_service",
        "slug": "taxi_service",
        "name": "Taxi Service",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/taxi%20service.png"
      },
      {
        "id": "doorstep_service",
        "slug": "doorstep_service",
        "name": "Doorstep Service",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/doorstep.png"
      },
      {
        "id": "towing",
        "slug": "towing",
        "name": "Towing Service",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/towing.png"
      },
      {
        "id": "service_station",
        "slug": "service_station",
        "name": "Service Station",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/service%20station.png"
      },
      {
        "id": "ev_charging",
        "slug": "ev_charging",
        "name": "EV Charging Station",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/charging-station.png"
      },
      {
        "id": "vehicle_detailing",
        "slug": "vehicle_detailing",
        "name": "Vehicle Detailing",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/vehicle%20details.png"
      },
      {
        "id": "pollution_check",
        "slug": "pollution_check",
        "name": "Pollution Check",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/vehicle-pollution.png"
      },
      {
        "id": "market_place",
        "slug": "market_place",
        "name": "Market Place",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/trade.png"
      },
      {
        "id": "vehicle_scrap",
        "slug": "vehicle_scrap",
        "name": "Vehicle Scrap",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/vehicle_scrap.png"
      },
      {
        "id": "ambulance",
        "slug": "ambulance",
        "name": "Ambulance",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/ambulance.png"
      },
      {
        "id": "rental",
        "slug": "rental",
        "name": "Rental",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/rental.png"
      },
      {
        "id": "tyre_repair",
        "slug": "tyre_repair",
        "name": "Tyre Repair",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/tyre%20repair.png"
      },
      {
        "id": "vehicle_care",
        "slug": "vehicle_care",
        "name": "Vehicle Care",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/vehicle_care.png"
      },
      {
        "id": "parking",
        "slug": "parking",
        "name": "Parking",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/parking.png"
      },
      {
        "id": "accessories",
        "slug": "accessories",
        "name": "Accessories",
        "service_type": "branch",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/accessories.png"
      },
      {
        "id": "mechanic",
        "slug": "mechanic",
        "name": "Mechanic",
        "service_type": "on_demand_mechanic",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/mechanic.png"
      },
      {
        "id": "drivers",
        "slug": "drivers",
        "name": "Drivers",
        "service_type": "on_demand_driver",
        "icon_url": "https://relaxplzz.com/yatracare/icons/categories/taxi-driver.png"
      }
    ]
  };

  group('ServiceCategoryModel Unit Tests', () {
    test('parses all fields from json response correctly', () {
      final json = (sampleApiResponse['data'] as List).first as Map<String, dynamic>;
      final model = ServiceCategoryModel.fromJson(json);

      expect(model.id, equals('workshop'));
      expect(model.slug, equals('workshop'));
      expect(model.name, equals('Workshop'));
      expect(model.title, equals('Workshop'));
      expect(model.serviceType, equals('branch'));
      expect(model.activeBranchesCount, equals(0));
      expect(model.iconUrl, equals('https://relaxplzz.com/yatracare/icons/categories/workshop.png'));
      expect(model.isWorkshop, isTrue);
      expect(model.imagePath.isNotEmpty, isTrue);
    });

    test('preserves backwards compatibility with legacy constructor and toMap', () {
      const model = ServiceCategoryModel(
        id: 'legacy_test',
        title: 'Legacy Title',
        imagePath: 'assets/test.png',
      );

      expect(model.id, equals('legacy_test'));
      expect(model.title, equals('Legacy Title'));
      expect(model.imagePath, equals('assets/test.png'));

      final map = model.toMap();
      expect(map['id'], equals('legacy_test'));
      expect(map['title'], equals('Legacy Title'));
      expect(map['imagePath'], equals('assets/test.png'));
    });
  });

  group('ServicesRepository and Riverpod Integration Tests', () {
    test('fetchServicesCatalog parses full 19 categories in exact API order', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      // Intercept request and return sample response
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleApiResponse,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final categories = await repo.fetchServicesCatalog();

      expect(categories.length, equals(19));
      expect(categories[0].id, equals('workshop'));
      expect(categories[1].id, equals('fuel'));
      expect(categories[2].id, equals('taxi_service'));
      expect(categories[3].id, equals('doorstep_service'));
      expect(categories[4].id, equals('towing'));
      expect(categories[5].id, equals('service_station'));
      expect(categories[6].id, equals('ev_charging'));
      expect(categories[7].id, equals('vehicle_detailing'));
      expect(categories[8].id, equals('pollution_check'));
      expect(categories[9].id, equals('market_place'));
      expect(categories[10].id, equals('vehicle_scrap'));
      expect(categories[11].id, equals('ambulance'));
      expect(categories[12].id, equals('rental'));
      expect(categories[13].id, equals('tyre_repair'));
      expect(categories[14].id, equals('vehicle_care'));
      expect(categories[15].id, equals('parking'));
      expect(categories[16].id, equals('accessories'));
      expect(categories[17].id, equals('mechanic'));
      expect(categories[17].serviceType, equals('on_demand_mechanic'));
      expect(categories[18].id, equals('drivers'));
      expect(categories[18].serviceType, equals('on_demand_driver'));
    });

    test('riverpod allServicesCatalogProvider delivers categories to consumers', () async {
      final container = ProviderContainer(
        overrides: [
          serviceCategoriesProvider.overrideWith((ref) async {
            final list = (sampleApiResponse['data'] as List)
                .map((e) => ServiceCategoryModel.fromJson(e as Map<String, dynamic>))
                .toList();
            return list;
          }),
        ],
      );
      addTearDown(container.dispose);

      final asyncCats = await container.read(serviceCategoriesProvider.future);
      expect(asyncCats.length, equals(19));

      final catalog = container.read(allServicesCatalogProvider);
      expect(catalog.length, equals(19));
      expect(catalog.first.id, equals('workshop'));
      expect(catalog.last.id, equals('drivers'));
    });

    test('ServicesRepository falls back to static catalog when API fails', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: 'Connection error',
                type: DioExceptionType.connectionError,
              ),
            );
          },
        ),
      );

      final repo = ServicesRepository(dioClient: dioClient);
      final categories = await repo.fetchServicesCatalog();

      expect(categories.length, equals(19));
      expect(categories.first.id, equals('workshop'));
      expect(categories.last.id, equals('drivers'));
    });
  });

  group('ServicesScreen Widget Tests', () {
    testWidgets('renders all 19 service categories without count badges', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final categories = (sampleApiResponse['data'] as List)
          .map((e) => ServiceCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serviceCategoriesProvider.overrideWith((ref) async => categories),
          ],
          child: const MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('All Services'), findsOneWidget);

      // Check all 19 categories are present
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('Fuel Service'), findsOneWidget);
      expect(find.text('Taxi Service'), findsOneWidget);
      expect(find.text('Doorstep Service'), findsOneWidget);
      expect(find.text('Towing Service'), findsOneWidget);
      expect(find.text('Service Station'), findsOneWidget);
      expect(find.text('EV Charging Station'), findsOneWidget);
      expect(find.text('Vehicle Detailing'), findsOneWidget);
      expect(find.text('Pollution Check'), findsOneWidget);
      expect(find.text('Market Place'), findsOneWidget);
      expect(find.text('Vehicle Scrap'), findsOneWidget);
      expect(find.text('Ambulance'), findsOneWidget);
      expect(find.text('Rental'), findsWidgets);
      expect(find.text('Tyre Repair'), findsOneWidget);
      expect(find.text('Vehicle Care'), findsOneWidget);
      expect(find.text('Parking'), findsOneWidget);
      expect(find.text('Accessories'), findsOneWidget);
      expect(find.text('Mechanic'), findsOneWidget);
      expect(find.text('Drivers'), findsOneWidget);

      // Verify active branches badges are not displayed
      expect(find.text('7'), findsNothing);
      expect(find.text('17'), findsNothing);
    });

    testWidgets('tapping Workshop navigates to FindWorkshopScreen', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final categories = (sampleApiResponse['data'] as List)
          .map((e) => ServiceCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serviceCategoriesProvider.overrideWith((ref) async => categories),
          ],
          child: const MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Workshop'));
      await tester.pumpAndSettle();

      expect(find.byType(FindWorkshopScreen), findsOneWidget);
    });

    testWidgets('tapping Mechanic navigates to mock FindMechanicScreen', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final categories = (sampleApiResponse['data'] as List)
          .map((e) => ServiceCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serviceCategoriesProvider.overrideWith((ref) async => categories),
          ],
          child: const MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mechanic'));
      await tester.pumpAndSettle();

      expect(find.byType(FindMechanicScreen), findsOneWidget);
    });

    testWidgets('tapping Drivers navigates to mock FindDriversScreen', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final categories = (sampleApiResponse['data'] as List)
          .map((e) => ServiceCategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            serviceCategoriesProvider.overrideWith((ref) async => categories),
          ],
          child: const MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Drivers'));
      await tester.pumpAndSettle();

      expect(find.byType(FindDriversScreen), findsOneWidget);
    });
  });
}
