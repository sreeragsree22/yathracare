import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/driver/data/models/driver_personal_info_model.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_personal_info_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_map_picker_sheet.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Location Models Coordinates Persistence Tests', () {
    test('LocationItemModel serializes and copies latitude and longitude', () {
      const item = LocationItemModel(
        id: 'loc-1',
        name: 'Branch 1',
        address: '123 MG Road, Kochi',
        landmark: 'Near Metro',
        latitude: 9.9312,
        longitude: 76.2673,
      );

      expect(item.latitude, 9.9312);
      expect(item.longitude, 76.2673);

      final json = item.toJson();
      expect(json['latitude'], 9.9312);
      expect(json['longitude'], 76.2673);

      final restored = LocationItemModel.fromJson(json);
      expect(restored.latitude, 9.9312);
      expect(restored.longitude, 76.2673);

      final copied = item.copyWith(latitude: 10.0, longitude: 77.0);
      expect(copied.latitude, 10.0);
      expect(copied.longitude, 77.0);
    });

    test('BusinessDetailsModel serializes and copies latitude and longitude',
        () {
      const model = BusinessDetailsModel(
        businessName: 'Apex Motors',
        ownerName: 'Apex Owner',
        address: 'MG Road',
        landmark: 'Near Metro',
        latitude: 11.2588,
        longitude: 75.7804,
      );

      expect(model.latitude, 11.2588);
      expect(model.longitude, 75.7804);

      final json = model.toJson();
      expect(json['latitude'], 11.2588);
      expect(json['longitude'], 75.7804);

      final restored = BusinessDetailsModel.fromJson(json);
      expect(restored.latitude, 11.2588);
      expect(restored.longitude, 75.7804);
    });

    test(
        'ServiceBusinessDetailsModel serializes and copies latitude and longitude',
        () {
      const model = ServiceBusinessDetailsModel(
        categoryId: 'workshop',
        categoryTitle: 'Workshop',
        latitude: 9.9816,
        longitude: 76.2999,
      );

      expect(model.latitude, 9.9816);
      expect(model.longitude, 76.2999);

      final json = model.toJson();
      expect(json['latitude'], 9.9816);
      expect(json['longitude'], 76.2999);

      final restored = ServiceBusinessDetailsModel.fromJson(json);
      expect(restored.latitude, 9.9816);
      expect(restored.longitude, 76.2999);

      final updated = model.copyWith(latitude: 10.5, longitude: 76.2);
      expect(updated.latitude, 10.5);
      expect(updated.longitude, 76.2);
    });

    test(
        'MechanicPersonalInfoModel and DriverPersonalInfoModel store coordinates',
        () {
      const mechanic = MechanicPersonalInfoModel(
        fullName: 'John Mechanic',
        mobileNumber: '9876543210',
        latitude: 9.93,
        longitude: 76.26,
      );
      expect(mechanic.latitude, 9.93);
      expect(mechanic.longitude, 76.26);
      expect(mechanic.toJson()['latitude'], 9.93);

      const driver = DriverPersonalInfoModel(
        fullName: 'Jane Driver',
        mobileNumber: '9876543210',
        latitude: 8.5241,
        longitude: 76.9366,
      );
      expect(driver.latitude, 8.5241);
      expect(driver.longitude, 76.9366);
      expect(driver.toJson()['latitude'], 8.5241);
    });
  });

  group('BusinessLocationMapCard Widget Tests', () {
    testWidgets('Renders unselected state with Pick on Map button',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessLocationMapCard(
              latitude: null,
              longitude: null,
              onPickLocation: () {},
            ),
          ),
        ),
      );

      expect(find.text('Map Business Pin'), findsOneWidget);
      expect(find.text('Pick on Map'), findsOneWidget);
      expect(find.text('Pick exact GPS location on interactive map'),
          findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    });

    testWidgets('Renders selected coordinates and allows clearing',
        (tester) async {
      bool cleared = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessLocationMapCard(
              latitude: 9.9312,
              longitude: 76.2673,
              onPickLocation: () {},
              onClearLocation: () {
                cleared = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Business Pin Confirmed'), findsOneWidget);
      expect(find.textContaining('9.93120'), findsOneWidget);
      expect(find.textContaining('76.26730'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();

      expect(cleared, isTrue);
    });
  });

  group('BusinessDetailsScreen Map Integration Tests', () {
    testWidgets(
        'BusinessDetailsScreen displays BusinessLocationMapCard alongside Address and Landmark',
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
            selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
            activeServiceTabProvider.overrideWith((ref) => 'workshop'),
          ],
          child: const MaterialApp(
            home: BusinessDetailsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check text-based Address and Landmark exist unchanged
      expect(find.text('Address'), findsWidgets);
      expect(find.text('Landmark'), findsOneWidget);

      // Check BusinessLocationMapCard exists and is optional
      expect(find.byType(BusinessLocationMapCard), findsOneWidget);
      expect(find.textContaining('Map Business Pin'), findsOneWidget);
      expect(find.text('Pick on Map'), findsOneWidget);
    });

    testWidgets(
        'BusinessLocationMapCard does not overflow in narrow container (down to 260px)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 270, // Simulates 360px phone with screen + card margins
                child: BusinessLocationMapCard(
                  latitude: null,
                  longitude: null,
                  onPickLocation: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Pick on Map'), findsOneWidget);
      expect(find.text('Map Business Pin'), findsOneWidget);
    });

    testWidgets(
        'BusinessLocationMapCard confirmed state does not overflow in narrow container (down to 260px)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 270,
                child: BusinessLocationMapCard(
                  latitude: 9.931234,
                  longitude: 76.267321,
                  address: '123 MG Road, Ernakulam, Kerala',
                  onPickLocation: () {},
                  onClearLocation: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Business Pin Confirmed'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
    });

    testWidgets(
        'Service details does not require map coordinates (Pick on Map is optional)',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
          activeServiceTabProvider.overrideWith((ref) => 'workshop'),
        ],
      );
      addTearDown(container.dispose);

      // Setup workshop details with address but WITHOUT latitude/longitude
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails('workshop', 'Workshop');
      detailsNotifier.updateDetails(
        'workshop',
        current.copyWith(
          businessName: 'No Map Workshop',
          address: '456 MG Road, Ernakulam',
          latitude: null,
          longitude: null,
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          yearsOfExperience: 5,
          supportedVehicleTypes: ['Two Wheeler'],
          brands: ['Honda'],
          serviceArea: '10km',
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const BusinessDetailsScreen(),
            routes: {
              AppRouter.servicesPhotos: (context) => const Scaffold(
                    body: Text('SERVICES_PHOTOS_SCREEN'),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure Map Business Pin card does not show red required asterisk
      final mapCard = tester.widget<BusinessLocationMapCard>(
          find.byType(BusinessLocationMapCard));
      expect(mapCard.isRequired, isFalse);

      // Tap CONTINUE
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Must NOT show "Please pin your business location on the map" error
      expect(find.textContaining('Please pin'), findsNothing);
      // Successfully proceeded to servicesPhotos screen
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });
  });
}
