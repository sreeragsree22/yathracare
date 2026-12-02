import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/branch_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Multi-Branch Onboarding Acceptance Scenarios', () {
    test(
        'Scenario A: Two independent branches maintain separate names, addresses, and contacts',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);

      // Default branch 1
      final branches1 = container.read(branchesProvider);
      expect(branches1.length, 1);
      expect(branches1.first.id, 'branch_1');
      expect(branches1.first.isPrimary, isTrue);

      // Add Branch 2
      final branch2 = branchNotifier.addBranch(name: 'Branch 2 (Kollam)');
      expect(branch2.name, 'Branch 2 (Kollam)');
      expect(branch2.isPrimary, isFalse);

      final branches2 = container.read(branchesProvider);
      expect(branches2.length, 2);

      // Update Branch 1 details
      branchNotifier.updateBranch(branches2[0].copyWith(
        name: 'ABC Auto Care - Trivandrum',
        address: 'MG Road, Trivandrum',
        contactNumber: '9876543210',
      ));

      // Update Branch 2 details
      branchNotifier.updateBranch(branches2[1].copyWith(
        name: 'XYZ Tyre Centre - Kollam',
        address: 'Beach Road, Kollam',
        contactNumber: '9123456789',
      ));

      final updatedBranches = container.read(branchesProvider);
      expect(updatedBranches[0].name, 'ABC Auto Care - Trivandrum');
      expect(updatedBranches[0].address, 'MG Road, Trivandrum');
      expect(updatedBranches[0].contactNumber, '9876543210');

      expect(updatedBranches[1].name, 'XYZ Tyre Centre - Kollam');
      expect(updatedBranches[1].address, 'Beach Road, Kollam');
      expect(updatedBranches[1].contactNumber, '9123456789');

      // Modifying branch 2 must NOT mutate branch 1
      expect(updatedBranches[0].name, isNot(updatedBranches[1].name));
      expect(updatedBranches[0].address, isNot(updatedBranches[1].address));
      expect(updatedBranches[0].contactNumber,
          isNot(updatedBranches[1].contactNumber));
    });

    test(
        'Scenario B: Same branch, multiple services share physical address while keeping separate service configs',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final branch = container.read(branchesProvider).first;

      // Enable workshop & towing on main branch
      final workshopDetails = detailsNotifier.getDetails('workshop', 'Workshop',
          branchId: branch.id);
      final towingDetails =
          detailsNotifier.getDetails('towing', 'Towing', branchId: branch.id);

      // Update workshop-specific field
      detailsNotifier.updateDetails(
        'workshop',
        workshopDetails.copyWith(
          address: 'Main Branch Physical Address, Kochi',
          yearsOfExperience: 7,
          brands: ['Maruti', 'Hyundai'],
        ),
        branchId: branch.id,
      );

      // Update towing-specific field
      detailsNotifier.updateDetails(
        'towing',
        towingDetails.copyWith(
          address: 'Main Branch Physical Address, Kochi',
          paymentMethods: ['Cash', 'UPI'],
        ),
        branchId: branch.id,
      );

      final savedWorkshop = container
          .read(perServiceBusinessDetailsProvider)['${branch.id}:workshop']!;
      final savedTowing = container
          .read(perServiceBusinessDetailsProvider)['${branch.id}:towing']!;

      // Both use the same physical location
      expect(savedWorkshop.address, 'Main Branch Physical Address, Kochi');
      expect(savedTowing.address, 'Main Branch Physical Address, Kochi');

      // Separate service-specific configs
      expect(savedWorkshop.yearsOfExperience, 7);
      expect(savedWorkshop.brands, contains('Maruti'));
      expect(savedTowing.paymentMethods, contains('UPI'));
      expect(savedTowing.yearsOfExperience, isNull);
    });

    test(
        'Scenario C: Different services per branch (enable/disable services per branch)',
        () {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {'workshop', 'towing'}),
        ],
      );
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch2 = branchNotifier.addBranch(name: 'Branch B');

      // Attempt to disable towing on Branch 1 (Primary branch restriction prevents turning services off)
      branchNotifier.setServiceEnabledForBranch('branch_1', 'towing', false);

      // Disable workshop on Branch 2 (Secondary branch can toggle off services)
      branchNotifier.setServiceEnabledForBranch(branch2.id, 'workshop', false);

      final branches = container.read(branchesProvider);
      final b1 = branches.firstWhere((b) => b.id == 'branch_1');
      final b2 = branches.firstWhere((b) => b.id == branch2.id);

      // Primary branch keeps all services enabled
      expect(b1.enabledServiceCategoryIds.contains('workshop'), isTrue);
      expect(b1.enabledServiceCategoryIds.contains('towing'), isTrue);

      // Secondary branch has workshop disabled
      expect(b2.enabledServiceCategoryIds.contains('workshop'), isFalse);
      expect(b2.enabledServiceCategoryIds.contains('towing'), isTrue);
    });

    test('Scenario D: Working hours are independent per branch', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      branchNotifier.addBranch(name: 'Branch 2');

      branchNotifier.updateBranch(
        container.read(branchesProvider)[0].copyWith(
              workingDays: 'Mon-Sat',
              workingHours: '09:00 AM - 06:00 PM',
            ),
      );

      branchNotifier.updateBranch(
        container.read(branchesProvider)[1].copyWith(
              workingDays: 'Mon-Sun',
              workingHours: '08:00 AM - 10:00 PM',
            ),
      );

      final branches = container.read(branchesProvider);
      expect(branches[0].workingDays, 'Mon-Sat');
      expect(branches[0].workingHours, '09:00 AM - 06:00 PM');

      expect(branches[1].workingDays, 'Mon-Sun');
      expect(branches[1].workingHours, '08:00 AM - 10:00 PM');
    });

    test('Scenario E: Photos and staff are branch-aware', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final staffNotifier = container.read(perServiceStaffProvider.notifier);

      // Allocate staff to Branch 1 and Branch 2
      staffNotifier.updateBranchStaffCount('workshop', 'branch_1', 5);
      staffNotifier.updateBranchStaffCount('workshop', 'branch_2', 3);

      final staff = container.read(perServiceStaffProvider)['workshop']!;
      expect(staff.branchStaffAllocation['branch_1'], 5);
      expect(staff.branchStaffAllocation['branch_2'], 3);
    });

    test(
        'Scenario F: Brand overrides (apply to all branches then override individual branch)',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Apply initial brand selection across all branches
      detailsNotifier
          .applyBrandsToAllBranches('workshop', ['Toyota', 'Honda', 'Hyundai']);

      final mapAfterApply = container.read(perServiceBusinessDetailsProvider);
      expect(mapAfterApply['branch_1:workshop']?.brands,
          ['Toyota', 'Honda', 'Hyundai']);
      expect(mapAfterApply['${branch2.id}:workshop']?.brands,
          ['Toyota', 'Honda', 'Hyundai']);

      // Override Branch 2 with custom brands
      final branch2Details = mapAfterApply['${branch2.id}:workshop']!;
      detailsNotifier.updateDetails(
        'workshop',
        branch2Details.copyWith(brands: ['BMW', 'Mercedes-Benz']),
        branchId: branch2.id,
      );

      final mapAfterOverride =
          container.read(perServiceBusinessDetailsProvider);
      expect(mapAfterOverride['branch_1:workshop']?.brands,
          ['Toyota', 'Honda', 'Hyundai']);
      expect(mapAfterOverride['${branch2.id}:workshop']?.brands,
          ['BMW', 'Mercedes-Benz']);
    });

    test(
        'Scenario G: Branch validation validates names, addresses, and at least 1 enabled service',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final branch2 = branchNotifier.addBranch(name: 'Branch 2');

      // Make branch 2 invalid (empty address)
      branchNotifier.updateBranch(branch2.copyWith(address: ''));

      var validation = container.read(branchValidationProvider);
      expect(validation.isValid, isFalse);
      expect(
          validation.errors
              .any((e) => e.contains('Branch 2: Address is required')),
          isTrue);

      // Fix address, and remove all enabled services for Branch 2 (secondary branch toggle OFF)
      branchNotifier.updateBranch(branch2.copyWith(
        address: '123 Valid St',
        enabledServiceCategoryIds: {},
      ));

      // Secondary branch with services OFF skips service validation and is valid!
      validation = container.read(branchValidationProvider);
      expect(validation.isValid, isTrue);

      // But removing services from the primary branch MUST fail validation
      final mainBranch = container.read(branchesProvider).firstWhere((b) => b.isPrimary);
      branchNotifier.updateBranch(mainBranch.copyWith(
        enabledServiceCategoryIds: {},
      ));
      validation = container.read(branchValidationProvider);
      expect(validation.isValid, isFalse);
      expect(
          validation.errors.any((e) => e.contains(
              'Main Branch: At least one service category must be enabled')),
          isTrue);

      // Restore primary branch services
      branchNotifier.updateBranch(mainBranch.copyWith(
        enabledServiceCategoryIds: {'workshop'},
      ));

      validation = container.read(branchValidationProvider);
      expect(validation.isValid, isTrue);
    });

    test('Scenario I: Single branch backwards compatibility', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branches = container.read(branchesProvider);
      expect(branches.length, 1);
      expect(branches.first.id, 'branch_1');
      expect(branches.first.isPrimary, isTrue);

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      detailsNotifier.updateDetails(
        'workshop',
        const ServiceBusinessDetailsModel(
          categoryId: 'workshop',
          categoryTitle: 'Workshop',
          businessName: 'Single Branch Workshop',
          address: 'Single Address, Kochi',
          contactNumbers: ['9998887776'],
          whatsappNumbers: ['9998887776'],
        ),
        branchId: 'branch_1',
      );

      final map = container.read(perServiceBusinessDetailsProvider);
      // Legacy single key and composite key both work
      expect(map['workshop']?.businessName, 'Single Branch Workshop');
      expect(map['branch_1:workshop']?.businessName, 'Single Branch Workshop');
    });

    testWidgets(
        'Scenario H & UI: Two Rows of Tabs rendered in BusinessDetailsScreen',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(450, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: BusinessDetailsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Row 1: Service category navigation tabs
      expect(find.byType(ServiceNavigationTabsBar), findsOneWidget);

      // Row 2: Branch navigation tabs
      expect(find.byType(BranchNavigationTabsBar), findsOneWidget);

      // Initial tab has Main Branch
      expect(find.text('Main Branch'), findsWidgets);

      // Add Branch button is visible
      expect(find.text('+ Add Branch'), findsOneWidget);

      // Tap + Add Branch
      await tester.tap(find.text('+ Add Branch'));
      await tester.pumpAndSettle();

      // Branch 2 should now appear in the tabs
      expect(find.text('Branch 2'), findsWidgets);
    });

    testWidgets(
        'Scenario J: ProviderProfileScreen displays all configured branches',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(450, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Add a second branch before pumping
      container
          .read(branchesProvider.notifier)
          .addBranch(name: 'Branch 2 (Kollam)');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(showSubmitForApproval: true),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Must display Configured Branches overview card
      expect(find.text('Configured Branches (2)'), findsOneWidget);
      expect(find.text('PRIMARY BRANCH (HQ)'), findsOneWidget);
      expect(find.text('BRANCH 2 (KOLLAM)'), findsOneWidget);
    });
  });
}
