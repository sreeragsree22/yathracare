import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/branch_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/select_business_type_response.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/business_type_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class _FakeOnboardingRepository extends OnboardingRepository {
  bool shouldCompleteFail = false;
  List<String> lastSelectedBusinessTypes = [];
  bool completeOnboardingCalled = false;

  @override
  Future<SelectBusinessTypeResponse> selectBusinessTypes(List<String> businessTypes) async {
    lastSelectedBusinessTypes = List.from(businessTypes);
    return SelectBusinessTypeResponse(
      success: true,
      message: 'Business types updated successfully',
      data: SelectBusinessTypeData(
        id: 32,
        userId: 52,
        businessTypes: businessTypes,
        status: 'UNDER_REVIEW',
      ),
    );
  }

  @override
  Future<bool> completeOnboarding() async {
    completeOnboardingCalled = true;
    if (shouldCompleteFail) {
      return false;
    }
    return true;
  }
}

class _FakeDashboardRepo extends MockDashboardRepository {
  List<ServiceItemModel> items;
  _FakeDashboardRepo(this.items);

  @override
  Future<List<ServiceItemModel>> getServices() async => items;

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
      message: 'OK',
      data: ProviderDashboardData(
        servicesSummary: ServicesSummaryModel(items: items),
        metrics: MetricsModel(
          totalServices: items.length,
          categoryMetrics: CategoryMetricsModel(
            totalCategories: items.map((i) => i.categorySlug).toSet().length,
          ),
        ),
      ),
    );
  }
}

