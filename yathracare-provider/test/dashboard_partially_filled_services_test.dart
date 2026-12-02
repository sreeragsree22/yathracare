import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

class MockTestDashboardRepository extends Fake implements DashboardRepository {
  final List<ServiceItemModel> _services;
  MockTestDashboardRepository(this._services);

  @override
  Future<List<ServiceItemModel>> getServices() async => _services;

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
      message: 'Success',
      data: ProviderDashboardData(
        providerInfo: const ProviderInfoModel(
          businessName: 'ABC Auto Care',
          status: 'ACTIVE',
        ),
        navigationMeta: const NavigationMetaModel(
          hasApprovedServices: true,
        ),
        servicesSummary: ServicesSummaryModel(
          items: _services,
        ),
      ),
    );
  }

  @override
  void clearCache() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Partially Filled Services & Pending Approval Dashboard Tests', () {
    test('1. groupRawServicesToCategories distinguishes partially filled vs pending vs approved', () {
      final rawServices = [
        // 1. Approved service
        const ServiceItemModel(
          id: 'srv_1',
          name: 'Workshop Service',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'MG Road, Kochi',
          isApproved: true,
          isAvailable: true,
        ),
        // 2. Completely filled & submitted service (status: PENDING)
        const ServiceItemModel(
          id: 'srv_2',
          name: 'Vehicle Care Service',
          category: 'Vehicle Care',
          categorySlug: 'vehicle_care',
          location: 'MG Road, Kochi',
          isApproved: false,
          statusBadge: 'PENDING',
        ),
        // 3. Partially filled / draft service (status: DRAFT)
        const ServiceItemModel(
          id: 'srv_3',
          name: 'Accessories Service',
          category: 'Accessories',
          categorySlug: 'accessories',
          location: 'MG Road, Kochi',
          isApproved: false,
          statusBadge: 'DRAFT',
        ),
        // 4. Incomplete service (no approved flag, no pending flag)
        const ServiceItemModel(
          id: 'srv_4',
          name: 'Towing Service',
          category: 'Towing',
          categorySlug: 'towing',
          location: 'MG Road, Kochi',
          isApproved: false,
          isPartiallyFilled: true,
        ),
      ];

      final grouped = groupRawServicesToCategories(
        rawServices: rawServices,
        branches: [
          const BranchModel(id: 'b1', name: 'Main Branch', address: 'MG Road')
        ],
      );

      final workshop = grouped.firstWhere((s) => s.categorySlug == 'workshop');
      final vehicleCare = grouped.firstWhere((s) => s.categorySlug == 'vehicle_care');
      final accessories = grouped.firstWhere((s) => s.categorySlug == 'accessories');
      final towing = grouped.firstWhere((s) => s.categorySlug == 'towing');

      // Approved service
      expect(workshop.isApproved, isTrue);
      expect(workshop.isPartiallyFilled, isFalse);
      expect(workshop.statusBadge, 'Available');

      // Submitted pending service
      expect(vehicleCare.isApproved, isFalse);
      expect(vehicleCare.isPartiallyFilled, isFalse);
      expect(vehicleCare.statusBadge, 'Pending');

      // Partially filled / draft services
      expect(accessories.isApproved, isFalse);
      expect(accessories.isPartiallyFilled, isTrue);
      expect(accessories.statusBadge, 'Partially Filled');

      expect(towing.isApproved, isFalse);
      expect(towing.isPartiallyFilled, isTrue);
      expect(towing.statusBadge, 'Partially Filled');
    });

    testWidgets('2. Filter tabs strictly isolate Active and Pending from Partially Filled', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final services = [
        const ServiceItemModel(
          id: 'srv_1',
          name: 'Speedy Workshop',
          category: 'Workshop',
          categorySlug: 'workshop',
          location: 'MG Road',
          isApproved: true,
          isAvailable: true,
        ),
        const ServiceItemModel(
          id: 'srv_2',
          name: 'Clean Car Spa',
          category: 'Vehicle Care',
          categorySlug: 'vehicle_care',
          location: 'MG Road',
          isApproved: false,
          statusBadge: 'PENDING',
        ),
        const ServiceItemModel(
          id: 'srv_3',
          name: 'Express Accessories',
          category: 'Accessories',
          categorySlug: 'accessories',
          location: 'MG Road',
          isApproved: false,
          isPartiallyFilled: true,
          statusBadge: 'Partially Filled',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(MockTestDashboardRepository(services)),
          dashboardServicesProvider.overrideWith((ref) {
            final notifier = DashboardServicesNotifier(
              MockTestDashboardRepository(services),
              ref,
            );
            notifier.setServices(services);
            return notifier;
          }),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check counts on Filter Chips:
      // Active count should be 1
      expect(find.text('Active(1)'), findsOneWidget);
      // Pending count should be 1 (strictly excludes partially filled!)
      expect(find.text('Pending(1)'), findsOneWidget);
      // Partially Filled count should be 1
      expect(find.text('Partially Filled(1)'), findsOneWidget);

      // Tap Active tab: only Speedy Workshop should be visible
      await tester.tap(find.text('Active(1)'));
      await tester.pumpAndSettle();
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('Vehicle Care'), findsNothing);
      expect(find.text('Accessories'), findsNothing);

      // Tap Pending tab: only Vehicle Care should be visible
      await tester.tap(find.text('Pending(1)'));
      await tester.pumpAndSettle();
      expect(find.text('Vehicle Care'), findsOneWidget);
      expect(find.text('Workshop'), findsNothing);
      expect(find.text('Accessories'), findsNothing);

      // Tap Partially Filled tab: only Accessories should be visible
      await tester.tap(find.text('Partially Filled(1)'));
      await tester.pumpAndSettle();
      expect(find.text('Accessories'), findsOneWidget);
      expect(find.text('Workshop'), findsNothing);
      expect(find.text('Vehicle Care'), findsNothing);
    });

    testWidgets('3. Partially filled service card renders Continue Filling button and navigates to businessDetails', (tester) async {
      bool navigatedToBusinessDetails = false;
      Map<String, dynamic>? navArgs;

      final service = const ServiceItemModel(
        id: 'srv_part',
        name: 'Auto Accessories',
        category: 'Accessories',
        categorySlug: 'accessories',
        location: 'MG Road, Kochi',
        isApproved: false,
        isPartiallyFilled: true,
        statusBadge: 'Partially Filled',
        branchId: 'branch_1',
      );

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            if (settings.name == AppRouter.businessDetails) {
              navigatedToBusinessDetails = true;
              navArgs = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(builder: (_) => const Scaffold(body: Text('BUSINESS_DETAILS_SCREEN')));
            }
            return null;
          },
          home: Scaffold(
            body: ServiceCardItem(
              service: service,
              onTap: () {
                // Dashboard navigation logic
                AppRouter.navigatorKey.currentState?.pushNamed(
                  AppRouter.businessDetails,
                  arguments: {
                    'fromProfile': true,
                    'fromDashboard': true,
                    'initialServiceCategory': service.categorySlug,
                    'initialBranchId': service.branchId,
                  },
                );
              },
              onEdit: () {
                AppRouter.navigatorKey.currentState?.pushNamed(
                  AppRouter.businessDetails,
                  arguments: {
                    'fromProfile': true,
                    'fromDashboard': true,
                    'initialServiceCategory': service.categorySlug,
                    'initialBranchId': service.branchId,
                  },
                );
              },
            ),
          ),
          navigatorKey: AppRouter.navigatorKey,
        ),
      );
      await tester.pumpAndSettle();

      // Check Partially Filled badge is visible
      expect(find.text('Partially Filled'), findsOneWidget);

      // Check Continue Filling action button is visible
      expect(find.text('Continue Filling'), findsOneWidget);

      // Tap Continue Filling button
      await tester.tap(find.text('Continue Filling'));
      await tester.pumpAndSettle();

      expect(navigatedToBusinessDetails, isTrue);
      expect(navArgs?['initialServiceCategory'], 'accessories');
      expect(navArgs?['initialBranchId'], 'branch_1');
      expect(navArgs?['fromDashboard'], isTrue);
    });
  });
}
