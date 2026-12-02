import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/vehicle_scrap/presentation/screens/vehicle_scrap_details_screen.dart';

void main() {
  group('Vehicle Scrap Categories and About Tests', () {
    test('VehicleScrapModel holds vehicle categories list', () {
      const model = VehicleScrapModel(
        id: 'vs_test',
        name: 'Test Scrap',
        rating: 4.8,
        reviewCount: 50,
        distanceText: '2.0 km',
        locationText: 'Test Loc',
        fullAddress: 'Test Address',
        imagePath: 'assets/images/scrap.jpg',
        isAvailable: true,
        isVerified: true,
        phoneNumber: '+91 9999999999',
        badges: ['Certified'],
        expertStaff: '5+',
        serviceArea: '20 km',
        photoCount: 5,
        aboutText: 'Green Wheels Scrap provides licensed vehicle recycling.',
        vehicleCategories: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
      );

      expect(model.vehicleCategories, contains('Four Wheeler / Car'));
      expect(model.vehicleCategories, contains('Two Wheeler / Bike'));
    });

    testWidgets(
        'VehicleScrapDetailsScreen displays Vehicle Categories Accepted and About sections',
        (tester) async {
      const model = VehicleScrapModel(
        id: 'vs_test',
        name: 'Test Scrap Hub',
        rating: 4.8,
        reviewCount: 50,
        distanceText: '2.0 km',
        locationText: 'Test Loc',
        fullAddress: 'Test Address',
        imagePath: 'assets/images/scrap.jpg',
        isAvailable: true,
        isVerified: true,
        phoneNumber: '+91 9999999999',
        badges: ['Certified'],
        expertStaff: '5+',
        serviceArea: '20 km',
        photoCount: 5,
        aboutText:
            'Test Scrap Hub provides licensed vehicle recycling, hassle-free RC cancellation, and fair pricing.',
        vehicleCategories: [
          'Four Wheeler / Car',
          'Two Wheeler / Bike',
          'Commercial Vehicle',
        ],
      );

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: VehicleScrapDetailsScreen(service: model),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vehicle Categories Accepted'), findsOneWidget);
      expect(find.text('Four Wheeler / Car'), findsOneWidget);
      expect(find.text('Two Wheeler / Bike'), findsOneWidget);
      expect(find.text('Commercial Vehicle'), findsOneWidget);

      expect(find.text('About Test Scrap Hub'), findsOneWidget);
      expect(
          find.text(
              'Test Scrap Hub provides licensed vehicle recycling, hassle-free RC cancellation, and fair pricing.'),
          findsOneWidget);
    });
  });
}
