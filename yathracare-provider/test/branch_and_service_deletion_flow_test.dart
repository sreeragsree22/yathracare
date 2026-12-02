import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/dashboard/data/models/delete_service_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class MockBranchRepo implements BranchRepository {
  List<BranchModel> serverBranches = [];
  String? lastDeletedId;

  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) async {
    return CreateBranchResponse(success: true, message: 'Created', branch: branch);
  }

  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) async {
    lastDeletedId = branchId;
    serverBranches.removeWhere((b) => b.id == branchId);
    return DeleteBranchResponse(
      success: true,
      message: 'Branch deleted successfully',
      remainingBranches: List.from(serverBranches),
    );
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    final match = serverBranches.where((b) => b.id == branchId);
    return match.isNotEmpty ? match.first : null;
  }

  @override
  Future<List<BranchModel>> getBranches() async => List.from(serverBranches);

  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) async {
    return const PromoteBranchResponse(success: true, message: 'Promoted');
  }
}

class MockDashboardRepo implements DashboardRepository {
  List<ServiceItemModel> services = [];
  bool clearCacheCalled = false;
  String? lastDeletedServiceId;

  @override
  void clearCache() {
    clearCacheCalled = true;
  }

  @override
  Future<ProviderDashboardResponse> getDashboard({
    String? serviceId,
    String? serviceName,
    String? category,
    String? branchId,
    String? filter,
    bool forceRefresh = false,
  }) async {
    return ProviderDashboardResponse(
      success: true,
      message: 'Dashboard loaded',
      data: ProviderDashboardData(
        servicesSummary: ServicesSummaryModel(
          items: services,
        ),
      ),
    );
  }

  @override
  Future<DeleteServiceResponse> deleteService(
    String serviceId, {
    String? categorySlug,
    String? branchId,
  }) async {
    lastDeletedServiceId = serviceId;
    services.removeWhere((s) => s.id == serviceId);
    return const DeleteServiceResponse(success: true, message: 'Service removed successfully');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Branch Deletion & Category Isolation Tests', () {
    test('Sole remaining branch deletion is blocked', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mockRepo = MockBranchRepo();
      final branchList = [
        const BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
      ];
      container.read(branchesProvider.notifier).setBranches(branchList);

      final res = await container.read(branchesProvider.notifier).deleteBranch('b1', repository: mockRepo);
      expect(res.success, isFalse);
      expect(res.message, contains('Cannot delete the only remaining branch'));
      expect(container.read(branchesProvider).length, 1);
    });

    test('Deleting secondary branch updates state, purges branch details, and switches active tab', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final mockRepo = MockBranchRepo();
      const b1 = BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop'});
      const b2 = BranchModel(id: 'b2', name: 'Branch 2', isPrimary: false, enabledServiceCategoryIds: {'workshop', 'vehicle_care'});
      mockRepo.serverBranches = [b1, b2];

      container.read(branchesProvider.notifier).setBranches([b1, b2]);
      container.read(activeBranchTabProvider.notifier).state = 'b2';
      container.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
            'workshop',
            const ServiceBusinessDetailsModel(categoryId: 'workshop', categoryTitle: 'Workshop', businessName: 'B2 Workshop'),
            branchId: 'b2',
          );
      container.read(completedBranchServicesProvider.notifier).markCompleted('b2', 'workshop');

      expect(container.read(perServiceBusinessDetailsProvider).containsKey('b2:workshop'), isTrue);
      expect(container.read(completedBranchServicesProvider).contains('b2:workshop'), isTrue);

      final res = await container.read(branchesProvider.notifier).deleteBranch('b2', repository: mockRepo);
      expect(res.success, isTrue);
      expect(container.read(branchesProvider).length, 1);
      expect(container.read(branchesProvider).first.id, 'b1');

      // Check per-service branch data was purged
      expect(container.read(perServiceBusinessDetailsProvider).containsKey('b2:workshop'), isFalse);
      expect(container.read(completedBranchServicesProvider).contains('b2:workshop'), isFalse);

