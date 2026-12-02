import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/business_type_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class _MockDashboardRepo extends MockDashboardRepository {
  final List<ServiceItemModel> customItems;
  _MockDashboardRepo(this.customItems);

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

  final mock19BusinessTypes = [
    const BusinessTypeModel(id: 'workshop', title: 'Workshop', subtitle: 'Auto repair', imagePath: ''),
    const BusinessTypeModel(id: 'vehicle_care', title: 'Vehicle Care', subtitle: 'Care & detailing', imagePath: ''),
    const BusinessTypeModel(id: 'ambulance', title: 'Ambulance', subtitle: 'Emergency transit', imagePath: ''),
    const BusinessTypeModel(id: 'towing', title: 'Towing', subtitle: 'Towing service', imagePath: ''),
    const BusinessTypeModel(id: 'pollution_check', title: 'Pollution Check', subtitle: 'Emission testing', imagePath: ''),
    const BusinessTypeModel(id: 'service_station', title: 'Service Station', subtitle: 'Full service', imagePath: ''),
    const BusinessTypeModel(id: 'vehicle_scrap', title: 'Vehicle Scrap', subtitle: 'Scrap & salvage', imagePath: ''),
    const BusinessTypeModel(id: 'taxi_service', title: 'Taxi Service', subtitle: 'Taxi & cab', imagePath: ''),
    const BusinessTypeModel(id: 'mechanic', title: 'Mechanic', subtitle: 'Mechanic on call', imagePath: ''),
    const BusinessTypeModel(id: 'fuel', title: 'Fuel Service', subtitle: 'Fuel delivery', imagePath: ''),
    const BusinessTypeModel(id: 'doorstep_service', title: 'Doorstep Service', subtitle: 'Service at home', imagePath: ''),
    const BusinessTypeModel(id: 'ev_charging', title: 'EV Charging', subtitle: 'EV station', imagePath: ''),
    const BusinessTypeModel(id: 'vehicle_detailing', title: 'Vehicle Detailing', subtitle: 'Detailing', imagePath: ''),
    const BusinessTypeModel(id: 'rental', title: 'Rental', subtitle: 'Vehicle rental', imagePath: ''),
    const BusinessTypeModel(id: 'tyre_repair', title: 'Tyre Repair', subtitle: 'Tyres', imagePath: ''),
    const BusinessTypeModel(id: 'parking', title: 'Parking', subtitle: 'Parking slot', imagePath: ''),
    const BusinessTypeModel(id: 'accessories', title: 'Accessories', subtitle: 'Parts & accessories', imagePath: ''),
    const BusinessTypeModel(id: 'market_place', title: 'Marketplace', subtitle: 'Buy & sell', imagePath: ''),
    const BusinessTypeModel(id: 'driver', title: 'Driver', subtitle: 'Driver on call', imagePath: ''),
  ];

  final registered6DashboardServices = [
    const ServiceItemModel(
      id: 'srv_1',
      name: 'Central Workshop',
      category: 'Workshop',
      categorySlug: 'workshop',
      location: 'Kochi',
      statusBadge: 'APPROVED',
      isApproved: true,
    ),
    const ServiceItemModel(
      id: 'srv_2',
      name: 'Prime Vehicle Care',
      category: 'Vehicle Care',
      categorySlug: 'vehicle_care',
      location: 'Kochi',
      statusBadge: 'UNDER_REVIEW',
      isApproved: false,
    ),
    const ServiceItemModel(
      id: 'srv_3',
      name: 'Rapid Ambulance',
      category: 'Ambulance',
      categorySlug: 'ambulance',
      location: 'Kochi',
      statusBadge: 'APPROVED',
      isApproved: true,
    ),
    const ServiceItemModel(
      id: 'srv_4',
      name: 'City Towing',
      category: 'Towing',
      categorySlug: 'towing',
      location: 'Kochi',
      statusBadge: 'PENDING',
      isApproved: false,
    ),
    const ServiceItemModel(
      id: 'srv_5',
      name: 'Eco Pollution Check',
      category: 'Pollution Check',
      categorySlug: 'pollution_check',
      location: 'Kochi',
      statusBadge: 'APPROVED',
      isApproved: true,
    ),
    const ServiceItemModel(
      id: 'srv_6',
      name: 'Metro Service Station',
      category: 'Service Station',
      categorySlug: 'service_station',
      location: 'Kochi',
      statusBadge: 'ACTIVE',
      isApproved: true,
    ),
  ];

  const sixRegisteredBusinessTypes = [
    'workshop',
    'pollution_check',
    'vehicle_care',
    'towing',
    'service_station',
    'ambulance',
  ];

  group('Authoritative Added Status Isolation Tests', () {
    testWidgets(
      'Scenario 1: Provider 32 with historical vehicle_detailing photos/branch toggles - only 6 genuinely registered services show Added',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_MockDashboardRepo(registered6DashboardServices)),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(
                const OnboardingCompleteDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: OnboardingCompleteData(
                    provider: OnboardingProviderModel(
                      id: 32,
                      userId: 52,
                      businessName: 'service test',
                      ownerName: 'Rukhsana',
                      email: 'example123@gmail.com',
                      workingDays: 'Mon-Sat',
                      workingHours: '09:00 AM - 08:00 PM',
                      contactNumber: '9876543210',
                      whatsappNumber: '9876543210',
                      status: 'UNDER_REVIEW',
                      businessTypes: sixRegisteredBusinessTypes,
                    ),
                    businessTypes: sixRegisteredBusinessTypes,
                    registeredBusinessTypes: sixRegisteredBusinessTypes,
                    rawPhotos: {
                      'main_photos': {
                        'branch_1793776544_352:vehicle_care': 'provider_photos/main/care_1.jpg',
                        'branch_1794208994_636:vehicle_care': 'provider_photos/main/care_2.jpg',
                        'branch_1793776544_352:vehicle_detailing': 'provider_photos/main/detailing_1.jpg',
                        'branch_1794208994_636:vehicle_detailing': 'provider_photos/main/detailing_2.jpg',
                      },
                    },
                    branches: [
                      BranchModel(
                        id: 'branch_1793776544_352',
                        name: 'Main Branch',
                        isPrimary: true,
                        // Historical draft branch toggles contain vehicle_detailing
                        enabledServiceCategoryIds: {
                          'workshop',
                          'pollution_check',
                          'vehicle_care',
                          'towing',
                          'service_station',
                          'ambulance',
                          'vehicle_detailing',
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

        container.read(dashboardServicesProvider.notifier).setServices(registered6DashboardServices);

        container.read(branchesProvider.notifier).setBranches([
          const BranchModel(
            id: 'branch_1793776544_352',
            name: 'Main Branch',
            isPrimary: true,
            // Even if local branchesProvider has historical vehicle_detailing toggle
            enabledServiceCategoryIds: {
              'workshop',
              'pollution_check',
              'vehicle_care',
              'towing',
              'service_station',
              'ambulance',
              'vehicle_detailing',
            },
          ),
        ]);

        Map<String, dynamic>? capturedArguments;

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
                  capturedArguments = settings.arguments as Map<String, dynamic>?;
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

        // 1. All master business types must remain visible in the grid
        expect(find.text('Workshop'), findsWidgets);
        expect(find.text('Vehicle Care'), findsWidgets);
        expect(find.text('Ambulance'), findsWidgets);
        expect(find.text('Towing'), findsWidgets);
        expect(find.text('Pollution Check'), findsWidgets);
        expect(find.text('Service Station'), findsWidgets);
        expect(find.text('Vehicle Scrap'), findsWidgets);
        expect(find.text('Taxi Service'), findsWidgets);
        expect(find.text('Mechanic'), findsWidgets);
        expect(find.text('Fuel Service'), findsWidgets);
        expect(find.text('Doorstep Service'), findsWidgets);
        expect(find.text('EV Charging'), findsWidgets);
        expect(find.text('Vehicle Detailing'), findsWidgets);

        // 2. Exactly 6 "Added" badges must appear in the UI (corresponding to the 6 genuinely registered services)
        expect(find.text('Added'), findsNWidgets(6));

        // 3. Historical vehicle_detailing MUST NOT show "Added", despite photo map and branch toggles
        final vehicleDetailingWidget = find.text('Vehicle Detailing');
        expect(vehicleDetailingWidget, findsOneWidget);

        // 4. Tapping a registered service with "Added" badge does NOT navigate to business details
        await tester.tap(find.text('Workshop').first);
        await tester.pumpAndSettle();
        expect(find.byType(BusinessTypeScreen), findsOneWidget);
        expect(find.byType(BusinessDetailsScreen), findsNothing);

        // 5. Tapping Vehicle Detailing toggles selection WITHOUT immediately navigating
        await tester.ensureVisible(find.text('Vehicle Detailing').first);
        await tester.tap(find.text('Vehicle Detailing').first);
        await tester.pumpAndSettle();

        expect(find.byType(BusinessTypeScreen), findsOneWidget);
        expect(find.byType(BusinessDetailsScreen), findsNothing);
        expect(find.text('1 Service Selected'), findsOneWidget);

        // Also toggle Fuel Service together (multiple selection)
        await tester.ensureVisible(find.text('Fuel Service').first);
        await tester.tap(find.text('Fuel Service').first);
        await tester.pumpAndSettle();
        expect(find.text('2 Services Selected'), findsOneWidget);

        // Only on tapping CONTINUE does the next screen appear
        await tester.ensureVisible(find.text('CONTINUE'));
        await tester.tap(find.text('CONTINUE'));
        await tester.pumpAndSettle();

        expect(find.byType(BusinessDetailsScreen), findsOneWidget);
        expect(capturedArguments, isNotNull);
        expect(capturedArguments!['isAddNewService'], isTrue);
        expect(capturedArguments!['selectedServiceCategories'], containsAll(['vehicle_detailing', 'fuel']));
      },
    );

    testWidgets(
      'Scenario 2: Unsubmitted category selected in current Add Service flow does not immediately become Added',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_MockDashboardRepo(registered6DashboardServices)),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(
                const OnboardingCompleteDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: OnboardingCompleteData(
                    businessTypes: sixRegisteredBusinessTypes,
                    registeredBusinessTypes: sixRegisteredBusinessTypes,
                  ),
                ),
              ),
            ),
          ],
        );

        container.read(dashboardServicesProvider.notifier).setServices(registered6DashboardServices);

        // Simulate Fuel selected in the current Add Service flow but not yet submitted
        container.read(unsubmittedCategoriesProvider.notifier).state = {'fuel'};
        container.read(selectedBusinessTypesProvider.notifier).state = {'fuel'};

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: BusinessTypeScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Exactly 6 services are marked Added; Fuel is NOT added
        expect(find.text('Added'), findsNWidgets(6));
      },
    );

    testWidgets(
      'Scenario 3: Tapping on an Added card shows approval status feedback without initiating Add flow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1080, 2400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(_MockDashboardRepo(registered6DashboardServices)),
            businessTypesProvider.overrideWith((ref) => Future.value(mock19BusinessTypes)),
            onboardingCompleteDetailsProvider.overrideWith(
              (ref) => Future.value(
                const OnboardingCompleteDetailsResponse(
                  success: true,
                  message: 'OK',
                  data: OnboardingCompleteData(
                    businessTypes: sixRegisteredBusinessTypes,
                    registeredBusinessTypes: sixRegisteredBusinessTypes,
                  ),
                ),
              ),
            ),
          ],
        );

        container.read(dashboardServicesProvider.notifier).setServices(registered6DashboardServices);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: BusinessTypeScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Workshop is approved -> shows active message
        await tester.tap(find.text('Workshop').first);
        await tester.pump();
        expect(find.textContaining('already approved and active'), findsOneWidget);

        // Screen remains on BusinessTypeScreen
        expect(find.byType(BusinessTypeScreen), findsOneWidget);
      },
    );
  });
}
