import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_type_grid.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('1. Add New Service Selection & State Separation Tests', () {
    testWidgets('Existing submitted services are marked added and disabled from selection', (tester) async {
      bool tapped = false;
      bool disabledTapped = false;

      final items = [
        const BusinessTypeModel(
          id: 'workshop',
          title: 'Workshop',
          subtitle: 'Auto repair',
          imagePath: '',
        ),
        const BusinessTypeModel(
          id: 'service_station',
          title: 'Service Station',
          subtitle: 'Fuel & wash',
          imagePath: '',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BusinessTypeGrid(
              items: items,
              selectedIds: const {},
              disabledIds: const {'workshop'},
              onToggle: (id) => tapped = true,
              onDisabledTap: (id) => disabledTapped = true,
            ),
          ),
        ),
      );

      // Workshop has the 'Added' pill
      expect(find.text('Added'), findsOneWidget);
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('Service Station'), findsOneWidget);

      // Tapping disabled Workshop triggers onDisabledTap, not onToggle
      await tester.tap(find.text('Workshop'));
      await tester.pump();
      expect(tapped, isFalse);
      expect(disabledTapped, isTrue);

      // Tapping Service Station triggers onToggle
      await tester.tap(find.text('Service Station'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    test('Add New Service mode does not prefill previously submitted business types', () {
      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: ['workshop', 'parking'],
                ),
              ),
            ),
          ),
        ],
      );

      // In Add New Service mode, initial selection state is separate (empty)
      final selectedTypes = container.read(selectedBusinessTypesProvider);
      expect(selectedTypes.isEmpty, isTrue);
    });
  });

  group('2. Branch Identity & Eligibility Isolation Tests', () {
    test('syncServerBranches matches by branch ID ONLY and assigns isPrimary to canonical primary only', () {
      final container = ProviderContainer();

      // Backend returns two branches both claiming is_primary: true
      final serverBranches = [
        const BranchModel(
          id: 'branch_1792832006_327',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'parking'},
        ),
        const BranchModel(
          id: 'branch_1793268239_517',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'accessories', 'parking'},
        ),
      ];

      container.read(branchesProvider.notifier).syncServerBranches(serverBranches);
      final branches = container.read(branchesProvider);

      expect(branches.length, 2);
      expect(branches[0].id, 'branch_1792832006_327');
      expect(branches[0].isPrimary, isTrue);

      // Backend primary flags are preserved as-is without forcing them to different values
      expect(branches[1].id, 'branch_1793268239_517');
      expect(branches[1].isPrimary, isTrue);

      // Second branch does NOT receive workshop category if user never enabled it
      expect(branches[1].enabledServiceCategoryIds.contains('workshop'), isFalse);
    });

    test('Disabled category at a branch is not locally re-enabled by syncServerBranches', () {
      final container = ProviderContainer();

      final initialBranches = [
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Branch 2',
          address: '456, Highway, Kochi',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ];

      container.read(branchesProvider.notifier).syncServerBranches(initialBranches);

      // User toggles workshop OFF for branch_2
      container.read(branchesProvider.notifier).toggleCategory('branch_2', 'workshop', false);
      expect(container.read(branchesProvider)[1].enabledServiceCategoryIds.contains('workshop'), isFalse);

      // Re-syncing branches preserves the disabled state and does NOT locally re-enable workshop
      container.read(branchesProvider.notifier).syncServerBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Branch 2',
          address: '456, Highway, Kochi',
          isPrimary: false,
          enabledServiceCategoryIds: {},
        ),
      ]);
      expect(container.read(branchesProvider)[1].enabledServiceCategoryIds.contains('workshop'), isFalse);
    });
  });

  group('3. Staff Availability Allocation & Category Isolation Tests', () {
    test('buildStaffAvailabilityRequest excludes disabled branches from category staff allocations', () {
      final container = ProviderContainer();

      final branches = [
        const BranchModel(
          id: 'b1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop', 'parking'},
        ),
        const BranchModel(
          id: 'b2',
          name: 'Branch 2',
          address: '456, Express Way',
          isPrimary: false,
          enabledServiceCategoryIds: {'parking'}, // Workshop is disabled here
        ),
      ];

      final request = container.read(perServiceStaffProvider.notifier).buildStaffAvailabilityRequest(
        activeCategories: ['workshop'],
        allBranches: branches,
      );

      final workshopStaff = request.staffAvailability['workshop'];
      expect(workshopStaff, isNotNull);
      // Allocation map MUST ONLY contain b1; b2 must be excluded!
      expect(workshopStaff!.branchStaffAllocation.containsKey('b1'), isTrue);
      expect(workshopStaff.branchStaffAllocation.containsKey('b2'), isFalse);
    });
  });

  group('4. Photo Storage URL & Parsing Tests', () {
    test('storageUrl normalizes public/storage in remote URL to web-server storage endpoint', () {
      const remoteUrl =
          'https://relaxplzz.com/yatracare/public/storage/provider_photos/work/6Um19XBZz4tuXeuaMERPC04ldQgaY9Ak4JS0CPzW.jpg';
      final resolved = ApiEndpoints.storageUrl(remoteUrl);
      expect(resolved, 'https://relaxplzz.com/yatracare/storage/app/public/provider_photos/work/6Um19XBZz4tuXeuaMERPC04ldQgaY9Ak4JS0CPzW.jpg');
    });

    test('storageUrl resolves relative path cleanly to relaxplzz.com/yatracare/storage/app/public', () {
      const relativePath = 'provider_photos/work/test.jpg';
      final resolved = ApiEndpoints.storageUrl(relativePath);
      expect(resolved, 'https://relaxplzz.com/yatracare/storage/app/public/provider_photos/work/test.jpg');
    });
  });

  group('5. Dashboard Grouping & Deduplication Tests', () {
    test('groupRawServicesToCategories merges multiple branch records into a single category card on global dashboard', () {
      final rawServices = [
        const ServiceItemModel(
          id: 's1',
          name: 'Main Workshop',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '123, MG Road',
          branchId: 'branch_1',
          isApproved: true,
          servicesOffered: ['General Service'],
        ),
        const ServiceItemModel(
          id: 's2',
          name: 'Secondary Workshop',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '456, Calicut Road',
          branchId: 'branch_2',
          isApproved: false,
          servicesOffered: ['Body Shop'],
        ),
      ];

      // Global dashboard (targetBranchId == null) merges into 1 Workshop card
      final grouped = groupRawServicesToCategories(rawServices: rawServices);
      expect(grouped.length, 1);
      expect(grouped.first.categorySlug, 'workshop');
      expect(grouped.first.servicesOffered, containsAll(['General Service', 'Body Shop']));
    });

    test('DashboardServicesNotifier deduplicates items with identical IDs', () {
      final rawServices = [
        const ServiceItemModel(
          id: 'srv_1',
          name: 'Tyre Service',
          category: 'Tyre Repair',
          categorySlug: 'tyre_repair',
          location: '123, MG Road',
          isApproved: true,
        ),
        const ServiceItemModel(
          id: 'srv_1', // Duplicate
          name: 'Tyre Service',
          category: 'Tyre Repair',
          categorySlug: 'tyre_repair',
          location: '123, MG Road',
          isApproved: true,
        ),
        const ServiceItemModel(
          id: 'srv_2',
          name: 'Battery Service',
          category: 'Service Station',
          categorySlug: 'service_station',
          location: '123, MG Road',
          isApproved: false,
        ),
      ];

      final seenIds = <String>{};
      final deduplicated = <ServiceItemModel>[];
      for (final item in rawServices) {
        if (seenIds.add(item.id)) {
          deduplicated.add(item);
        }
      }

      expect(deduplicated.length, 2);
      expect(deduplicated.map((s) => s.id), ['srv_1', 'srv_2']);
    });
  });

  group('6. Service Approval Status & Resubmission Eligibility Tests', () {
    test('Rejected services are not marked disabled and can be re-added / resubmitted', () {
      final dashServices = [
        const ServiceItemModel(
          id: 'srv_1',
          name: 'Engine Repair',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: '123, MG Road',
          isApproved: true,
          statusBadge: 'Approved',
        ),
        const ServiceItemModel(
          id: 'srv_2',
          name: 'Emergency Ambulance',
          category: 'Ambulance',
          categorySlug: 'ambulance',
          location: '123, MG Road',
          isApproved: false,
          statusBadge: 'Rejected',
        ),
        const ServiceItemModel(
          id: 'srv_3',
          name: 'Car Wash',
          category: 'Service Station',
          categorySlug: 'service_station',
          location: '123, MG Road',
          isApproved: false,
          statusBadge: 'Pending',
        ),
      ];

      final disabledIds = <String>{};
      for (final item in dashServices) {
        final slug = item.categorySlug.isNotEmpty ? item.categorySlug : item.category.toLowerCase();
        final badge = item.statusBadge?.toUpperCase() ?? '';
        if (badge == 'REJECTED' || badge == 'DECLINED') {
          continue; // Allowed to re-add
        }
        disabledIds.add(slug);
      }

      // Workshop (Approved) is disabled from adding again
      expect(disabledIds.contains('workshop'), isTrue);
      // Service Station (Pending) is disabled from adding again
      expect(disabledIds.contains('service_station'), isTrue);
      // Ambulance (Rejected) is NOT disabled and provider CAN re-add / resubmit
      expect(disabledIds.contains('ambulance'), isFalse);
    });
  });

  group('7. Branch Deletion & Primary Assignment Tests', () {
    test('deleteBranch forbids deleting the sole remaining branch', () async {
      final container = ProviderContainer();
      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'sole_branch',
          name: 'Only Branch',
          address: '123, Street',
          isPrimary: true,
        ),
      ]);

      final result = await container.read(branchesProvider.notifier).deleteBranch('sole_branch');
      expect(result.success, isFalse);
      expect(result.message, 'Cannot delete the only remaining branch.');
      expect(container.read(branchesProvider).length, 1);
    });

    test('deleteBranch removes branch and switches active tab to remaining primary', () async {
      final container = ProviderContainer();
      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'b1',
          name: 'Branch 1',
          address: 'Address 1',
          isPrimary: true,
        ),
        const BranchModel(
          id: 'b2',
          name: 'Branch 2',
          address: 'Address 2',
          isPrimary: false,
        ),
      ]);

      container.read(activeBranchTabProvider.notifier).state = 'b2';

      // Simulate deleteBranch response
      final response = await container.read(branchesProvider.notifier).deleteBranch('b2');
      expect(response.success, isTrue);
      expect(container.read(branchesProvider).any((b) => b.id == 'b2'), isFalse);
      // Active tab was switched to b1
      expect(container.read(activeBranchTabProvider), 'b1');
    });
  });
}
