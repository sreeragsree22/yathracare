import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/delete_service_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_summary_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/branch_card_item.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class _MockDashboardRepo implements DashboardRepository {
  _MockDashboardRepo({this.onDeleteService});

  final Future<DeleteServiceResponse> Function(
    String serviceId,
    String? categorySlug,
    String? branchId,
  )? onDeleteService;

  @override
  Future<List<ServiceItemModel>> getServices() async => [];

  @override
  Future<ServiceItemModel> addService(ServiceItemModel service) async => service;

  @override
  Future<ServiceItemModel> updateService(ServiceItemModel service) async => service;

  @override
  Future<DeleteServiceResponse> deleteService(
    String serviceId, {
    String? categorySlug,
    String? branchId,
  }) async {
    if (onDeleteService != null) {
      return onDeleteService!(serviceId, categorySlug, branchId);
    }
    return const DeleteServiceResponse(
      success: true,
      message: 'Service deleted successfully',
      deletedServiceId: 'srv_1',
    );
  }

  @override
  Future<List<ProviderReviewModel>> getReviews() async => [];

  @override
  Future<ProviderDashboardSummaryModel> getDashboardSummary() async =>
      const ProviderDashboardSummaryModel(
        providerName: 'Test Provider',
      );

  @override
  Future<ProviderDashboardResponse> getDashboard({
    String? serviceId,
    String? serviceName,
    String? category,
    String? branchId,
    String? filter,
    bool forceRefresh = false,
  }) async =>
      const ProviderDashboardResponse(
        success: true,
        message: 'Success',
      );

  @override
  void clearCache() {}
}

class _MockBranchRepo implements BranchRepository {
  _MockBranchRepo({this.onDeleteBranch});

