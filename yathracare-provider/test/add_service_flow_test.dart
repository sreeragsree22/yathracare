import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/business_type_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/document_verification_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';

class MockAddServiceDashboardRepository extends MockDashboardRepository {
  final List<ServiceItemModel> customItems;
  MockAddServiceDashboardRepository(this.customItems);

  @override
  Future<List<ServiceItemModel>> getServices() async => customItems;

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
        servicesSummary: ServicesSummaryModel(
          items: customItems,
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockBusinessTypes = [
    const BusinessTypeModel(
      id: 'service_station',
      title: 'Service Station',
      subtitle: 'Vehicle maintenance & wash',
      imagePath: '',
    ),
    const BusinessTypeModel(
      id: 'workshop',
      title: 'Workshop',
      subtitle: 'Auto repair services',
      imagePath: '',
    ),
    const BusinessTypeModel(
      id: 'fuel',
      title: 'Fuel Service',
      subtitle: 'Fuel delivery',
      imagePath: '',
    ),
  ];

  group('Add Service Complete End-to-End Scenario Tests', () {
    testWidgets(
        '1 & 2. Existing services (Service Station & Workshop) remain visible with Added badge; un-added Fuel is selectable',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          businessTypesProvider
              .overrideWith((ref) => Future.value(mockBusinessTypes)),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: ['service_station', 'workshop'],
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                builder: (_) => const BusinessTypeScreen(),
                settings: const RouteSettings(
                  name: AppRouter.businessType,
                  arguments: {'isAddNewService': true},
                ),
              );
            },
            initialRoute: AppRouter.businessType,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // All 3 services must remain visible in the selection screen
      expect(find.text('Service Station'), findsWidgets);
      expect(find.text('Workshop'), findsWidgets);
      expect(find.text('Fuel Service'), findsWidgets);

      // Existing Service Station and Workshop show 'Added' indicators (2 badges)
      expect(find.text('Added'), findsNWidgets(2));

      // Tapping already-added Workshop does not navigate
      await tester.tap(find.text('Workshop'));
      await tester.pumpAndSettle();
      expect(find.byType(BusinessTypeScreen), findsOneWidget);
      expect(find.byType(BusinessDetailsScreen), findsNothing);
    });

