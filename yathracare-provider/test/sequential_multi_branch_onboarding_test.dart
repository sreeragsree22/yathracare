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
        address: address ?? '123 Test Street, Kochi',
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

  group('Sequential Multi-Branch Onboarding & Bypass Prevention Tests', () {
    testWidgets(
        'Requirement 1: User can add another branch (+ Add Branch) freely at any time during branch management',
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
              address: '123 Main Street',
              latitude: 9.9312,
              longitude: 76.2673,
            ),
          );
      setupValidWorkshopDetails(container, branch1.id, businessName: 'Main Workshop');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(branchesProvider).length, 1);

      // Tap '+ Add Branch' chip
      final addBranchChip = find.text('+ Add Branch');
      expect(addBranchChip, findsOneWidget);
      await tester.tap(addBranchChip);
      await tester.pumpAndSettle();

      // Second branch is created and made active freely without blocking
      expect(container.read(branchesProvider).length, 2);
      expect(container.read(activeBranchTabProvider),
          container.read(branchesProvider)[1].id);
    });

    testWidgets(
        'Requirement 2: Free navigation allows switching between branches freely via tab chips',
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
      setupValidWorkshopDetails(container, branch1.id, businessName: 'HQ Branch');

      // Pre-existing or draft Branch 2
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      branchNotifier.updateBranch(
        branch2.copyWith(
          address: '456 Second Street',
          latitude: 9.9320,
          longitude: 76.2680,
        ),
      );
      setupValidWorkshopDetails(container, branch2.id, businessName: 'Sub Branch');

      // Explicitly set active branch to branch1
      container.read(activeBranchTabProvider.notifier).state = branch1.id;

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch1.id);

      // Tap on Branch 2's badge chip
      final branch2Chip = find.text('Sub Branch');
      expect(branch2Chip, findsOneWidget);
      await tester.tap(branch2Chip);
      await tester.pumpAndSettle();

      // Free tab navigation: Active branch switches to Branch 2
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Tap on Branch 1's badge chip to switch back
      final branch1Chip = find.text('HQ Branch');
      expect(branch1Chip, findsOneWidget);
      await tester.tap(branch1Chip);
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch1.id);
    });

    testWidgets(
        'Requirement 3: Sequential submission rules: Branch 2 Continue button is disabled until Branch 1 is submitted/saved',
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

      // User switches to Branch 2 without Branch 1 being saved
      container.read(activeBranchTabProvider.notifier).state = branch2.id;

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      expect(container.read(activeBranchTabProvider), branch2.id);

      // Find CONTINUE button on Branch 2
      final continueBtnFinder = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtnFinder, findsOneWidget);
      final ElevatedButton continueBtn = tester.widget(continueBtnFinder);

      // Must be disabled (onPressed == null) because prior Branch 1 is not saved
      expect(continueBtn.onPressed, isNull);

      // Informative helper text is shown
      expect(
        find.text('Complete and save previous branch to enable Continue'),
        findsOneWidget,
      );
    });

    testWidgets(
        'Requirement 4: Valid sequential flow saves Branch 1 first, then saves Branch 2',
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

      // Step 1: User is on Branch 1 and clicks CONTINUE
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Branch 1 is saved and marked completed, and active branch advances to Branch 2
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Step 2: User is now on Branch 2 and clicks CONTINUE
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Branch 2 is saved and flow finishes to SERVICES_PHOTOS_SCREEN
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Requirement 5: Review flow allows backward navigation to previously completed Branch 1',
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

      // Complete Branch 1
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Now on Branch 2
      expect(container.read(activeBranchTabProvider), branch2.id);

      final completedBranch1Id = container.read(branchesProvider).first.id;

      // Tap Branch 1 chip to review Branch 1
      final branch1Chip = find.text('Main Workshop');
      expect(branch1Chip, findsOneWidget);
      await tester.ensureVisible(branch1Chip);
      await tester.pumpAndSettle();
      await tester.tap(branch1Chip);
      await tester.pumpAndSettle();

      // Backward navigation to completed branch is allowed
      expect(container.read(activeBranchTabProvider), completedBranch1Id);
    });
  });
}