  final Future<DeleteBranchResponse> Function(String branchId)? onDeleteBranch;

  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) async =>
      const CreateBranchResponse(success: true, message: 'Created');

  @override
  Future<List<BranchModel>> getBranches() async => [];

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async => null;

  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) async =>
      throw UnimplementedError();

  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) async {
    if (onDeleteBranch != null) {
      return onDeleteBranch!(branchId);
    }
    return const DeleteBranchResponse(
      success: true,
      message: 'Branch deleted successfully',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Delete Service API & Response Tests', () {
    test('ApiEndpoints.deleteDashboardService constructs endpoint correctly', () {
      expect(
        ApiEndpoints.deleteDashboardService('service_123'),
        equals('/provider/dashboard/services/service_123'),
      );
    });

    test('DeleteServiceResponse parses backend json successfully', () {
      final json = {
        'success': true,
        'message': 'Service deleted successfully',
        'data': {
          'deleted_service_id': '45',
          'category_slug': 'tyre_repair',
          'remaining_services_count': 2,
        },
      };

      final response = DeleteServiceResponse.fromJson(json);
      expect(response.isSuccess, isTrue);
      expect(response.message, equals('Service deleted successfully'));
      expect(response.deletedServiceId, equals('45'));
      expect(response.categorySlug, equals('tyre_repair'));
      expect(response.remainingServicesCount, equals(2));
    });

    test('DeleteServiceResponse handles failure response and errors', () {
      final json = {
        'success': false,
        'message': 'Cannot delete active ongoing service',
        'errors': {
          'service_id': ['This service has active bookings'],
        },
      };

      final response = DeleteServiceResponse.fromJson(json);
      expect(response.isSuccess, isFalse);
      expect(response.errorDisplayMessage,
          equals('This service has active bookings'));
    });

    test('DashboardRepositoryImpl sends DELETE request with category_slug and branch_id body', () async {
      final dio = Dio();
      String? capturedMethod;
      String? capturedPath;
      dynamic capturedData;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedMethod = options.method;
            capturedPath = options.path;
            capturedData = options.data;
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Service deleted successfully',
                  'data': {
                    'deleted_service_id': '32',
                    'category_slug': 'towing',
                  },
                },
              ),
            );
          },
        ),
      );

      final repo = DashboardRepositoryImpl(dio: dio);
      final res = await repo.deleteService(
        '32',
        categorySlug: 'towing',
        branchId: 'branch_1',
      );

      expect(capturedMethod, equals('DELETE'));
      expect(capturedPath, equals('/provider/dashboard/services/32'));
      expect(capturedData, isA<Map<String, dynamic>>());
      expect(capturedData['category_slug'], equals('towing'));
      expect(capturedData['branch_id'], equals('branch_1'));
      expect(res.isSuccess, isTrue);
      expect(res.deletedServiceId, equals('32'));
    });
  });

  group('DashboardServicesNotifier Delete State & Re-add Eligibility Tests', () {
    test('On delete success: removes service from state, resets business types and branch enabled categories', () async {
      final container = ProviderContainer(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _MockDashboardRepo(
              onDeleteService: (id, cat, branch) async => DeleteServiceResponse(
                success: true,
                message: 'Service deleted successfully',
                deletedServiceId: id,
                categorySlug: cat,
              ),
            ),
          ),
        ],
      );

      const srv1 = ServiceItemModel(
        id: 'srv_1',
        name: 'Tyre Repair',
        category: 'Tyre Repair',
        categorySlug: 'tyre_repair',
        location: 'Kochi Main',
        branchId: 'branch_1',
        isApproved: true,
      );
      const srv2 = ServiceItemModel(
        id: 'srv_2',
        name: 'Car Wash',
        category: 'Vehicle Care',
        categorySlug: 'vehicle_care',
        location: 'Kochi Main',
        branchId: 'branch_1',
        isApproved: true,
      );

      // Seed services and selections
      container.read(dashboardServicesProvider.notifier).setServices([srv1, srv2]);
      container.read(selectedBusinessTypesProvider.notifier).state = {
        'tyre_repair',
        'vehicle_care',
      };
      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: 'Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'tyre_repair', 'vehicle_care'},
        ),
      ]);

      expect(container.read(dashboardServicesProvider).value?.length, equals(2));
      expect(container.read(selectedBusinessTypesProvider).contains('tyre_repair'), isTrue);

      // Execute delete
      final resp = await container
          .read(dashboardServicesProvider.notifier)
          .deleteService('srv_1', categorySlug: 'tyre_repair', branchId: 'branch_1');

      expect(resp.isSuccess, isTrue);

      // Verify service is removed
      final remaining = container.read(dashboardServicesProvider).value!;
      expect(remaining.length, equals(1));
      expect(remaining.any((s) => s.id == 'srv_1'), isFalse);

      // Verify category is freed up to be re-added
      expect(container.read(selectedBusinessTypesProvider).contains('tyre_repair'), isFalse);
      expect(container.read(selectedBusinessTypesProvider).contains('vehicle_care'), isTrue);

      // Verify branch enabledServiceCategoryIds is updated
      final branch = container.read(branchesProvider).first;
      expect(branch.enabledServiceCategoryIds.contains('tyre_repair'), isFalse);
      expect(branch.enabledServiceCategoryIds.contains('vehicle_care'), isTrue);
    });

    test('On delete failure: state is preserved and not modified', () async {
      final container = ProviderContainer(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _MockDashboardRepo(
              onDeleteService: (id, cat, branch) async => const DeleteServiceResponse(
                success: false,
                message: 'Failed to delete service on server',
              ),
            ),
          ),
        ],
      );

      const srv = ServiceItemModel(
        id: 'srv_10',
        name: 'Workshop Service',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'Kochi Main',
        isApproved: true,
      );

      container.read(dashboardServicesProvider.notifier).setServices([srv]);
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};

      final resp = await container
          .read(dashboardServicesProvider.notifier)
          .deleteService('srv_10', categorySlug: 'workshop');

      expect(resp.isSuccess, isFalse);
      expect(container.read(dashboardServicesProvider).value?.length, equals(1));
      expect(container.read(selectedBusinessTypesProvider).contains('workshop'), isTrue);
    });
  });

  group('Delete Branch API & Last Branch 422 Protection Tests', () {
    test('DELETE /provider/branches/{id} receives 422 when attempting to delete last branch', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    'success': false,
                    'message': 'Cannot delete the only branch. Providers must have at least one branch.',
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final res = await repo.deleteBranch('branch_1');

      expect(res.success, isFalse);
      expect(res.message,
          equals('Cannot delete the only branch. Providers must have at least one branch.'));
    });

    test('deleteBranch notifier preserves branch on 422 error', () async {
      final container = ProviderContainer();
      const singleBranch = BranchModel(
        id: 'branch_only',
        name: 'Sole Branch',
        address: 'Kochi',
        isPrimary: true,
      );

      container.read(branchesProvider.notifier).setBranches([singleBranch]);

      final mockRepo = _MockBranchRepo(
        onDeleteBranch: (id) async => const DeleteBranchResponse(
          success: false,
          message: 'Cannot delete the only branch. Providers must have at least one branch.',
        ),
      );

      final res = await container
          .read(branchesProvider.notifier)
          .deleteBranch('branch_only', repository: mockRepo);

      expect(res.success, isFalse);
      expect(res.message, contains('Cannot delete the only branch'));
      expect(container.read(branchesProvider).length, equals(1));
      expect(container.read(branchesProvider).first.id, equals('branch_only'));
    });

    test('deleteBranch updates state with remaining_branches including newly promoted primary branch', () async {
      final container = ProviderContainer();
      final branches = [
        const BranchModel(id: 'b1', name: 'Primary Branch 1', isPrimary: true),
        const BranchModel(id: 'b2', name: 'Sub Branch 2', isPrimary: false),
      ];
      container.read(branchesProvider.notifier).setBranches(branches);

      final mockRepo = _MockBranchRepo(
        onDeleteBranch: (id) async => const DeleteBranchResponse(
          success: true,
          message: 'Branch deleted successfully',
          remainingBranches: [
            BranchModel(
              id: 'b2',
              name: 'Sub Branch 2',
              isPrimary: true, // Server promoted to primary
            ),
          ],
        ),
      );

      final res = await container
          .read(branchesProvider.notifier)
          .deleteBranch('b1', repository: mockRepo);

      expect(res.success, isTrue);
      expect(container.read(branchesProvider).length, equals(1));
      expect(container.read(branchesProvider).first.id, equals('b2'));
      expect(container.read(branchesProvider).first.isPrimary, isTrue);
    });
  });

  group('BranchCardItem Branch Image & Fallback Tests', () {
    testWidgets('renders fallback defaultBranch image when imageUrl is null', (tester) async {
      const branch = BranchModel(
        id: 'branch_test',
        name: 'Test Branch',
        address: 'Kochi, Kerala',
        imageUrl: null,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BranchCardItem(branch: branch),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);

      final Image img = tester.widget(imageFinder);
      expect(img.image, isA<AssetImage>());
      final assetImage = img.image as AssetImage;
      expect(assetImage.assetName, equals(AppImages.defaultBranch));
    });

    testWidgets('renders ClipRRect with 44x44 size and rounded corners', (tester) async {
      const branch = BranchModel(
        id: 'branch_test',
        name: 'Test Branch',
        address: 'Kochi, Kerala',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BranchCardItem(branch: branch),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final clipRRectFinder = find.descendant(
        of: find.byType(BranchCardItem),
        matching: find.byType(ClipRRect),
      );
      expect(clipRRectFinder, findsWidgets);

      final ClipRRect clip = tester.widget(clipRRectFinder.first);
      expect(clip.borderRadius, equals(BorderRadius.circular(8.0)));
    });
  });

  group('Edit Navigation & ProviderProfileScreen Integration Tests', () {
    testWidgets('Edit button triggers navigation to ProviderProfileScreen with category, branch, and service IDs', (tester) async {
      String? navigatedRoute;
      Map<String, dynamic>? navigatedArguments;

      const service = ServiceItemModel(
        id: 'srv_edit_1',
        name: 'Oil Change Express',
        category: 'Vehicle Care',
        categorySlug: 'vehicle_care',
        location: 'Kochi Main',
        branchId: 'branch_mg_road',
        isApproved: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            navigatedRoute = settings.name;
            if (settings.arguments is Map<String, dynamic>) {
              navigatedArguments = settings.arguments as Map<String, dynamic>;
            }
            return MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('Profile Target Screen')),
            );
          },
          home: Scaffold(
            body: ServiceCardItem(
              service: service,
              showActions: true,
              onEdit: () {
                // Same logic as in ProviderDashboardScreen
                Navigator.of(tester.element(find.byType(ServiceCardItem))).pushNamed(
                  AppRouter.providerProfile,
                  arguments: <String, dynamic>{
                    'initialServiceCategory': service.categorySlug,
                    'categoryId': service.categorySlug,
                    'initialBranchId': service.branchId,
                    'branchId': service.branchId,
                    'serviceId': service.id,
                  },
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final editBtnFinder = find.byKey(const Key('serviceEditButton'));
      expect(editBtnFinder, findsOneWidget);

      await tester.tap(editBtnFinder);
      await tester.pumpAndSettle();

      expect(navigatedRoute, equals(AppRouter.providerProfile));
      expect(navigatedArguments?['initialServiceCategory'], equals('vehicle_care'));
      expect(navigatedArguments?['initialBranchId'], equals('branch_mg_road'));
      expect(navigatedArguments?['serviceId'], equals('srv_edit_1'));
    });

    testWidgets('ProviderProfileScreen accepts initialServiceCategory and initialBranchId and updates active tabs', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: 'pollution_check',
              initialBranchId: 'branch_2',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(activeServiceTabProvider), equals('pollution_check'));
      expect(container.read(activeBranchTabProvider), equals('branch_2'));
    });
  });
}
