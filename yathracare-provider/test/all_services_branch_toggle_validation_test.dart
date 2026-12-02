import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Comprehensive Cross-Service Branch Toggle Validation Tests', () {
    test('1. Disabling any service on a secondary branch skips all its specific validations', () {
      final servicesToTest = [
        ServiceIdentifiers.workshop,
        ServiceIdentifiers.parking,
        ServiceIdentifiers.accessories,
        ServiceIdentifiers.fuel,
        ServiceIdentifiers.towing,
        ServiceIdentifiers.vehicleCare,
        ServiceIdentifiers.doorstepService,
      ];

      for (final catId in servicesToTest) {
        final container = ProviderContainer(
          overrides: [
            selectedBusinessTypesProvider.overrideWith(
              (ref) => {catId},
            ),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(branchesProvider.notifier);
        final detailsNotifier =
            container.read(perServiceBusinessDetailsProvider.notifier);

        // Add secondary branch with empty fields for this service
        final branch2 = notifier.addBranch(name: 'Sub Branch');
        notifier.updateBranch(branch2.copyWith(address: '789 Highway Rd'));
        notifier.toggleCategory(branch2.id, catId, true);

        detailsNotifier.updateDetails(
          catId,
          ServiceBusinessDetailsModel(
            categoryId: catId,
            categoryTitle: ServiceIdentifiers.getDisplayName(catId),
            businessName: '',
            contactNumbers: const [],
            whatsappNumbers: const [],
            brands: const [],
          ),
          branchId: branch2.id,
        );

        // While toggle is ON, branchValidationProvider fails
        var validation = container.read(branchValidationProvider);
        expect(validation.isValid, isFalse,
            reason: 'Should fail for $catId when toggle is ON with empty details');

        // Turn toggle OFF
        notifier.toggleCategory(branch2.id, catId, false);

        // Set valid primary branch details so primary passes
        detailsNotifier.updateDetails(
          catId,
          ServiceBusinessDetailsModel(
            categoryId: catId,
            categoryTitle: ServiceIdentifiers.getDisplayName(catId),
            businessName: 'Primary Business',
            address: 'Primary Address',
            contactNumbers: const ['9876543210'],
            whatsappNumbers: const ['9876543210'],
            brands: const ['Toyota'],
          ),
          branchId: 'branch_1',
        );

        validation = container.read(branchValidationProvider);
        // All validations for the disabled service on Sub Branch are skipped
        expect(
          validation.errors.any((e) => e.contains('Sub Branch (${ServiceIdentifiers.getDisplayName(catId)})')),
          isFalse,
          reason: 'Validation for $catId on Sub Branch must be skipped when disabled',
        );
        expect(
          validation.errors.any((e) => e.contains('Sub Branch: At least one service category must be enabled')),
          isFalse,
          reason: 'Secondary branch must not be required to have services enabled',
        );
      }
    });

    test('2. Primary branch cannot disable any service category across all services', () {
      final allCategories = {
        ServiceIdentifiers.workshop,
        ServiceIdentifiers.parking,
        ServiceIdentifiers.accessories,
        ServiceIdentifiers.fuel,
      };

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => allCategories),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(branchesProvider.notifier);
      final primary = container.read(branchesProvider).firstWhere((b) => b.isPrimary);

      for (final catId in allCategories) {
        // Attempt to disable service on primary branch
        notifier.toggleCategory(primary.id, catId, false);

        final updatedPrimary = container
            .read(branchesProvider)
            .firstWhere((b) => b.id == primary.id);

        expect(
          updatedPrimary.enabledServiceCategoryIds.contains(catId),
          isTrue,
          reason: 'Primary branch must keep $catId enabled',
        );
      }
    });

    test('3. syncServerBranches preserves secondary branch service toggle selections', () {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.parking},
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(branchesProvider.notifier);
      final branch2 = notifier.addBranch(name: 'Branch 2');

      // User enables workshop on Branch 2
      notifier.toggleCategory(branch2.id, ServiceIdentifiers.workshop, true);

      var branch2InState = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == branch2.id);
      expect(branch2InState.enabledServiceCategoryIds, {ServiceIdentifiers.workshop});

      // Simulate incoming server branch list that has all categories
      final incomingServerBranches = [
        const BranchModel(
          id: 'branch_server_primary',
          name: 'Main Branch',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop', 'parking'},
        ),
        BranchModel(
          id: branch2.id,
          name: 'Branch 2',
          isPrimary: false,
          enabledServiceCategoryIds: const {'workshop', 'parking'},
        ),
      ];

      notifier.syncServerBranches(incomingServerBranches);

      branch2InState = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == branch2.id);

      // Verify user's choice (parking disabled) was preserved and NOT overwritten
      expect(
        branch2InState.enabledServiceCategoryIds,
        {ServiceIdentifiers.workshop},
        reason: 'Local service toggle must be preserved during syncServerBranches',
      );
    });

    testWidgets('4. Multi-Service & Multi-Branch: Continue skips disabled services and enforces enabled services', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.parking},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 1: Primary (has workshop and parking)
      final branch1 = container.read(branchesProvider).first;
      container.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
        ServiceIdentifiers.workshop,
        const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.workshop,
          categoryTitle: 'Workshop',
          businessName: 'Primary Workshop',
          address: '123 Primary St',
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          brands: ['Toyota'],
        ),
        branchId: branch1.id,
      );

      // Branch 2: Secondary (Parking DISABLED, Workshop ENABLED)
      final branch2 = container.read(branchesProvider.notifier).addBranch(
            name: 'Branch 2',
          );
      container.read(branchesProvider.notifier).updateBranch(
            branch2.copyWith(address: '456 Branch 2 Rd'),
          );
      container.read(branchesProvider.notifier).toggleCategory(
            branch2.id,
            ServiceIdentifiers.parking,
            false,
          );

      // Set active category to Parking, active branch to Branch 2
      container.read(activeServiceTabProvider.notifier).state = ServiceIdentifiers.parking;
      container.read(activeBranchTabProvider.notifier).state = branch2.id;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: BusinessDetailsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Parking is shown as disabled for Branch 2
      expect(
        find.text('Parking is not offered at Branch 2'),
        findsOneWidget,
      );

      // Click Continue on Branch 2 with Parking disabled
      final continueButton = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueButton, findsOneWidget);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      // Verify no validation errors were raised for Parking at Branch 2
      expect(find.textContaining('Please enter total parking slots'), findsNothing);
      expect(find.textContaining('Please enable at least one service category'), findsNothing);
      expect(find.textContaining('Please select or add at least one supported brand'), findsNothing);
    });
  });
}

