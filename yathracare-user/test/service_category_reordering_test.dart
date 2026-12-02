import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/home/presentation/screens/home_screen.dart';
import 'package:yathra_care/features/services/data/models/service_category_model.dart';
import 'package:yathra_care/features/services/data/service_category_ordering.dart';
import 'package:yathra_care/features/services/data/services_repository.dart';
import 'package:yathra_care/features/services/presentation/screens/services_screen.dart';
import 'package:yathra_care/features/services/providers/services_providers.dart';

void main() {
  const expectedSequence = [
    'workshop',          // 1. Workshop
    'mechanic',          // 2. Mechanic
    'drivers',           // 3. Drivers
    'vehicle_care',      // 4. Vehicle Care
    'parking',           // 5. Parking
    'doorstep_service',  // 6. Doorstep Service
    'service_station',   // 7. Service Station
    'fuel',              // 8. Fuels
    'market_place',      // 9. Marketplace
    'vehicle_scrap',     // 10. Vehicle Scrap
    'tyre_repair',       // 11. Tyre Repair
    'towing',            // 12. Towing
    'taxi_service',      // 13. Taxi Service
    'ev_charging',       // 14. EV Charging Station
    'pollution_check',   // 15. Pollution Check
    'accessories',       // 16. Accessories
    'rental',            // 17. Rental
    'ambulance',         // 18. Ambulance
    'vehicle_detailing', // 19. Vehicle Detailing
  ];

  group('Service Category Canonical Reordering - Unit Tests', () {
    test('1. Exactly 19 services in the required canonical sequence', () {
      expect(ServiceCategoryOrdering.canonicalOrder.length, 19);
      expect(ServiceCategoryOrdering.canonicalOrder, expectedSequence);
      expect(ServiceCategoryOrdering.canonicalOrder.first, 'workshop');
      expect(ServiceCategoryOrdering.canonicalOrder[1], 'mechanic');
      expect(ServiceCategoryOrdering.canonicalOrder[2], 'drivers');
      expect(ServiceCategoryOrdering.canonicalOrder[3], 'vehicle_care');
      expect(ServiceCategoryOrdering.canonicalOrder[4], 'parking');
      expect(ServiceCategoryOrdering.canonicalOrder[5], 'doorstep_service');
      expect(ServiceCategoryOrdering.canonicalOrder[6], 'service_station');
      expect(ServiceCategoryOrdering.canonicalOrder[7], 'fuel');
      expect(ServiceCategoryOrdering.canonicalOrder[8], 'market_place');
      expect(ServiceCategoryOrdering.canonicalOrder[9], 'vehicle_scrap');
      expect(ServiceCategoryOrdering.canonicalOrder[10], 'tyre_repair');
      expect(ServiceCategoryOrdering.canonicalOrder[11], 'towing');
      expect(ServiceCategoryOrdering.canonicalOrder[12], 'taxi_service');
      expect(ServiceCategoryOrdering.canonicalOrder[13], 'ev_charging');
      expect(ServiceCategoryOrdering.canonicalOrder[14], 'pollution_check');
      expect(ServiceCategoryOrdering.canonicalOrder[15], 'accessories');
      expect(ServiceCategoryOrdering.canonicalOrder[16], 'rental');
      expect(ServiceCategoryOrdering.canonicalOrder[17], 'ambulance');
      expect(ServiceCategoryOrdering.canonicalOrder.last, 'vehicle_detailing');
    });

    test('2. getAllServicesCatalog() returns all 19 services in the exact required sequence', () {
      final repo = ServicesRepository();
      final catalog = repo.getAllServicesCatalog();
      expect(catalog.length, 19);

      final slugs = catalog.map((e) => e.slug).toList();
      expect(slugs, expectedSequence);
    });

    test('3. Dynamically fetched categories in reverse order are reordered to exact sequence', () {
      final repo = ServicesRepository();
      final catalog = repo.getAllServicesCatalog();

      // Scramble / reverse the list
      final reversed = catalog.reversed.toList();
      expect(reversed.first.slug, 'vehicle_detailing');

      final sorted = ServiceCategoryOrdering.sortCategories(reversed);
      expect(sorted.length, 19);
      expect(sorted.map((e) => e.slug).toList(), expectedSequence);
    });

    test('4. Unknown or additional categories are appended after the 19 in relative order', () {
      final repo = ServicesRepository();
      final catalog = repo.getAllServicesCatalog();

      const extra1 = ServiceCategoryModel(id: 'insurance', slug: 'insurance', name: 'Insurance');
      const extra2 = ServiceCategoryModel(id: 'road_tax', slug: 'road_tax', name: 'Road Tax');

      // Mix extras in between
      final mixed = [extra1, ...catalog, extra2];
      final sorted = ServiceCategoryOrdering.sortCategories(mixed);

      expect(sorted.length, 21);
      // First 19 match expected
      expect(sorted.take(19).map((e) => e.slug).toList(), expectedSequence);
      // Extras appended at the end preserving relative order
      expect(sorted[19].slug, 'insurance');
      expect(sorted[20].slug, 'road_tax');
    });
  });

  group('Service Category Reordering - Widget UI Tests', () {
    testWidgets('5. Home Page displays service categories in exact 19 sequence', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          allServicesCatalogProvider.overrideWith((ref) {
            return ServicesRepository().getAllServicesCatalog();
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final homeCategories = container.read(allServicesCatalogProvider);
      expect(homeCategories.length, 19);
      expect(homeCategories.map((c) => c.slug).toList(), expectedSequence);

      // Verify specific items visible on Home Page
      expect(find.text('Workshop'), findsWidgets);
      expect(find.text('Mechanic'), findsWidgets);
      expect(find.text('Drivers'), findsWidgets);
      expect(find.text('Vehicle Detailing'), findsWidgets);
    });

    testWidgets('6. Services Page displays service categories in exact 19 sequence', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          allServicesCatalogProvider.overrideWith((ref) {
            return ServicesRepository().getAllServicesCatalog();
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServicesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final servicesCategories = container.read(allServicesCatalogProvider);
      expect(servicesCategories.length, 19);
      expect(servicesCategories.map((c) => c.slug).toList(), expectedSequence);

      // Verify categories on Services Page
      expect(find.text('Workshop'), findsWidgets);
      expect(find.text('Mechanic'), findsWidgets);
      expect(find.text('Drivers'), findsWidgets);
      expect(find.text('Vehicle Detailing'), findsWidgets);
    });
  });
}
