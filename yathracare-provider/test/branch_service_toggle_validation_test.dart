import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Branch-Level Service Toggle & Validation Tests', () {
    test('Primary branch cannot have its service categories turned off in state', () {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(branchesProvider.notifier);
      final branches = container.read(branchesProvider);
      final primary = branches.firstWhere((b) => b.isPrimary);

      // Attempt to toggle category off for primary branch
      notifier.toggleCategory(primary.id, ServiceIdentifiers.workshop, false);

      final updatedPrimary = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == primary.id);

      // Restriction: Primary branch must remain enabled
      expect(
        updatedPrimary.enabledServiceCategoryIds,
        contains(ServiceIdentifiers.workshop),
      );
    });

    test('Secondary branch toggle OFF removes category and skips service validations in branchValidationProvider', () {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(branchesProvider.notifier);

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Add secondary branch with empty business name for workshop
      final branch2 = notifier.addBranch(name: 'Branch 2');
      notifier.updateBranch(branch2.copyWith(address: '123 MG Road, Kochi'));
      notifier.toggleCategory(branch2.id, ServiceIdentifiers.workshop, true);
      detailsNotifier.updateDetails(
        ServiceIdentifiers.workshop,
        const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.workshop,
          categoryTitle: 'Workshop',
          businessName: '',
          brands: [],
        ),
        branchId: branch2.id,
      );

      // 1. With toggle ON, but empty workshop business details -> validation fails
      var validation = container.read(branchValidationProvider);
      expect(validation.isValid, isFalse);
      expect(
        validation.errors.any((e) => e.contains('Branch 2 (Workshop): Business name is required')),
        isTrue,
      );

      // 2. Turn toggle OFF for secondary branch
      notifier.toggleCategory(branch2.id, ServiceIdentifiers.workshop, false);

      final updatedBranch2 = container
          .read(branchesProvider)
          .firstWhere((b) => b.id == branch2.id);
      expect(updatedBranch2.enabledServiceCategoryIds, isEmpty);

      // 3. With toggle OFF, all service validations for Branch 2 are skipped!
      // Provide valid primary branch details so primary passes
      detailsNotifier.updateDetails(
        ServiceIdentifiers.workshop,
        const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.workshop,
          categoryTitle: 'Workshop',
          businessName: 'Main Auto Care',
          address: 'Main Address',
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          brands: ['Toyota'],
        ),
        branchId: 'branch_1',
      );

      validation = container.read(branchValidationProvider);
      // Secondary branch with toggle OFF does NOT trigger any service validation errors
      expect(
        validation.errors.any((e) => e.contains('Branch 2 (Workshop)')),
        isFalse,
      );
      expect(
        validation.errors.any((e) => e.contains('Branch 2: At least one service category must be enabled')),
        isFalse,
      );
      expect(validation.isValid, isTrue);
    });

    test('Secondary branch still requires valid branch name and address when toggle is OFF', () {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(branchesProvider.notifier);
      final branch2 = notifier.addBranch(name: 'Branch 2');
      // Turn toggle OFF
      notifier.toggleCategory(branch2.id, ServiceIdentifiers.workshop, false);

      // Missing address
      notifier.updateBranch(branch2.copyWith(
        address: '',
        enabledServiceCategoryIds: {},
      ));

      final validation = container.read(branchValidationProvider);
      expect(validation.isValid, isFalse);
      expect(
        validation.errors.any((e) => e.contains('Branch 2: Address is required')),
        isTrue,
      );
    });
  });

  group('UI & Continue Flow Widget Tests', () {
    testWidgets('Primary branch switch is disabled (onChanged is null) and forced ON', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedBusinessTypesProvider.overrideWith(
              (ref) => {ServiceIdentifiers.workshop},
            ),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: BusinessDetailsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find switch
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      final switchWidget = tester.widget<Switch>(switchFinder);
      expect(switchWidget.value, isTrue);
      // onChanged is null for primary branch to prevent turning it OFF
      expect(switchWidget.onChanged, isNull);

      // Verify text indicates primary branch restriction
      expect(
        find.text('Primary branch must actively provide Workshop services.'),
        findsOneWidget,
      );
    });

    testWidgets('Secondary branch allows turning toggle OFF and clicking Continue successfully', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Prepare Primary Branch (already completed and saved)
      final branch1 = container.read(branchesProvider).first;
      container.read(completedBranchServicesProvider.notifier).markCompleted(
            branch1.id,
            ServiceIdentifiers.workshop,
          );
      container.read(completedBranchServicesProvider.notifier).markBranchCreated(
            branch1.id,
          );

      // Add Secondary Branch
      final branch2 = container.read(branchesProvider.notifier).addBranch(
            name: 'Secondary Branch',
          );
      container.read(branchesProvider.notifier).setServiceEnabledForBranch(
            branch2.id,
            ServiceIdentifiers.workshop,
            true,
          );
      container.read(branchesProvider.notifier).updateBranch(
            branch2.copyWith(
              address: '456 Secondary St, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
            ),
          );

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

      // Switch to Secondary Branch tab
      await tester.tap(find.text('Secondary Branch'));
      await tester.pumpAndSettle();

      // Verify switch is enabled for secondary branch
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      final switchWidget = tester.widget<Switch>(switchFinder);
      expect(switchWidget.onChanged, isNotNull);

      // Turn toggle OFF
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Verify disabled banner is shown
      expect(
        find.text('Workshop is not offered at Secondary Branch'),
        findsOneWidget,
      );

      // Click CONTINUE
      final continueButton = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueButton, findsOneWidget);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      // Verify that NO error snackbar like "Please enable at least one service category" or "Fill at least one service" is shown
      expect(find.textContaining('Please enable at least one service category'), findsNothing);
      expect(find.textContaining('Please select or add at least one supported brand'), findsNothing);
    });
  });
}
