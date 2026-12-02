import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Business Name Badges, Branch Mapping, and Custom Service Persistence Tests', () {
    test('1. replaceBranch never appends timestamp to branch ID when duplicate exists', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Add Branch 2
      final branch2 = container.read(branchesProvider.notifier).addBranch(name: 'Branch 2');
      expect(container.read(branchesProvider).length, 2);

      // Server tries to return Branch 1's ID when replacing Branch 2
      final collisionServerBranch = BranchModel(
        id: 'branch_1',
        name: 'Main Branch',
        isPrimary: true,
      );

      container.read(branchesProvider.notifier).replaceBranch(
            branch2.id,
            collisionServerBranch,
          );

      final currentBranches = container.read(branchesProvider);
      // Ensure no branch has timestamp-appended collision ID (e.g. branch_1_179...)
      for (final b in currentBranches) {
        expect(b.id.startsWith('branch_1_'), isFalse,
            reason: 'Branch ID must never have collision timestamps appended: ${b.id}');
      }
    });

    test('2. Custom services in branchServicesProvider persist and do not get dropped', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const branchId = 'branch_1';
      final initialCatalog = <ServiceCatalogItemModel>[
        const ServiceCatalogItemModel(id: 'std_1', title: 'General Service', categoryId: 'workshop', isSelected: false),
        const ServiceCatalogItemModel(id: 'std_2', title: 'Oil Change', categoryId: 'workshop', isSelected: true),
      ];

      // Add a custom service
      const customItem = ServiceCatalogItemModel(
        id: 'custom_12345',
        title: 'Custom Dent Repair',
        categoryId: 'workshop',
        isSelected: true,
        isCustom: true,
      );

      final updatedServices = <ServiceCatalogItemModel>[...initialCatalog, customItem];
      container.read(branchServicesProvider.notifier).update((state) => {
            ...state,
            branchId: updatedServices,
          });

      // Verify custom service exists in branchServicesProvider
      final savedServices = container.read(branchServicesProvider)[branchId]!;
      expect(savedServices.length, 3);
      expect(savedServices.any((s) => s.id == 'custom_12345'), isTrue);
      expect(savedServices.firstWhere((s) => s.id == 'custom_12345').title, 'Custom Dent Repair');

      // Reconciling business types preserves custom services for kept categories
      reconcileSelectedBusinessTypes(container, {'workshop'});
      final postReconcile = container.read(branchServicesProvider)[branchId]!;
      expect(postReconcile.any((s) => s.id == 'custom_12345'), isTrue);
    });

    test('3. ServicesPhotosRequestModel toFormData includes custom service names in selected_services', () async {
      final submission = ServicesPhotosRequestModel(
        branchId: 'branch_1',
        categoryId: 'workshop',
        selectedServices: const [
          ServiceCatalogItemModel(id: '101', title: 'Oil Service', categoryId: 'workshop', isSelected: true),
          ServiceCatalogItemModel(id: 'custom_789', title: 'Custom Paint Job', categoryId: 'workshop', isSelected: true, isCustom: true),
        ],
      );

      final formData = await submission.toFormData();
      final fields = Map.fromEntries(formData.fields);

      expect(fields['selected_services[0][id]'], '101');
      expect(fields['selected_services[0][name]'], 'Oil Service');
      expect(fields['selected_services[1][id]'], 'custom_789');
      expect(fields['selected_services[1][name]'], 'Custom Paint Job');
    });

    test('4. BranchModel.fromJson preserves backend branch_name and does not default to Main Branch for secondary branches', () {
      final json = {
        'id': 504,
        'branch_name': 'Kochi North',
        'is_primary': false,
      };

      final branch = BranchModel.fromJson(json);
      expect(branch.id, '504');
      expect(branch.name, 'Kochi North');
      expect(branch.isPrimary, isFalse);

      final jsonWithBranchIdOnly = {
        'branch_id': 'branch_999',
        'name': 'Calicut Hub',
        'is_primary': false,
      };
      final branchWithId = BranchModel.fromJson(jsonWithBranchIdOnly);
      expect(branchWithId.id, 'branch_999');
      expect(branchWithId.name, 'Calicut Hub');
    });
  });
}