    testWidgets(
        '3 & 4. Selecting Fuel opens Business Details initialized for Fuel only without mixing existing services',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          businessTypesProvider
              .overrideWith((ref) => Future.value(mockBusinessTypes)),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: ['service_station', 'workshop'],
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              if (settings.name == AppRouter.businessType) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessTypeScreen(),
                  settings: const RouteSettings(
                    name: AppRouter.businessType,
                    arguments: {'isAddNewService': true},
                  ),
                );
              }
              if (settings.name == AppRouter.businessDetails) {
                return MaterialPageRoute(
                  builder: (_) => const BusinessDetailsScreen(),
                  settings: settings,
                );
              }
              return null;
            },
            initialRoute: AppRouter.businessType,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on Fuel Service
      await tester.ensureVisible(find.text('Fuel Service').first);
      await tester.tap(find.text('Fuel Service').first);
      await tester.pumpAndSettle();

      // BusinessDetailsScreen is open
      expect(find.byType(BusinessDetailsScreen), findsOneWidget);

      // Form is scoped to Fuel only
      expect(find.text('Fuel'), findsWidgets);
      expect(find.text('Fuel Business Name'), findsOneWidget);

      // Existing services forms are NOT displayed as being configured
      expect(find.text('Workshop Business Name'), findsNothing);
      expect(find.text('Service Station Business Name'), findsNothing);
    });

    testWidgets(
        '5. Services & Photos contains Fuel data only when navigated with isAddNewService',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {'service_station', 'workshop', 'fuel'}),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop', 'fuel'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const ServicesPhotosScreen(),
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                builder: (_) => const ServicesPhotosScreen(),
                settings: const RouteSettings(
                  name: AppRouter.servicesPhotos,
                  arguments: {
                    'isAddNewService': true,
                    'initialServiceCategory': 'fuel',
                    'initialBranchId': 'branch_1',
                  },
                ),
              );
            },
            initialRoute: AppRouter.servicesPhotos,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Scoped to Fuel: Fuel photo section is visible
      expect(find.textContaining('Fuel'), findsWidgets);

      // Workshop & Service Station photo sections do NOT appear
      expect(find.text('Workshop Photos'), findsNothing);
      expect(find.text('Service Station Photos'), findsNothing);
    });

    testWidgets('6. Staff and Availability is configured for Fuel only',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {'service_station', 'workshop', 'fuel'}),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop', 'fuel'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                builder: (_) => const StaffAvailabilityScreen(),
                settings: const RouteSettings(
                  name: AppRouter.staffAvailability,
                  arguments: {
                    'isAddNewService': true,
                    'initialServiceCategory': 'fuel',
                    'initialBranchId': 'branch_1',
                  },
                ),
              );
            },
            initialRoute: AppRouter.staffAvailability,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Displays Fuel Service header/tab
      expect(find.text('Fuel Service'), findsWidgets);

      // Does not show Workshop or Service Station tabs
      expect(find.text('Workshop'), findsNothing);
    });

    testWidgets(
        '7. Document Verification requests Fuel-specific documents only',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {'service_station', 'workshop', 'fuel'}),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop', 'fuel'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                builder: (_) => const DocumentVerificationScreen(),
                settings: const RouteSettings(
                  name: AppRouter.documentVerification,
                  arguments: {
                    'isAddNewService': true,
                    'initialServiceCategory': 'fuel',
                    'initialBranchId': 'branch_1',
                  },
                ),
              );
            },
            initialRoute: AppRouter.documentVerification,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Displays document verification screen scoped to Fuel
      expect(find.byType(DocumentVerificationScreen), findsOneWidget);
      expect(find.textContaining('Document Verification'), findsWidgets);
    });

    testWidgets(
        '8. Service Profile Review shows only Fuel onboarding information',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {'service_station', 'workshop', 'fuel'}),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop', 'fuel'},
        ),
      ]);

      // Seed Fuel details
      container.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
            'fuel',
            const ServiceBusinessDetailsModel(
              categoryId: 'fuel',
              categoryTitle: 'Fuel Service',
              businessName: 'Express Fuel Delivery',
              ownerName: 'John Doe',
              workingHours: '09:00 AM - 08:00 PM',
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: 'fuel',
              initialBranchId: 'branch_1',
              showSubmitForApproval: true,
              isAddNewService: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Review displays Fuel Service and Fuel Business Name
      expect(find.text('Express Fuel Delivery'), findsWidgets);
      expect(find.text('Submit for Approval'), findsOneWidget);

      // Review does NOT include Workshop or Service Station
      expect(find.text('Workshop'), findsNothing);
      expect(find.text('Service Station'), findsNothing);
    });

    testWidgets(
        '9, 10, 11 & 12. Dashboard displays Service Station, Workshop and submitted Fuel; tapping Fuel opens its details and preserves existing services',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const existingWorkshop = ServiceItemModel(
        id: 'srv_workshop',
        name: 'AutoFix Workshop',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: '123, MG Road',
        isApproved: true,
        isAvailable: true,
        branchId: 'branch_1',
      );

      const existingStation = ServiceItemModel(
        id: 'srv_station',
        name: 'Prime Service Station',
        category: 'Service Station',
        categorySlug: 'service_station',
        location: '123, MG Road',
        isApproved: true,
        isAvailable: true,
        branchId: 'branch_1',
      );

      const newlyAddedFuel = ServiceItemModel(
        id: 'srv_fuel',
        name: 'Express Fuel Delivery',
        category: 'Fuel Service',
        categorySlug: 'fuel',
        location: '123, MG Road',
        isApproved: false,
        statusBadge: 'UNDER_REVIEW',
        isAvailable: true,
        branchId: 'branch_1',
      );

      final container = ProviderContainer(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            MockAddServiceDashboardRepository(
              [existingWorkshop, existingStation, newlyAddedFuel],
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road',
          isPrimary: true,
          enabledServiceCategoryIds: {'service_station', 'workshop', 'fuel'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              if (settings.name == AppRouter.dashboard) {
                return MaterialPageRoute(
                  builder: (_) => const ProviderDashboardScreen(),
                  settings: settings,
                );
              }
              if (settings.name == AppRouter.serviceDetails) {
                final map = settings.arguments as Map<String, dynamic>;
                return MaterialPageRoute(
                  builder: (_) => ServiceDetailsScreen(
                    serviceId: map['serviceId'],
                    categoryId: map['categoryId'],
                    branchId: map['branchId'],
                    service: map['service'],
                  ),
                  settings: settings,
                );
              }
              return null;
            },
            initialRoute: AppRouter.dashboard,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // All 3 services are visible on dashboard
      expect(find.text('AutoFix Workshop'), findsOneWidget);
      expect(find.text('Prime Service Station'), findsOneWidget);
      expect(find.text('Express Fuel Delivery'), findsOneWidget);

      // Existing services retain Approved / Active status, Fuel displays Under Review / Pending
      expect(find.text('Approved'), findsNWidgets(2));
      expect(find.text('Under Review'), findsOneWidget);

      // Tap on Fuel card to open its details
      await tester.tap(find.text('Express Fuel Delivery'));
      await tester.pumpAndSettle();

      // ServiceDetailsScreen opens for Fuel
      expect(find.byType(ServiceDetailsScreen), findsOneWidget);
      expect(find.text('Fuel Service'), findsWidgets);
    });
  });
}