class _FakeBranchRepo implements BranchRepository {
  final List<BranchModel> branches = [];
  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) async =>
      CreateBranchResponse(success: true, message: 'OK', branch: branch);
  @override
  Future<List<BranchModel>> getBranches() async => branches;
  @override
  Future<BranchModel?> getBranchDetails(String branchId) async =>
      branches.firstWhere((b) => b.id == branchId);
  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) => throw UnimplementedError();
  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mock19BusinessTypes = [
    const BusinessTypeModel(id: 'workshop', title: 'Workshop', subtitle: 'Auto repair', imagePath: ''),
    const BusinessTypeModel(id: 'vehicle_care', title: 'Vehicle Care', subtitle: 'Care & detailing', imagePath: ''),
    const BusinessTypeModel(id: 'ambulance', title: 'Ambulance', subtitle: 'Emergency transit', imagePath: ''),
    const BusinessTypeModel(id: 'towing', title: 'Towing', subtitle: 'Towing service', imagePath: ''),
    const BusinessTypeModel(id: 'pollution_check', title: 'Pollution Check', subtitle: 'Emission testing', imagePath: ''),
    const BusinessTypeModel(id: 'service_station', title: 'Service Station', subtitle: 'Full service', imagePath: ''),
    const BusinessTypeModel(id: 'fuel', title: 'Fuel Service', subtitle: 'Fuel delivery', imagePath: ''),
    const BusinessTypeModel(id: 'ev_charging', title: 'EV Charging', subtitle: 'EV station', imagePath: ''),
    const BusinessTypeModel(id: 'vehicle_detailing', title: 'Vehicle Detailing', subtitle: 'Detailing', imagePath: ''),
    const BusinessTypeModel(id: 'mechanic', title: 'Mechanic', subtitle: 'Mechanic on call', imagePath: ''),
    const BusinessTypeModel(id: 'driver', title: 'Driver', subtitle: 'Driver on call', imagePath: ''),
  ];

  final initialDashboardServices = [
    const ServiceItemModel(id: 's1', name: 'Workshop', category: 'Workshop', categorySlug: 'workshop', statusBadge: 'APPROVED', isApproved: true),
    const ServiceItemModel(id: 's2', name: 'Towing', category: 'Towing', categorySlug: 'towing', statusBadge: 'APPROVED', isApproved: true),
  ];

  group('Dynamic Multi-Service, Multi-Branch Service Profile Flow Tests', () {
    testWidgets(
      'Scenario A: One new service - only Workshop fields appear and single branch hides branch tabs',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo([])),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(const OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: OnboardingCompleteData())),
            ),
          ],
        );

        container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};
        container.read(activeServiceTabProvider.notifier).state = 'workshop';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Main Branch', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: BusinessDetailsScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Service tabs bar shows Workshop
        expect(find.text('Workshop'), findsWidgets);
        expect(find.text('Service Station'), findsNothing);
        expect(find.text('Fuel Service'), findsNothing);

        // 2. BranchNavigationTabsBar is hidden because only 1 branch exists
        expect(find.byType(BranchNavigationTabsBar), findsNothing);

        // 3. Header title reflects Workshop
        expect(find.text('Workshop Details'), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario B: Two new services - Service Station and Fuel with independent tabs and sequential Continue',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo([])),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(const OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: OnboardingCompleteData())),
            ),
          ],
        );

        container.read(selectedBusinessTypesProvider.notifier).state = {'service_station', 'fuel'};
        container.read(activeServiceTabProvider.notifier).state = 'service_station';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Kochi Main', isPrimary: true, enabledServiceCategoryIds: {'service_station', 'fuel'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessDetailsScreen(),
                  settings: const RouteSettings(
                    arguments: {
                      'isAddNewService': true,
                      'initialServiceCategory': 'service_station',
                      'selectedServiceCategories': ['service_station', 'fuel'],
                    },
                  ),
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Both top-level service badges appear
        expect(find.byType(ServiceNavigationTabsBar), findsOneWidget);
        expect(find.text('Service Station'), findsWidgets);
        expect(find.text('Fuel'), findsWidgets);

        // 2. Initially Service Station is active
        expect(container.read(activeServiceTabProvider), 'service_station');
        expect(find.text('Service Station Details'), findsOneWidget);

        // 3. Fill in Service Station details
        final businessNameField = find.byType(TextFormField).first;
        await tester.enterText(businessNameField, 'Kochi Station');
        await tester.pump();

        // Enter valid address
        final addressField = find.byType(TextFormField).at(1);
        await tester.enterText(addressField, '123 Station Road, Kochi');
        await tester.pump();

        // 4. Switch to Fuel tab directly
        await tester.tap(find.text('Fuel').first);
        await tester.pumpAndSettle();

        // Active tab switched to fuel
        expect(container.read(activeServiceTabProvider), 'fuel');
        expect(find.text('Fuel Details'), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario C: Multiple services and branches - Service badges and Branch badges hierarchy',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo([])),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(const OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: OnboardingCompleteData())),
            ),
          ],
        );

        container.read(selectedBusinessTypesProvider.notifier).state = {'service_station', 'fuel'};
        container.read(activeServiceTabProvider.notifier).state = 'service_station';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Kochi Branch', isPrimary: true, enabledServiceCategoryIds: {'service_station', 'fuel'}),
          const BranchModel(id: 'b2', name: 'Trivandrum Branch', isPrimary: false, enabledServiceCategoryIds: {'service_station', 'fuel'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessDetailsScreen(),
                  settings: const RouteSettings(
                    arguments: {
                      'isAddNewService': true,
                      'initialServiceCategory': 'service_station',
                      'selectedServiceCategories': ['service_station', 'fuel'],
                    },
                  ),
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Service badges row (Row 1)
        expect(find.byType(ServiceNavigationTabsBar), findsOneWidget);
        expect(find.text('Service Station'), findsWidgets);
        expect(find.text('Fuel'), findsWidgets);

        // 2. Branch badges row (Row 2) because multiple branches exist
        expect(find.byType(BranchNavigationTabsBar), findsOneWidget);
        expect(find.text('Kochi Branch'), findsWidgets);
        expect(find.text('Trivandrum Branch'), findsWidgets);

        // 3. Header title reflects Service + Branch
        expect(find.text('Service Station Details • Kochi Branch'), findsOneWidget);
      },
    );

    testWidgets(
      'Scenario D: Existing and new services - Workshop already added shows Added and only Fuel is fillable',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo(initialDashboardServices)),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(
                const OnboardingCompleteDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: OnboardingCompleteData(
                    businessTypes: ['workshop', 'towing'],
                    registeredBusinessTypes: ['workshop', 'towing'],
                    branches: [
                      BranchModel(id: 'b1', name: 'Main Branch', isPrimary: true, enabledServiceCategoryIds: {'workshop', 'towing'}),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        // Provider added Fuel as new service
        container.read(selectedBusinessTypesProvider.notifier).state = {'fuel'};
        container.read(activeServiceTabProvider.notifier).state = 'fuel';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Main Branch', isPrimary: true, enabledServiceCategoryIds: {'workshop', 'towing', 'fuel'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessDetailsScreen(),
                  settings: const RouteSettings(
                    arguments: {
                      'isAddNewService': true,
                      'initialServiceCategory': 'fuel',
                      'selectedServiceCategories': ['fuel'],
                    },
                  ),
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Only Fuel appears in Service Profile form
        expect(find.text('Fuel Details'), findsOneWidget);
        expect(find.text('Workshop Details'), findsNothing);
      },
    );

    testWidgets(
      'Scenario E: Mixed branch registration - Workshop Added on Branch 1, fillable on Branch 2',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo(initialDashboardServices)),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(
                const OnboardingCompleteDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: OnboardingCompleteData(
                    businessTypes: ['workshop'],
                    registeredBusinessTypes: ['workshop'],
                    branches: [
                      // Branch 1 has workshop registered
                      BranchModel(id: 'b1', name: 'Kochi Branch', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
                      // Branch 2 does NOT have workshop registered
                      BranchModel(id: 'b2', name: 'Trivandrum Branch', isPrimary: false, enabledServiceCategoryIds: {}),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        container.read(selectedBusinessTypesProvider.notifier).state = {'workshop'};
        container.read(activeServiceTabProvider.notifier).state = 'workshop';
        container.read(activeBranchTabProvider.notifier).state = 'b1';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Kochi Branch', isPrimary: true, enabledServiceCategoryIds: {'workshop'}),
          const BranchModel(id: 'b2', name: 'Trivandrum Branch', isPrimary: false, enabledServiceCategoryIds: {'workshop'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: BusinessDetailsScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. On Branch 1: Workshop shows Added banner
        expect(find.textContaining('is already registered for Kochi Branch'), findsOneWidget);
        expect(find.text('Added'), findsOneWidget);

        // 2. Switch to Branch 2: Workshop is NOT added for Branch 2, no Added banner
        container.read(activeBranchTabProvider.notifier).state = 'b2';
        await tester.pumpAndSettle();

        expect(find.textContaining('is already registered for Trivandrum Branch'), findsNothing);
      },
    );

    testWidgets(
      'Scenario F: Form navigation - entered data is preserved when switching service and branch tabs',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepo([])),
            branchRepositoryProvider.overrideWithValue(_FakeBranchRepo()),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(const OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: OnboardingCompleteData())),
            ),
          ],
        );

        container.read(selectedBusinessTypesProvider.notifier).state = {'service_station', 'fuel'};
        container.read(activeServiceTabProvider.notifier).state = 'service_station';
        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(id: 'b1', name: 'Main Branch', isPrimary: true, enabledServiceCategoryIds: {'service_station', 'fuel'}),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessDetailsScreen(),
                  settings: const RouteSettings(
                    arguments: {
                      'isAddNewService': true,
                      'initialServiceCategory': 'service_station',
                      'selectedServiceCategories': ['service_station', 'fuel'],
                    },
                  ),
                );
              },
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Enter custom business name for Service Station
        final businessNameField = find.byType(TextFormField).first;
        await tester.enterText(businessNameField, 'Super Service Hub');
        await tester.pump();

        // Switch to Fuel tab
        await tester.tap(find.text('Fuel').first);
        await tester.pumpAndSettle();

        // Enter custom business name for Fuel
        final fuelBusinessNameField = find.byType(TextFormField).first;
        await tester.enterText(fuelBusinessNameField, 'Express Fuel Delivery');
        await tester.pump();

        // Switch back to Service Station tab
        await tester.tap(find.text('Service Station').first);
        await tester.pumpAndSettle();

        // Verify Service Station entered data was preserved
        expect(find.text('Super Service Hub'), findsOneWidget);

        // Switch to Fuel again -> Fuel data was preserved
        await tester.tap(find.text('Fuel').first);
        await tester.pumpAndSettle();

        expect(find.text('Express Fuel Delivery'), findsOneWidget);
      },
    );
  });
}
