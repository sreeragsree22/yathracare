import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/driver/data/models/driver_personal_info_model.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_personal_info_screen.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_review_screen.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/scrap/scrap_section.dart';

void main() {
  group('Driver Provider Features Tests', () {
    test(
        'DriverPersonalInfoModel holds age, services offered, assurances, and vehicle categories',
        () {
      const model = DriverPersonalInfoModel(
        fullName: 'Arun Kumar',
        mobileNumber: '9887534574',
        age: '30',
        servicesOffered: ['Local Rides', 'Airport Drop'],
        safeAndTrusted: true,
        onTimeService: true,
        cleanAndHygiene: false,
        vehicleCategories: ['Hatchback', 'SUV'],
      );

      expect(model.age, '30');
      expect(model.servicesOffered, contains('Local Rides'));
      expect(model.safeAndTrusted, isTrue);
      expect(model.cleanAndHygiene, isFalse);
      expect(model.vehicleCategories, contains('Hatchback'));

      final updated = model.copyWith(age: '31', cleanAndHygiene: true);
      expect(updated.age, '31');
      expect(updated.cleanAndHygiene, isTrue);
    });

    testWidgets(
        'DriverPersonalInfoScreen shows Age as required, services offered, assurances and vehicle categories',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DriverPersonalInfoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Age label and field
      expect(
          find.byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText().contains('Age')),
          findsOneWidget);
      expect(find.byType(TextField), findsWidgets);

      // Verify Vehicle Categories Section
      expect(
          find.byWidgetPredicate((w) =>
              w is RichText &&
              w.text.toPlainText().contains('Vehicle Categories')),
          findsOneWidget);
      expect(find.text('Hatchback'), findsOneWidget);
      expect(find.text('Sedan'), findsOneWidget);
      expect(find.text('SUV'), findsOneWidget);
      expect(find.text('Luxury Cars'), findsOneWidget);

      // Verify Services Offered Section
      expect(
          find.byWidgetPredicate((w) =>
              w is RichText &&
              w.text.toPlainText().contains('Services Offered')),
          findsOneWidget);
      expect(find.text('Local Rides'), findsOneWidget);
      expect(find.text('Outstation'), findsOneWidget);
      expect(find.text('Airport Drop'), findsOneWidget);
      expect(find.text('Cooperate Rides'), findsOneWidget);

      // Verify Service Assurances Section
      expect(find.text('Service Assurances & Features'), findsOneWidget);
      expect(find.text('Safe and Trusted'), findsOneWidget);
      expect(find.text('On Time Service'), findsOneWidget);
      expect(find.text('Clean and Hygiene'), findsOneWidget);
    });

    testWidgets(
        'DriverReviewScreen displays Age, Services Offered, Highlights, and Vehicle Categories',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DriverReviewScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Age'), findsOneWidget);
      expect(find.text('28 Years'), findsOneWidget);
      expect(find.text('Vehicle Categories'), findsOneWidget);
      expect(find.text('Services Offered'), findsOneWidget);
      expect(find.text('Service Highlights'), findsOneWidget);
    });
  });

  group('Vehicle Scrap Provider Pickup Option Tests', () {
    test('ServiceBusinessDetailsModel holds isPickupAvailable', () {
      const details = ServiceBusinessDetailsModel(
        categoryId: 'vehicle_scrap',
        categoryTitle: 'Vehicle Scrap',
        isPickupAvailable: true,
      );
      expect(details.isPickupAvailable, isTrue);

      final updated = details.copyWith(isPickupAvailable: false);
      expect(updated.isPickupAvailable, isFalse);
    });

    testWidgets(
        'ScrapSection displays Yes and No toggle buttons for pickup option',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool pickupAvailable = true;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: ScrapSection(
                  isRegistered: true,
                  onRegisteredChanged: (_) {},
                  isLicensed: true,
                  onLicensedChanged: (_) {},
                  hasExpertStaff: true,
                  onExpertStaffChanged: (_) {},
                  has24x7LiveSupport: true,
                  on24x7LiveSupportChanged: (_) {},
                  noHiddenCharges: true,
                  onNoHiddenChargesChanged: (_) {},
                  isPickupAvailable: pickupAvailable,
                  onPickupAvailableChanged: (val) {
                    setState(() {
                      pickupAvailable = val;
                    });
                  },
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate((w) =>
            w is RichText &&
            w.text.toPlainText().contains('Scrap Vehicle Pickup Option')),
        findsOneWidget,
      );
      expect(find.text('Yes (Available)'), findsOneWidget);
      expect(find.text('No (Not Available)'), findsOneWidget);

      // Tap 'No (Not Available)'
      await tester.tap(find.text('No (Not Available)'));
      await tester.pumpAndSettle();

      expect(pickupAvailable, isFalse);
    });
  });
}