      // Check active tab switched to primary
      expect(container.read(activeBranchTabProvider), 'b1');
    });
  });

  group('Service Category Deletion & Multi-Branch Retention Tests', () {
    test('Category enabled on multiple branches: deleting on one branch preserves other branch and selectedBusinessTypes', () async {
      final mockDashRepo = MockDashboardRepo();
      final container = ProviderContainer(overrides: [
        dashboardRepositoryProvider.overrideWithValue(mockDashRepo),
      ]);
      addTearDown(container.dispose);

      const b1 = BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop', 'vehicle_care'});
      const b2 = BranchModel(id: 'b2', name: 'Branch 2', isPrimary: false, enabledServiceCategoryIds: {'workshop'});
      container.read(branchesProvider.notifier).setBranches([b1, b2]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop', 'vehicle_care'};

      final notifier = container.read(dashboardServicesProvider.notifier);

      // Delete workshop on b2 only
      final res = await notifier.deleteService('srv_workshop_b2', categorySlug: 'workshop', branchId: 'b2');
      expect(res.success, isTrue);

      // Branch 2 should not have workshop
      final updatedBranches = container.read(branchesProvider);
      final updatedB2 = updatedBranches.firstWhere((b) => b.id == 'b2');
      expect(updatedB2.enabledServiceCategoryIds.contains('workshop'), isFalse);

      // Branch 1 still offers workshop, so selectedBusinessTypesProvider retains workshop
      expect(container.read(selectedBusinessTypesProvider), contains('workshop'));
    });

    test('Category deleted on all branches: purges from selectedBusinessTypesProvider', () async {
      final mockDashRepo = MockDashboardRepo();
      final container = ProviderContainer(overrides: [
        dashboardRepositoryProvider.overrideWithValue(mockDashRepo),
      ]);
      addTearDown(container.dispose);

      const b1 = BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop'});
      container.read(branchesProvider.notifier).setBranches([b1]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};

      final notifier = container.read(dashboardServicesProvider.notifier);

      final res = await notifier.deleteService('srv_workshop_b1', categorySlug: 'workshop', branchId: 'b1');
      expect(res.success, isTrue);

      // No branch offers workshop anymore, so selectedBusinessTypesProvider removes workshop
      expect(container.read(selectedBusinessTypesProvider).contains('workshop'), isFalse);
    });
  });

  group('groupRawServicesToCategories Isolation Tests', () {
    test('Services belonging to deleted or unregistered branches are excluded', () {
      final activeBranches = [
        const BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
      ];

      final rawServices = [
        const ServiceItemModel(id: 's1', name: 'Oil Change', category: 'Workshop', categorySlug: 'workshop', location: 'Kochi', branchId: 'b1'),
        const ServiceItemModel(id: 's2', name: 'Car Wash', category: 'Vehicle Care', categorySlug: 'vehicle_care', location: 'Kochi', branchId: 'deleted_b2'),
      ];

      final grouped = groupRawServicesToCategories(
        rawServices: rawServices,
        branches: activeBranches,
      );

      // deleted_b2 service must be excluded, and vehicle_care is not enabled on b1 so excluded
      expect(grouped.length, 1);
      expect(grouped.first.categorySlug, 'workshop');
    });

    test('Services for disabled categories are suppressed by groupRawServicesToCategories', () {
      final activeBranches = [
        const BranchModel(id: 'b1', name: 'HQ', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
      ];

      final rawServices = [
        const ServiceItemModel(id: 's1', name: 'Oil Change', category: 'Workshop', categorySlug: 'workshop', location: 'Kochi', branchId: 'b1'),
        const ServiceItemModel(id: 's2', name: 'Towing Service', category: 'Towing', categorySlug: 'towing', location: 'Kochi', branchId: 'b1'),
      ];

      final grouped = groupRawServicesToCategories(
        rawServices: rawServices,
        branches: activeBranches,
      );

      // Towing is not in b1 enabledServiceCategoryIds, so suppressed
      expect(grouped.length, 1);
      expect(grouped.first.categorySlug, 'workshop');
    });
  });
}
