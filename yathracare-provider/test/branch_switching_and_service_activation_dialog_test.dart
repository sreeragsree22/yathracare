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

  void setupValidWorkshopDetails(ProviderContainer container, String branchId,
      {String? businessName, String? address}) {
    final detailsNotifier =
        container.read(perServiceBusinessDetailsProvider.notifier);
    final current = detailsNotifier.getDetails(
        ServiceIdentifiers.workshop, 'Workshop',
        branchId: branchId);
    detailsNotifier.updateDetails(
      ServiceIdentifiers.workshop,
      current.copyWith(
        businessName: businessName ?? 'Workshop $branchId',
        address: address ?? '123 Main Street, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        yearsOfExperience: 5,
        supportedVehicleTypes: ['Two Wheeler', 'Four Wheeler'],
        brands: ['Maruti Suzuki'],
        serviceArea: '10km',
      ),
      branchId: branchId,
    );
  }

  group('Branch Switching & Service Activation Dialogue Tests', () {
    testWidgets('1. Primary branch Provide Service is ON by default; Secondary branch is OFF by default', (tester) async {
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
      final primaryBranch = container.read(branchesProvider).first;
      expect(primaryBranch.isPrimary, isTrue);
      expect(primaryBranch.enabledServiceCategoryIds, contains(ServiceIdentifiers.workshop));

      final secondaryBranch = branchNotifier.addBranch(name: 'Branch 2');
      expect(secondaryBranch.isPrimary, isFalse);
      expect(secondaryBranch.enabledServiceCategoryIds, isEmpty); // Disabled by default
    });

    testWidgets('2. Multi-branch Continue on Branch 1 switches to Branch 2 and shows activation dialogue', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
          showBranchDialogsInTestProvider.overrideWith((ref) => true),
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
      setupValidWorkshopDetails(container, branch1.id, businessName: 'Main Workshop');

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id, businessName: 'Second Workshop');

      container.read(activeBranchTabProvider.notifier).state = branch1.id;

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch1.id);

      // Tap CONTINUE on Branch 1
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Switched to Branch 2
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Dialogue popped up asking to activate Workshop at Branch 2
      expect(find.text('Activate Workshop?'), findsOneWidget);
      expect(find.text('Enable Service'), findsOneWidget);
      expect(find.text('Keep Disabled'), findsOneWidget);

      // Tap 'Enable Service'
      await tester.tap(find.text('Enable Service'));
      await tester.pumpAndSettle();

      // Dialogue dismissed and Workshop is now enabled for Branch 2
      expect(find.text('Activate Workshop?'), findsNothing);
      final updatedBranch2 = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == branch2.id);
      expect(updatedBranch2.enabledServiceCategoryIds, contains(ServiceIdentifiers.workshop));
    });

    testWidgets('3. Multi-branch Continue on Branch 1 -> Keep Disabled in dialogue leaves service disabled', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
          showBranchDialogsInTestProvider.overrideWith((ref) => true),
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
      setupValidWorkshopDetails(container, branch1.id, businessName: 'Main Workshop');

      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id, businessName: 'Second Workshop');

      container.read(activeBranchTabProvider.notifier).state = branch1.id;

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Tap CONTINUE on Branch 1
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);
      expect(find.text('Activate Workshop?'), findsOneWidget);

      // Tap 'Keep Disabled'
      await tester.tap(find.text('Keep Disabled'));
      await tester.pumpAndSettle();

      // Dialogue dismissed and Workshop remains disabled for Branch 2
      expect(find.text('Activate Workshop?'), findsNothing);
      final updatedBranch2 = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == branch2.id);
      expect(updatedBranch2.enabledServiceCategoryIds, isEmpty);
    });

    testWidgets('4. Single-branch Continue shows "Add Another Branch?" dialogue', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
          showBranchDialogsInTestProvider.overrideWith((ref) => true),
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
      setupValidWorkshopDetails(container, branch1.id, businessName: 'Main Workshop');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(branchesProvider).length, 1);

      // Tap CONTINUE on single branch
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Add Another Branch dialog appears
      expect(find.text('Add Another Branch?'), findsOneWidget);
      expect(find.text('Add Another Branch'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Tap 'Add Another Branch' in dialogue
      await tester.tap(find.widgetWithText(ElevatedButton, 'Add Another Branch'));
      await tester.pumpAndSettle();

      // New branch was created and selected
      expect(container.read(branchesProvider).length, 2);
      final newBranchId = container.read(branchesProvider)[1].id;
      expect(container.read(activeBranchTabProvider), newBranchId);

      // And activation prompt for new branch appears
      expect(find.text('Activate Workshop?'), findsOneWidget);
    });

    testWidgets('5. Single-branch Continue -> tapping Continue in dialogue advances to next step', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
          showBranchDialogsInTestProvider.overrideWith((ref) => true),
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
      setupValidWorkshopDetails(container, branch1.id, businessName: 'Main Workshop');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Tap CONTINUE on single branch
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(find.text('Add Another Branch?'), findsOneWidget);

      // Tap 'Continue' in dialogue to proceed
      await tester.tap(find.widgetWithText(TextButton, 'Continue'));
      await tester.pumpAndSettle();

      // Advanced to SERVICES_PHOTOS_SCREEN
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });
  });
}

