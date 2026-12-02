import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  Widget buildTestApp({required ProviderContainer container}) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: const BusinessDetailsScreen(),
        routes: {
          AppRouter.servicesPhotos: (context) => const Scaffold(
                body: Text('SERVICES_PHOTOS_SCREEN'),
              ),
        },
      ),
    );
  }

  void setupValidWorkshopDetails(ProviderContainer container, String branchId) {
    final detailsNotifier =
        container.read(perServiceBusinessDetailsProvider.notifier);
    final current = detailsNotifier.getDetails(
        ServiceIdentifiers.workshop, 'Workshop',
        branchId: branchId);
    detailsNotifier.updateDetails(
      ServiceIdentifiers.workshop,
      current.copyWith(
        businessName: 'Valid Workshop $branchId',
        address: '123 Test Street, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        yearsOfExperience: 5,
        supportedVehicleTypes: ['Two Wheeler', 'Four Wheeler'],
        brands: ['Maruti Suzuki', 'Hyundai'],
        serviceArea: '10km',
      ),
      branchId: branchId,
    );
  }

  void setupValidEvDetails(ProviderContainer container, String branchId) {
    final detailsNotifier =
        container.read(perServiceBusinessDetailsProvider.notifier);
    final current = detailsNotifier.getDetails(
        ServiceIdentifiers.evCharging, 'EV Charging',
        branchId: branchId);
    detailsNotifier.updateDetails(
      ServiceIdentifiers.evCharging,
      current.copyWith(
        businessName: 'Valid EV $branchId',
        address: '123 Test Street, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        totalEvSlots: 4,
        availableEvSlots: 4,
        amenities: ['Restroom', 'Wi-Fi'],
        stationHighlights: ['24/7 Access'],
      ),
      branchId: branchId,
    );
  }

  void setupValidFuelDetails(ProviderContainer container, String branchId, {String? address}) {
    final detailsNotifier =
        container.read(perServiceBusinessDetailsProvider.notifier);
    final current = detailsNotifier.getDetails(
        ServiceIdentifiers.fuel, 'Fuel Service',
        branchId: branchId);
    detailsNotifier.updateDetails(
      ServiceIdentifiers.fuel,
      current.copyWith(
        businessName: 'Valid Fuel $branchId',
        address: address ?? '123 Fuel Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        serviceArea: '20 km',
        yearsOfExperience: 3,
        availableFuelTypes: ['Petrol', 'Diesel'],
        amenities: ['Air Filling', 'Restroom'],
        stationHighlights: ['24/7 Service'],
        paymentMethods: ['Cash', 'UPI'],
      ),
      branchId: branchId,
    );
  }

  void setupValidDetailingDetails(ProviderContainer container, String branchId, {String? address}) {
    final detailsNotifier =
        container.read(perServiceBusinessDetailsProvider.notifier);
    final current = detailsNotifier.getDetails(
        ServiceIdentifiers.vehicleDetailing, 'Vehicle Detailing',
        branchId: branchId);
    detailsNotifier.updateDetails(
      ServiceIdentifiers.vehicleDetailing,
      current.copyWith(
        businessName: 'Valid Detailing ',
        address: address ?? '123 Detailing Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        supportedVehicleTypes: ['Four Wheeler'],
        languages: ['English', 'Malayalam'],
        yearsOfExperience: 2,
      ),
      branchId: branchId,
    );
  }

  group('Sequential Branch Navigation Tests', () {
    testWidgets(
        'Scenario 1: One service with one branch continues directly to servicesPhotos',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123 Test Street, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
            ),
          );
      setupValidWorkshopDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Find CONTINUE button
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Should have navigated to SERVICES_PHOTOS_SCREEN
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 2: One service with multiple branches navigates through each branch sequentially',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: '123 Main Street',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidWorkshopDetails(container, branch1.id);

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id);

      final branch3 = branchNotifier.addBranch(name: 'Branch 3');
      branchNotifier.updateBranch(
        branch3.copyWith(
          address: '789 Third Street',
          latitude: 9.9330,
          longitude: 76.2690,
        ),
      );
      setupValidWorkshopDetails(container, branch3.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Currently on Branch 1
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Tap CONTINUE on Branch 1 -> should go to Branch 2
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Tap CONTINUE on Branch 2 -> should go to Branch 3
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch3.id);
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Tap CONTINUE on Branch 3 -> should navigate to SERVICES_PHOTOS_SCREEN
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 3: Multiple services with one branch each navigates from service 1 to service 2',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {
                ServiceIdentifiers.workshop,
                ServiceIdentifiers.evCharging,
              }),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123 Main Street',
              latitude: 9.9312,
              longitude: 76.2673,
            ),
          );
      setupValidWorkshopDetails(container, branch1.id);
      setupValidEvDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Starts on Workshop, Branch 1
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.workshop);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Tap CONTINUE -> moves to EV Charging, Branch 1
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Tap CONTINUE on EV Charging -> finishes flow
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 4: Multiple services with multiple branches follows full sequential order',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {
                ServiceIdentifiers.workshop,
                ServiceIdentifiers.evCharging,
              }),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: '123 Main Street',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidWorkshopDetails(container, branch1.id);
      setupValidEvDetails(container, branch1.id);

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id);
      setupValidEvDetails(container, branch2.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // 1. Workshop Branch 1
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.workshop);
      expect(container.read(activeBranchTabProvider), branch1.id);

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // 2. Click Continue -> Workshop Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.workshop);
      expect(container.read(activeBranchTabProvider), branch2.id);

      // 3. Click Continue -> EV Charging Branch 1 (Primary)
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // 4. Click Continue -> EV Charging Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider),
          container.read(branchesProvider)[1].id);

      // 5. Click Continue -> Next onboarding screen
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 5: Service with 1 branch followed by service with 2 branches skips directly to next service',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {
                ServiceIdentifiers.workshop,
                ServiceIdentifiers.evCharging,
              }),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: '123 Main Street',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidWorkshopDetails(container, branch1.id);
      setupValidEvDetails(container, branch1.id);

      // Branch 2 only offers EV Charging (disabled for workshop)
      final branch2 = branchNotifier.addBranch(name: 'Branch 2 (EV only)');
      branchNotifier.setServiceEnabledForBranch(
          branch2.id, ServiceIdentifiers.workshop, false);
      branchNotifier.setServiceEnabledForBranch(
          branch2.id, ServiceIdentifiers.evCharging, true);
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 EV Hub Street',
          latitude: 9.9320,
          longitude: 76.2680,
          enabledServiceCategoryIds: {ServiceIdentifiers.evCharging},
        ),
      );
      setupValidEvDetails(container, branch2.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // On Workshop Branch 1
      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.workshop);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Workshop Branch 1 Continue advances to Branch 2
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Workshop is disabled on Branch 2, clicking Continue advances to EV Charging Branch 1!
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Next in EV Charging is Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeServiceTabProvider),
          ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Next finishes flow
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 6: Service deselection excludes deselected service from navigation',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {
                ServiceIdentifiers.workshop,
                ServiceIdentifiers.evCharging,
              }),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123 Main Street',
              latitude: 9.9312,
              longitude: 76.2673,
            ),
          );
      setupValidWorkshopDetails(container, branch1.id);
      setupValidEvDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Now deselect EV Charging dynamically
      container.read(selectedBusinessTypesProvider.notifier).state = {
        ServiceIdentifiers.workshop
      };
      await tester.pumpAndSettle();

      // Continue on Workshop should now directly finish without navigating to EV Charging
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 7: Going back to edit a branch saves updated data without creating duplicate branches',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: '123 Main Street',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidWorkshopDetails(container, branch1.id);

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Navigate to Branch 2
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Now click BACK button
      final backBtn = find.text('BACK');
      expect(backBtn, findsOneWidget);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Should be back on Branch 1
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Verify branch count is still 2 (no duplicate branch created)
      expect(container.read(branchesProvider).length, 2);

      // Tap CONTINUE again to advance to Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeBranchTabProvider), branch2.id);
      expect(container.read(branchesProvider).length, 2);
    });

    testWidgets(
        'Scenario 8: Invalid form remains on the current branch and displays error',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      // Invalidate Branch 1 by clearing address
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: '',
          latitude: null,
          longitude: null,
        ),
      );

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Attempt to Continue
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Must remain on Branch 1
      expect(container.read(activeBranchTabProvider), branch1.id);
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // SnackBar error should be visible
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets(
        'Scenario 9: Branch 2 with valid address and all Fuel Service fields completed navigates cleanly without address validation error',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.fuel}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: 'Branch 1 Main Fuel Station, Kochi',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidFuelDetails(container, branch1.id);

      // Add Branch 2 with valid address
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: 'Branch 2 Fuel Station, Kakkanad',
          latitude: 9.9980,
          longitude: 76.3500,
        ),
      );
      setupValidFuelDetails(container, branch2.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // Continue from Branch 1 to Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Continue from Branch 2 -> should advance to servicesPhotos without error
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Must succeed and navigate to next screen (servicesPhotos)
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
      // Must NOT show address validation error
      expect(find.text('Please enter address for Branch 2 in Branch 2 - Fuel Service'),
          findsNothing);
    });

    testWidgets(
        'Scenario 10: Branch 2 with genuinely empty address displays required address validation error and halts',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.fuel}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: 'Branch 1 Main Fuel Station, Kochi',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidFuelDetails(container, branch1.id);

      // Add Branch 2 with EMPTY address and fuel enabled
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.setServiceEnabledForBranch(
          branch2.id, ServiceIdentifiers.fuel, true);
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '',
          latitude: 9.9980,
          longitude: 76.3500,
          enabledServiceCategoryIds: {ServiceIdentifiers.fuel},
        ),
      );
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final currentB2 = detailsNotifier.getDetails(
          ServiceIdentifiers.fuel, 'Fuel Service',
          branchId: branch2.id);
      detailsNotifier.updateDetails(
        ServiceIdentifiers.fuel,
        currentB2.copyWith(
          businessName: 'Valid Fuel Branch 2',
          address: '',
          locations: const [],
          latitude: 9.9980,
          longitude: 76.3500,
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          serviceArea: '20 km',
          yearsOfExperience: 3,
          availableFuelTypes: ['Petrol', 'Diesel'],
          amenities: ['Air Filling', 'Restroom'],
          stationHighlights: ['24/7 Service'],
          paymentMethods: ['Cash', 'UPI'],
        ),
        branchId: branch2.id,
      );

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // Continue from Branch 1 to Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Continue on Branch 2 with empty address
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Must remain on Branch 2
      expect(container.read(activeBranchTabProvider), branch2.id);
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Must display address error SnackBar
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets(
        'Scenario 11: Multi-branch address isolation ensures Branch 1 and Branch 2 retain separate addresses',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.fuel}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: 'Branch 1 Unique Address, Marine Drive',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidFuelDetails(container, branch1.id,
          address: 'Branch 1 Unique Address, Marine Drive');

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: 'Branch 2 Unique Address, Infopark',
          latitude: 10.0100,
          longitude: 76.3600,
        ),
      );
      setupValidFuelDetails(container, branch2.id,
          address: 'Branch 2 Unique Address, Infopark');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // Verify Branch 1
      expect(container.read(activeBranchTabProvider), branch1.id);

      // Move to Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Go back to Branch 1
      final backBtn = find.text('BACK');
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Verify Branch 1 retains its address
      final b1After = container.read(branchesProvider).firstWhere((b) => b.id == branch1.id);
      final b2After = container.read(branchesProvider).firstWhere((b) => b.id == branch2.id);

      expect(b1After.address, 'Branch 1 Unique Address, Marine Drive');
      expect(b2After.address, 'Branch 2 Unique Address, Infopark');
      expect(b1After.address, isNot(equals(b2After.address)));
    });

    testWidgets(
        'Scenario 12: Typing address in UI for Branch 2 synchronizes with branchesProvider and passes validation on CONTINUE',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.fuel}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: 'Branch 1 Valid Address',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      setupValidFuelDetails(container, branch1.id,
          address: 'Branch 1 Valid Address');

      // Branch 2 is added as a draft with empty address
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      setupValidFuelDetails(container, branch2.id, address: '');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // Continue from Branch 1 to Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Branch 2 initially has empty address in branchesProvider
      final b2Initial = container.read(branchesProvider).firstWhere((b) => b.id == branch2.id);
      expect(b2Initial.address, isEmpty);

      // Now enter the address into the Address field for Branch 2
      final addressField = find.widgetWithText(TextFormField, '').first;
      await tester.enterText(addressField, 'MG Road, Branch 2 Address, Ernakulam');
      await tester.pumpAndSettle();

      // Tap CONTINUE
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify that validation passed and branch2 now has the entered address
      final b2After = container.read(branchesProvider).firstWhere((b) => b.id == branch2.id);
      expect(b2After.address, 'MG Road, Branch 2 Address, Ernakulam');
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Scenario 13: Multiple services (EV Charging + Vehicle Detailing) allows disabling Branch 2 for Vehicle Detailing and continuing',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {
                ServiceIdentifiers.evCharging,
                ServiceIdentifiers.vehicleDetailing,
              }),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch1 = container.read(branchesProvider).first;
      branchNotifier.updateBranch(
        branch1.copyWith(
          address: 'Branch 1 Main Road',
          latitude: 9.9312,
          longitude: 76.2673,
        ),
      );
      // Branch 1 provides both EV Charging and Vehicle Detailing
      setupValidEvDetails(container, branch1.id);
      setupValidDetailingDetails(container, branch1.id, address: 'Branch 1 Main Road');

      // Branch 2 provides only EV Charging
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: 'Branch 2 Secondary Road',
          latitude: 9.9400,
          longitude: 76.2800,
          enabledServiceCategoryIds: {ServiceIdentifiers.evCharging},
        ),
      );
      setupValidEvDetails(container, branch2.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');

      // 1. On EV Charging, Branch 1 -> Tap CONTINUE -> goes to EV Charging, Branch 2
      expect(container.read(activeServiceTabProvider), ServiceIdentifiers.evCharging);
      expect(container.read(activeBranchTabProvider), branch1.id);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // 2. On EV Charging, Branch 2 -> Tap CONTINUE -> completes EV Charging and moves to Vehicle Detailing, Branch 1
      expect(container.read(activeBranchTabProvider), branch2.id);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeServiceTabProvider), ServiceIdentifiers.vehicleDetailing);
      expect(container.read(activeBranchTabProvider), branch1.id);

      // 3. On Vehicle Detailing, Branch 1 -> Tap CONTINUE -> moves to Vehicle Detailing, Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Branch 2 has vehicle detailing disabled (offersActiveCategory = false)
      final branch2Current = container.read(branchesProvider).firstWhere((b) => b.id == branch2.id);
      expect(branch2Current.enabledServiceCategoryIds.contains(ServiceIdentifiers.vehicleDetailing), isFalse);

      // Verify the UI shows that the service is disabled at this branch
      expect(find.text('Vehicle Detailing is not offered at Branch 2'), findsOneWidget);

      // Verify the switch is present and toggled OFF
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      final Switch switchWidget = tester.widget(switchFinder);
      expect(switchWidget.value, isFalse);

      // 4. On Vehicle Detailing, Branch 2 with service disabled -> Tap CONTINUE
      // Should successfully advance without demanding form completion for Branch 2
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify that it successfully navigated to SERVICES_PHOTOS_SCREEN
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);

      // Verify final branch state: Branch 1 offers both, Branch 2 offers only EV Charging
      final finalB1 = container.read(branchesProvider).firstWhere((b) => b.id == branch1.id);
      final finalB2 = container.read(branchesProvider).firstWhere((b) => b.id == branch2.id);
      expect(finalB1.enabledServiceCategoryIds, containsAll([ServiceIdentifiers.evCharging, ServiceIdentifiers.vehicleDetailing]));
      expect(finalB2.enabledServiceCategoryIds, contains(ServiceIdentifiers.evCharging));
      expect(finalB2.enabledServiceCategoryIds.contains(ServiceIdentifiers.vehicleDetailing), isFalse);
    });
  });
}
