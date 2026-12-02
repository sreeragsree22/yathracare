import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/mechanics/data/models/mechanic_model.dart';
import 'package:yathra_care/features/mechanics/presentation/screens/mechanic_profile_screen.dart';

void main() {
  group('Mechanic User Profile Features Tests', () {
    test('MechanicModel holds vehicleCategories', () {
      const model = MechanicModel(
        id: 'm_test',
        name: 'Arun Test',
        rating: 4.8,
        reviewCount: 40,
        experienceYears: 5,
        jobsCompleted: 100,
        specialization: 'Engine Repair',
        skillsList: ['Engine Repair'],
        etaText: '10 mins',
        distanceText: '1 km',
        isAvailable: true,
        photoPath: 'assets/images/mechanic.png',
        vehicleCategories: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
      );

      expect(model.vehicleCategories, contains('Four Wheeler / Car'));
      expect(model.vehicleCategories, contains('Two Wheeler / Bike'));
    });

    testWidgets('MechanicProfileScreen displays vehicle categories in Specialized In section',
        (tester) async {
      const model = MechanicModel(
        id: 'm_test',
        name: 'Arun Test',
        rating: 4.8,
        reviewCount: 40,
        experienceYears: 5,
        jobsCompleted: 100,
        specialization: 'Engine Repair',
        skillsList: ['Engine Repair'],
        etaText: '10 mins',
        distanceText: '1 km',
        isAvailable: true,
        photoPath: 'assets/images/mechanic.png',
        vehicleCategories: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
      );

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: MechanicProfileScreen(mechanic: model),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Specialized In'), findsOneWidget);
      expect(find.text('Vehicle Categories'), findsOneWidget);
      expect(find.text('Four Wheeler / Car'), findsOneWidget);
      expect(find.text('Two Wheeler / Bike'), findsOneWidget);
    });
  });
}
