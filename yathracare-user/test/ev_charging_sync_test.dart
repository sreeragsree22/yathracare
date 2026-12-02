import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/ev_charging/data/ev_charging_repository.dart';
import 'package:yathra_care/features/ev_charging/data/models/ev_charging_station_model.dart';
import 'package:yathra_care/features/ev_charging/presentation/screens/ev_charging_station_details_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EV Charging User App Synchronization Tests', () {
    test('EvChargingStationModel computes effectiveSlotsText correctly', () {
      const stationWithBoth = EvChargingStationModel(
        id: 'ev1',
        name: 'ChargeZone',
        rating: 4.8,
        reviewCount: 512,
        slotsText: 'Total 5 vehicle Slot',
        totalSlots: 5,
        availableSlots: 3,
        locationText: 'TVM',
        distanceText: '1.2 km',
        fullAddress: 'Venjaramoodu',
        imagePath: 'assets/images/ev_charging.png',
        photos: [],
        isOpen: true,
        timeAway: '5 mins',
        amenities: ['Cafe Nearby', 'Waiting Lounge'],
        highlights: ['24x7 Service', 'Digital Payments'],
        phoneNumber: '+91 9876543210',
        whatsappNumber: '+91 9876543210',
      );
      expect(stationWithBoth.effectiveSlotsText, '3 Available / 5 Total');

      const stationFallback = EvChargingStationModel(
        id: 'ev2',
        name: 'Zeon',
        rating: 4.5,
        reviewCount: 100,
        slotsText: 'Total 4 vehicle Slot',
        locationText: 'TVM',
        distanceText: '2 km',
        fullAddress: 'Pattom',
        imagePath: 'assets/images/ev_charging.png',
        photos: [],
        isOpen: true,
        timeAway: '10 mins',
        amenities: [],
        highlights: [],
        phoneNumber: '+91 9876543211',
        whatsappNumber: '+91 9876543211',
      );
      expect(stationFallback.effectiveSlotsText, 'Total 4 vehicle Slot');
    });

    test('EvChargingRepository returns stations with configured slots', () {
      final repo = EvChargingRepository();
      final stations = repo.getMockEvChargingStations();
      expect(stations, isNotEmpty);
      expect(stations.first.totalSlots, 5);
      expect(stations.first.availableSlots, 3);
    });

    testWidgets('EvChargingStationDetailsScreen displays EV slots, amenities, and station highlights',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const station = EvChargingStationModel(
        id: 'ev1',
        name: 'ChargeZone Test Station',
        rating: 4.8,
        reviewCount: 512,
        slotsText: 'Total 5 vehicle Slot',
        totalSlots: 5,
        availableSlots: 3,
        locationText: 'TVM',
        distanceText: '1.2 km',
        fullAddress: 'Venjaramoodu, Trivandrum',
        imagePath: 'assets/images/ev_charging.png',
        photos: ['assets/images/ev_charging.png'],
        isOpen: true,
        timeAway: '5 mins',
        amenities: ['Cafe Nearby', 'Waiting Lounge'],
        highlights: ['24x7 Service', 'Digital Payments'],
        phoneNumber: '+91 9876543210',
        whatsappNumber: '+91 9876543210',
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EvChargingStationDetailsScreen(station: station),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify sections are visible
      expect(find.text('EV Charging Slots'), findsOneWidget);
      expect(find.text('3 / 5 Available'), findsOneWidget);
      expect(find.text('Amenities'), findsOneWidget);
      expect(find.text('Station Highlights'), findsOneWidget);
    });

    testWidgets('EvChargingStationDetailsScreen handles null slot information gracefully',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const stationWithoutSlots = EvChargingStationModel(
        id: 'ev_empty',
        name: 'Empty Slot Station',
        rating: 4.0,
        reviewCount: 10,
        slotsText: 'Slot info unavailable',
        totalSlots: null,
        availableSlots: null,
        locationText: 'TVM',
        distanceText: '5 km',
        fullAddress: 'Kazhakkoottam, Trivandrum',
        imagePath: 'assets/images/ev_charging.png',
        photos: ['assets/images/ev_charging.png'],
        isOpen: true,
        timeAway: '15 mins',
        amenities: [],
        highlights: [],
        phoneNumber: '+91 9876543210',
        whatsappNumber: '+91 9876543210',
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EvChargingStationDetailsScreen(station: stationWithoutSlots),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('EV Charging Slots'), findsOneWidget);
      expect(find.text('Slot info unavailable'), findsAtLeastNWidgets(1));
    });
  });
}
