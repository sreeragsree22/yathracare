import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('CompletedBranchServicesNotifier Unit Tests', () {
    test('markCompleted normalizes category IDs and tracks branch creation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(completedBranchServicesProvider.notifier);
      notifier.markCompleted('branch_1', 'Workshop');

      final state = container.read(completedBranchServicesProvider);
      expect(state, contains('branch_1:workshop'));
      expect(state, contains('branch:branch_1'));
      expect(notifier.isCompleted('branch_1', 'workshop'), isTrue);
      expect(notifier.isCompleted('branch_1', 'Workshop'), isTrue);
      expect(notifier.isBranchCreated('branch_1'), isTrue);
    });

    test('markUncompleted removes completed service without deleting other branches', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(completedBranchServicesProvider.notifier);
      notifier.markCompleted('branch_1', 'workshop');
      notifier.markCompleted('branch_2', 'workshop');

      notifier.markUncompleted('branch_1', 'workshop');

      expect(notifier.isCompleted('branch_1', 'workshop'), isFalse);
      expect(notifier.isCompleted('branch_2', 'workshop'), isTrue);
    });

    test('migrateBranchId rewrites branch keys cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(completedBranchServicesProvider.notifier);
      notifier.markCompleted('draft_branch_1', 'workshop');
      notifier.markCompleted('draft_branch_1', 'fuel');

      notifier.migrateBranchId('draft_branch_1', 'branch_server_123');

      expect(notifier.isCompleted('draft_branch_1', 'workshop'), isFalse);
      expect(notifier.isCompleted('branch_server_123', 'workshop'), isTrue);
      expect(notifier.isCompleted('branch_server_123', 'fuel'), isTrue);
      expect(notifier.isBranchCreated('branch_server_123'), isTrue);
    });

    test('removeBranchEntries deletes all keys for specified branch', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(completedBranchServicesProvider.notifier);
      notifier.markCompleted('branch_1', 'workshop');
      notifier.markCompleted('branch_2', 'workshop');

      notifier.removeBranchEntries('branch_2');

      expect(notifier.isCompleted('branch_1', 'workshop'), isTrue);
      expect(notifier.isCompleted('branch_2', 'workshop'), isFalse);
      expect(notifier.isBranchCreated('branch_2'), isFalse);
    });
  });

  group('Sequential Branch Submission Validation in BusinessDetailsScreen', () {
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

    testWidgets(
        'Sub-branch Continue button is disabled and shows warning when preceding branch is not submitted',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      const branch1 = BranchModel(
        id: 'branch_1',
        name: 'Main Branch',
        address: '123 MG Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        isPrimary: true,
        enabledServiceCategoryIds: {'workshop'},
      );
      const branch2 = BranchModel(
        id: 'branch_2',
        name: 'Sub Branch Aluva',
        address: '456 Highway, Aluva',
        latitude: 10.1076,
        longitude: 76.3516,
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop'},
      );

      container.read(branchesProvider.notifier).setBranches([branch1, branch2]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};
      container.read(activeServiceTabProvider.notifier).state = 'workshop';
      // Switch active branch tab to Sub Branch directly for testing
      container.read(activeBranchTabProvider.notifier).state = 'branch_2';

      setupValidWorkshopDetails(container, 'branch_1');
      setupValidWorkshopDetails(container, 'branch_2');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Verify that the warning message is displayed
      expect(
        find.textContaining('Please submit details for Main Branch in Workshop by clicking Continue first.'),
        findsOneWidget,
      );

      // Verify Continue button is disabled
      final continueButtonFinder = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueButtonFinder, findsOneWidget);
      final elevatedButton = tester.widget<ElevatedButton>(continueButtonFinder);
      expect(elevatedButton.onPressed, isNull);

      // Now simulate submitting Branch 1
      container
          .read(completedBranchServicesProvider.notifier)
          .markCompleted('branch_1', 'workshop');
      await tester.pumpAndSettle();

      // Warning message should disappear
      expect(
        find.textContaining('Please submit details for Main Branch in Workshop by clicking Continue first.'),
        findsNothing,
      );

      // Continue button should now be enabled
      final updatedElevatedButton = tester.widget<ElevatedButton>(continueButtonFinder);
      expect(updatedElevatedButton.onPressed, isNotNull);
    });

    testWidgets(
        'Tapping locked forward branch badge shows warning message',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      const branch1 = BranchModel(
        id: 'branch_1',
        name: 'Main Branch',
        address: '123 MG Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        isPrimary: true,
        enabledServiceCategoryIds: {'workshop'},
      );
      const branch2 = BranchModel(
        id: 'branch_2',
        name: 'Sub Branch Aluva',
        address: '456 Highway, Aluva',
        latitude: 10.1076,
        longitude: 76.3516,
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop'},
      );

      container.read(branchesProvider.notifier).setBranches([branch1, branch2]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};
      container.read(activeServiceTabProvider.notifier).state = 'workshop';
      container.read(activeBranchTabProvider.notifier).state = 'branch_1';

      setupValidWorkshopDetails(container, 'branch_1');
      setupValidWorkshopDetails(container, 'branch_2');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Tap on Sub Branch chip while Main Branch is unsubmitted
      final subBranchChip = find.text('Valid Workshop branch_2');
      expect(subBranchChip, findsOneWidget);
      await tester.tap(subBranchChip);
      await tester.pumpAndSettle();

      // SnackBar should appear informing provider to submit Main Branch first
      expect(
        find.textContaining('Please submit details for Main Branch in Workshop by clicking Continue first.'),
        findsOneWidget,
      );

      // Should still remain on branch_1
      expect(container.read(activeBranchTabProvider), 'branch_1');
    });

    testWidgets(
        'Branch with service toggle switched off is ignored and does not block progression',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      const branch1 = BranchModel(
        id: 'branch_1',
        name: 'Main Branch',
        address: '123 MG Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        isPrimary: true,
        enabledServiceCategoryIds: {'workshop'},
      );
      const branch2 = BranchModel(
        id: 'branch_2',
        name: 'Disabled Sub Branch',
        address: '456 Highway, Aluva',
        latitude: 10.1076,
        longitude: 76.3516,
        isPrimary: false,
        enabledServiceCategoryIds: {}, // Workshop is disabled here!
      );
      const branch3 = BranchModel(
        id: 'branch_3',
        name: 'Active Sub Branch',
        address: '789 Highway, Angamaly',
        latitude: 10.1976,
        longitude: 76.3816,
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop'},
      );

      container.read(branchesProvider.notifier).setBranches([branch1, branch2, branch3]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};
      container.read(activeServiceTabProvider.notifier).state = 'workshop';

      // Branch 1 is completed
      container
          .read(completedBranchServicesProvider.notifier)
          .markCompleted('branch_1', 'workshop');

      // Active branch is Branch 3
      container.read(activeBranchTabProvider.notifier).state = 'branch_3';

      setupValidWorkshopDetails(container, 'branch_1');
      setupValidWorkshopDetails(container, 'branch_3');

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // Even though branch 2 is not completed, it has workshop disabled, so branch 3 should NOT be blocked
      expect(
        find.textContaining('Please submit details for'),
        findsNothing,
      );

      final continueButtonFinder = find.widgetWithText(ElevatedButton, 'CONTINUE');
      final elevatedButton = tester.widget<ElevatedButton>(continueButtonFinder);
      expect(elevatedButton.onPressed, isNotNull);
    });
  });
}
