import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/features/drivers/data/drivers_repository.dart';
import 'package:yathra_care/features/drivers/data/models/driver_model.dart';
import 'package:yathra_care/features/drivers/presentation/screens/driver_details_screen.dart';
import 'package:yathra_care/features/drivers/providers/drivers_providers.dart';
import 'package:yathra_care/features/vehicle_scrap/data/models/vehicle_scrap_model.dart';
import 'package:yathra_care/features/vehicle_scrap/presentation/screens/vehicle_scrap_details_screen.dart';

void main() {
  group('Driver User Features Tests', () {
    testWidgets('DriverDetailsScreen does not display License Number or Validity, and displays Vehicle Categories',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const testDriver = DriverModel(
        id: 'dr1',
        name: 'Rohit Shankar',
        logoPath: 'assets/images/driver.png',
        imagePath: 'assets/images/driver.png',
        rating: 4.8,
        reviewCount: 128,
        distanceText: '2.4 km',
        locationText: 'Vengode, TVM',
        phoneNumber: '+91 98765 43230',
        openingHours: '08:00 AM - 08:00 PM',
        isOpen: true,
        priceStartsFrom: 120.0,
        priceStartsFromPeriod: 'hr',
        servicesOffered: ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides'],
        experience: '6+ Years Exp.',
        jobsCompleted: '150+',
        workArea: 'Around 25 Km',
        languages: 'Malayalam, English, Hindi',
        aboutText: 'Professional driver.',
        age: '32 Years',
        licenseNumber: 'KL01 2016 123456',
        licenseValidity: '12 May 2033',
        vehicleType: 'Sedan, SUV, Hatchback',
        vehicleCategories: ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            driversRepositoryProvider.overrideWithValue(FakeDriversRepository([testDriver])),
          ],
          child: const MaterialApp(
            home: DriverDetailsScreen(serviceId: 'dr1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure License Number and Validity are NOT present
      expect(find.text('License Number'), findsNothing);
      expect(find.text('KL01 2016 123456'), findsNothing);
      expect(find.text('Validity'), findsNothing);
      expect(find.text('12 May 2033'), findsNothing);

      // Ensure Age is displayed
      expect(find.text('Age'), findsOneWidget);
      expect(find.text('32 Years'), findsOneWidget);

      // Ensure Vehicle Categories section is displayed
      expect(find.text('Vehicle Categories'), findsOneWidget);
      expect(find.text('Hatchback'), findsOneWidget);
      expect(find.text('Sedan'), findsOneWidget);
      expect(find.text('SUV'), findsOneWidget);
      expect(find.text('Luxury Cars'), findsOneWidget);
    });
  });

  group('Vehicle Scrap User Pickup Availability Tests', () {
    testWidgets('VehicleScrapDetailsScreen displays Pickup Option when available', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const scrapAvailable = VehicleScrapModel(
        id: 'vs_1',
        name: 'Green Wheels Scrap',
        rating: 4.9,
        reviewCount: 240,
        distanceText: '1.8 km Away',
        locationText: 'Vengode, TVM',
        fullAddress: 'Athani Lane, TVM',
        imagePath: 'assets/images/scrap.jpg',
        isAvailable: true,
        isVerified: true,
        phoneNumber: '+91 9876543210',
        badges: ['Free Pickup'],
        expertStaff: '5+ people',
        serviceArea: '20 km',
        photoCount: 10,
        aboutText: 'Licensed recycling yard.',
        isPickupAvailable: true,
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: VehicleScrapDetailsScreen(service: scrapAvailable),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pickup Option'), findsOneWidget);
      expect(find.text('AVAILABLE (YES)'), findsOneWidget);
      expect(find.textContaining('Doorstep scrap vehicle pickup and towing is available'), findsOneWidget);
    });

    testWidgets('VehicleScrapDetailsScreen displays Pickup Option as NOT AVAILABLE when false', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const scrapUnavailable = VehicleScrapModel(
        id: 'vs_unavailable',
        name: 'Eco Auto Recyclers',
        rating: 4.8,
        reviewCount: 100,
        distanceText: '3.0 km Away',
        locationText: 'Technopark, TVM',
        fullAddress: 'Main Gate, TVM',
        imagePath: 'assets/images/scrap.jpg',
        isAvailable: true,
        isVerified: true,
        phoneNumber: '+91 9876543211',
        badges: ['Certified'],
        expertStaff: '3+ people',
        serviceArea: '15 km',
        photoCount: 5,
        aboutText: 'Yard drop-off only.',
        isPickupAvailable: false,
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: VehicleScrapDetailsScreen(service: scrapUnavailable),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pickup Option'), findsOneWidget);
      expect(find.text('NOT AVAILABLE (NO)'), findsOneWidget);
      expect(find.textContaining('Doorstep pickup is currently not available'), findsOneWidget);
    });
  });
}

class FakeDriversRepository extends DriversRepository {
  final List<DriverModel> _mock;
  FakeDriversRepository(this._mock);

  @override
  List<DriverModel> getMockDrivers() => _mock;
}
