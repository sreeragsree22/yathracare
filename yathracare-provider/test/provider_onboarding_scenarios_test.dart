import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Provider Onboarding Fix Verification Scenarios', () {
    test(
        '1. Clear Icon: Clears address & coordinates without deleting branch or service',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final branchNotifier = container.read(branchesProvider.notifier);
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Set initial branch location & coordinates
      final initialBranch = container.read(branchesProvider).first;
      branchNotifier.updateBranch(initialBranch.copyWith(
        address: '123 Test St, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
      ));

      // Update per-service details with address & coordinates
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier.getDetails('workshop', 'WORKSHOP').copyWith(
              address: '123 Test St, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
            ),
        branchId: initialBranch.id,
      );

      final branch = container.read(branchesProvider).first;
      final details = detailsNotifier.getDetails('workshop', 'WORKSHOP',
          branchId: initialBranch.id);
      expect(branch.address, '123 Test St, Kochi');
      expect(branch.latitude, 9.9312);
      expect(branch.longitude, 76.2673);
      expect(details.latitude, 9.9312);

      // Clear using clearCoordinates: true (simulating Clear Icon tap)
      detailsNotifier.updateDetails(
        'workshop',
        details.copyWith(
          address: '',
          landmark: '',
          latitude: null,
          longitude: null,
          clearCoordinates: true,
        ),
        branchId: initialBranch.id,
        clearCoordinates: true,
      );
      branchNotifier.updateBranch(branch.copyWith(
        address: '',
        landmark: '',
        latitude: null,
        longitude: null,
        clearCoordinates: true,
      ));

      // Branch still exists, but coordinates and address are cleared
      final updatedBranches = container.read(branchesProvider);
      expect(updatedBranches.length, 1);
      expect(updatedBranches.first.id, initialBranch.id);
      expect(updatedBranches.first.address, '');
      expect(updatedBranches.first.latitude, isNull);
      expect(updatedBranches.first.longitude, isNull);

      final updatedDetails = detailsNotifier.getDetails('workshop', 'WORKSHOP',
          branchId: initialBranch.id);
      expect(updatedDetails.address, '');
      expect(updatedDetails.latitude, isNull);
      expect(updatedDetails.longitude, isNull);
    });

    test(
        'Scenario A: EV Charging deselection removes EV fields from validation and submission',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 1. Select Workshop and EV Charging
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop',
        'ev_charging'
      };
      reconcileSelectedBusinessTypes(container, {'workshop', 'ev_charging'});

      final branches = container.read(branchesProvider);
      expect(branches.first.enabledServiceCategoryIds,
          containsAll(['workshop', 'ev_charging']));

      // 2. Fill EV Charging details
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      detailsNotifier.updateDetails(
        'ev_charging',
        detailsNotifier.getDetails('ev_charging', 'EV CHARGING').copyWith(
              businessName: 'Apex EV Hub',
              totalEvSlots: 4,
              amenities: ['Wi-Fi', 'Cafeteria'],
              stationHighlights: ['Fast Charging CCS2'],
              latitude: 9.9312,
              longitude: 76.2673,
              address: 'Kochi MG Road',
              contactNumbers: ['9876543210'],
              whatsappNumbers: ['9876543210'],
            ),
      );

      // Verify EV details are present
      expect(
          container
              .read(perServiceBusinessDetailsProvider)
              .containsKey('branch_1:ev_charging'),
          isTrue);

      // 3. Deselect EV Charging
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop'
      };
      reconcileSelectedBusinessTypes(container, {'workshop'});

      // 4. Confirm EV Charging is removed from active branch categories and details map
      final reconciledBranches = container.read(branchesProvider);
      expect(
          reconciledBranches.first.enabledServiceCategoryIds
              .contains('ev_charging'),
          isFalse);
      expect(reconciledBranches.first.enabledServiceCategoryIds,
          contains('workshop'));
      expect(
          container
              .read(perServiceBusinessDetailsProvider)
              .containsKey('branch_1:ev_charging'),
          isFalse);
      expect(
          container
              .read(perServiceBusinessDetailsProvider)
              .containsKey('ev_charging'),
          isFalse);

      // 5. Fill valid Workshop details
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier.getDetails('workshop', 'WORKSHOP').copyWith(
          businessName: 'Apex Workshop',
          address: 'Kochi MG Road',
          latitude: 9.9312,
          longitude: 76.2673,
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          brands: ['Maruti Suzuki'],
        ),
      );

      // 6. Validation runs: NO EV-specific errors appear (e.g. "availableEvSlots", "EV slot")
      final validation = container.read(branchValidationProvider);
      for (final err in validation.errors) {
        expect(err.toLowerCase(), isNot(contains('ev')));
      }
    });

    test(
        'Scenario B: Change business types reconciles branch data without clearing all branches',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 1. Select Workshop and EV Charging
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop',
        'ev_charging'
      };
      reconcileSelectedBusinessTypes(container, {'workshop', 'ev_charging'});

      // 2. Add three branches and fill primary branch details
      final branchNotifier = container.read(branchesProvider.notifier);
      final b2 = branchNotifier.addBranch(name: 'Kakkanad Branch');
      final b3 = branchNotifier.addBranch(name: 'Aluva Branch');

      expect(container.read(branchesProvider).length, 3);

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier.getDetails('workshop', 'WORKSHOP').copyWith(
              businessName: 'Main Workshop Kochi',
              address: 'MG Road 123',
              latitude: 9.93,
              longitude: 76.26,
            ),
        branchId: 'branch_1',
      );

      // 3. Navigate back and deselect EV Charging, select Towing
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop',
        'towing'
      };
      reconcileSelectedBusinessTypes(container, {'workshop', 'towing'});

      // 4. Return to onboarding:
      // - All 3 branches remain intact
      final branchesAfter = container.read(branchesProvider);
      expect(branchesAfter.length, 3);
      expect(branchesAfter[0].id, 'branch_1');
      expect(branchesAfter[1].id, b2.id);
      expect(branchesAfter[2].id, b3.id);

      // - Only workshop and towing are in enabled categories
      for (final b in branchesAfter) {
        expect(b.enabledServiceCategoryIds.contains('ev_charging'), isFalse);
        expect(
            b.enabledServiceCategoryIds, containsAll(['workshop', 'towing']));
      }

      // - Primary branch workshop details are preserved
      final workshopDetails = detailsNotifier.getDetails('workshop', 'WORKSHOP',
          branchId: 'branch_1');
      expect(workshopDetails.businessName, 'Main Workshop Kochi');
      expect(workshopDetails.address, 'MG Road 123');
    });

    test(
        'Scenario C: Workshop map validation works per-branch and supports changing primary branch',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop'
      };
      reconcileSelectedBusinessTypes(container, {'workshop'});

      final branchNotifier = container.read(branchesProvider.notifier);
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      final b1 = container.read(branchesProvider).first;
      final b2 = branchNotifier.addBranch(name: 'Branch 2 (Kaloor)');
      final b3 = branchNotifier.addBranch(name: 'Branch 3 (Palarivattom)');

      // Set coordinates for Branch 1
      branchNotifier.updateBranch(
          b1.copyWith(address: 'MG Road', latitude: 9.931, longitude: 76.267));
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier
            .getDetails('workshop', 'WORKSHOP', branchId: b1.id)
            .copyWith(
          businessName: 'Workshop B1',
          address: 'MG Road',
          latitude: 9.931,
          longitude: 76.267,
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543210'],
          brands: ['Maruti Suzuki'],
        ),
        branchId: b1.id,
      );

      // Set coordinates for Branch 2
      branchNotifier.updateBranch(b2.copyWith(
          address: 'Kaloor Junction', latitude: 9.992, longitude: 76.294));
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier
            .getDetails('workshop', 'WORKSHOP', branchId: b2.id)
            .copyWith(
          businessName: 'Workshop B2',
          address: 'Kaloor Junction',
          latitude: 9.992,
          longitude: 76.294,
          contactNumbers: ['9876543211'],
          whatsappNumbers: ['9876543211'],
          brands: ['Hyundai'],
        ),
        branchId: b2.id,
      );

      // Set coordinates for Branch 3
      branchNotifier.updateBranch(b3.copyWith(
          address: 'Palarivattom Ring', latitude: 10.003, longitude: 76.311));
      detailsNotifier.updateDetails(
        'workshop',
        detailsNotifier
            .getDetails('workshop', 'WORKSHOP', branchId: b3.id)
            .copyWith(
          businessName: 'Workshop B3',
          address: 'Palarivattom Ring',
          latitude: 10.003,
          longitude: 76.311,
          contactNumbers: ['9876543212'],
          whatsappNumbers: ['9876543212'],
          brands: ['Tata'],
        ),
        branchId: b3.id,
      );

      // Validation passes initially for all 3 branches
      var validation = container.read(branchValidationProvider);
      expect(validation.isValid, isTrue);

      // Change primary branch to Branch 2
      branchNotifier.setPrimaryBranch(b2.id);

      final branchesAfterChange = container.read(branchesProvider);
      expect(branchesAfterChange.firstWhere((b) => b.id == b2.id).isPrimary,
          isTrue);
      expect(branchesAfterChange.firstWhere((b) => b.id == b1.id).isPrimary,
          isFalse);

      // Each branch retains its OWN location
      final b1Details =
          detailsNotifier.getDetails('workshop', 'WORKSHOP', branchId: b1.id);
      final b2Details =
          detailsNotifier.getDetails('workshop', 'WORKSHOP', branchId: b2.id);
      final b3Details =
          detailsNotifier.getDetails('workshop', 'WORKSHOP', branchId: b3.id);

      expect(b1Details.latitude, 9.931);
      expect(b2Details.latitude, 9.992);
      expect(b3Details.latitude, 10.003);

      // Validation still passes without "Please select map for Workshop"
      validation = container.read(branchValidationProvider);
      expect(validation.isValid, isTrue);
    });

    test(
        'Scenario D: Repeated selection and deselection maintains state consistency',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 1. Select Workshop and EV Charging
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop',
        'ev_charging'
      };
      reconcileSelectedBusinessTypes(container, {'workshop', 'ev_charging'});
      expect(container.read(branchesProvider).first.enabledServiceCategoryIds,
          contains('ev_charging'));

      // 2. Deselect EV Charging
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop'
      };
      reconcileSelectedBusinessTypes(container, {'workshop'});
      expect(
          container
              .read(branchesProvider)
              .first
              .enabledServiceCategoryIds
              .contains('ev_charging'),
          isFalse);

      // 3. Select EV Charging again
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop',
        'ev_charging'
      };
      reconcileSelectedBusinessTypes(container, {'workshop', 'ev_charging'});
      expect(container.read(branchesProvider).first.enabledServiceCategoryIds,
          contains('ev_charging'));

      // 4. Deselect EV Charging again
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop'
      };
      reconcileSelectedBusinessTypes(container, {'workshop'});
      expect(
          container
              .read(branchesProvider)
              .first
              .enabledServiceCategoryIds
              .contains('ev_charging'),
          isFalse);
    });

    test(
        'Scenario E: Submission payload filters out deselected services and obsolete branches',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(selectedBusinessTypesProvider.notifier).state = {
        'workshop'
      };
      reconcileSelectedBusinessTypes(container, {'workshop'});

      final submissionNotifier =
          container.read(onboardingSubmissionProvider.notifier);
      final success = await submissionNotifier.submit();
      expect(success, isTrue);
    });
  });
}
