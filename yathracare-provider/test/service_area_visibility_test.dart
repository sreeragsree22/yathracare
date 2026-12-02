import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ServiceIdentifiers.requiresServiceArea Unit Tests', () {
    test('Returns false for all 10 target services and parking', () {
      final hiddenServices = [
        // 1. Vehicle Scrap
        'vehicle_scrap',
        'vehiclescrap',
        'scrap',
        // 2. Ambulance
        'ambulance',
        // 3. Rental
        'rental',
        'rentals',
        // 4. EV Charging
        'ev_charging',
        'evcharging',
        // 5. Fuel
        'fuel',
        // 6. Taxi
        'taxi_service',
        'taxi',
        'call_taxi',
        // 7. Service Station
        'service_station',
        'servicestation',
        // 8. Pollution Check
        'pollution_check',
        'pollutioncheck',
        'pollution',
        // 9. Marketplace
        'market_place',
        'marketplace',
        'marketing_place',
        // 10. Vehicle Care
        'vehicle_care',
        'vehiclecare',
        // Parking
        'parking',
      ];

      for (final serviceId in hiddenServices) {
        expect(
          ServiceIdentifiers.requiresServiceArea(serviceId),
          isFalse,
          reason: 'Expected $serviceId to NOT require service area',
        );
        expect(
          ServiceIdentifiers.isServiceAreaApplicable(serviceId),
          isFalse,
          reason: 'Expected $serviceId isServiceAreaApplicable to be false',
        );
      }
    });

    test('Returns true for all other services', () {
      final visibleServices = [
        'workshop',
        'towing',
        'doorstep_service',
        'doorstep',
        'vehicle_detailing',
        'detailing',
        'driver',
        'drivers',
        'tyre_repair',
        'accessories',
      ];

      for (final serviceId in visibleServices) {
        expect(
          ServiceIdentifiers.requiresServiceArea(serviceId),
          isTrue,
          reason: 'Expected $serviceId to require service area',
        );
        expect(
          ServiceIdentifiers.isServiceAreaApplicable(serviceId),
          isTrue,
          reason: 'Expected $serviceId isServiceAreaApplicable to be true',
        );
      }
    });
  });

  group('Local State & Stale Value Prevention Tests', () {
    test(
        'PerServiceBusinessDetailsNotifier getDetails initializes serviceArea as empty for target services',
        () {
      final container = ProviderContainer();
      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      final taxiDetails = notifier.getDetails('taxi_service', 'Taxi Service');
      expect(taxiDetails.serviceArea, '');

      final fuelDetails = notifier.getDetails('fuel', 'Fuel Delivery');
      expect(fuelDetails.serviceArea, '');

      final workshopDetails = notifier.getDetails('workshop', 'Workshop');
      expect(workshopDetails.serviceArea, '10km');
    });

    test(
        'applyToAll does not leak stale serviceArea into services where it is hidden',
        () {
      final container = ProviderContainer();
      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Workshop has 50km
      final workshop = notifier
          .getDetails('workshop', 'Workshop')
          .copyWith(serviceArea: '50km');
      notifier.updateDetails('workshop', workshop);

      // Apply from workshop to [workshop, taxi_service, fuel, towing]
      notifier.applyToAll(
          'workshop', ['workshop', 'taxi_service', 'fuel', 'towing']);

      final state = container.read(perServiceBusinessDetailsProvider);

      // Hidden services must have empty serviceArea, not 50km
      expect(state['taxi_service']?.serviceArea, '');
      expect(state['fuel']?.serviceArea, '');

      // Applicable services must have 50km
      expect(state['workshop']?.serviceArea, '50km');
      expect(state['towing']?.serviceArea, '50km');
    });

    test(
        'applyToAll from service with empty serviceArea resolves valid default for applicable services',
        () {
      final container = ProviderContainer();
      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Apply from taxi_service (where serviceArea is '') to workshop
      notifier.applyToAll('taxi_service', ['taxi_service', 'workshop']);

      final state = container.read(perServiceBusinessDetailsProvider);

      expect(state['taxi_service']?.serviceArea, '');
      expect(state['workshop']?.serviceArea, '10km');
    });
  });

  group('BusinessDetailsScreen UI Widget Tests', () {
    testWidgets(
        'Service Radius / Area is visible for Workshop and hidden for Taxi Service',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedBusinessTypesProvider
                .overrideWith((ref) => {'workshop', 'taxi_service'}),
            activeServiceTabProvider.overrideWith((ref) => 'workshop'),
          ],
          child: const MaterialApp(
            home: BusinessDetailsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // On Workshop tab: Service Radius / Area is visible
      expect(find.text('Service Radius / Area'), findsOneWidget);

      // Switch to Taxi Service tab
      await tester.tap(find.text('Taxi Service'));
      await tester.pumpAndSettle();

      // On Taxi Service tab: Service Radius / Area is HIDDEN
      expect(find.text('Service Radius / Area'), findsNothing);
    });

    testWidgets('Service Radius / Area is hidden for all 10 listed services',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final testServices = [
        'vehicle_scrap',
        'ambulance',
        'rental',
        'ev_charging',
        'fuel',
        'taxi_service',
        'service_station',
        'pollution_check',
        'market_place',
        'vehicle_care',
      ];

      for (final service in testServices) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              selectedBusinessTypesProvider.overrideWith((ref) => {service}),
              activeServiceTabProvider.overrideWith((ref) => service),
            ],
            child: const MaterialApp(
              home: BusinessDetailsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Service Radius / Area'),
          findsNothing,
          reason: 'Expected Service Radius / Area to be hidden for $service',
        );
      }
    });
  });
}
