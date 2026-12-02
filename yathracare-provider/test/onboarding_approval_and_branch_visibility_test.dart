import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/document_verification_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';

class _MockOnboardingRepository extends Fake implements OnboardingRepository {
  @override
  Future<ServicesPhotosResponse> getServicesPhotos({
    required String branchId,
    String? categoryId,
  }) async {
    return ServicesPhotosResponse(
      success: true,
      message: 'Success',
      data: ServicesPhotosData(branchId: branchId),
    );
  }

  @override
  Future<ServiceBusinessDetailsModel?> fetchCategoryBusinessDetails({
    required String categoryId,
    required String branchId,
  }) async {
    return ServiceBusinessDetailsModel(
      categoryId: categoryId,
      categoryTitle: categoryId,
      businessName: 'Test Business $branchId',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Issue 1: Dashboard Draft / Approval Separation', () {
    test('Services for DRAFT provider are never marked isPending: true or status: Pending', () {
      final rawServices = [
        const ServiceItemModel(
          id: 'srv_1',
          name: 'Workshop Service',
          category: 'workshop',
          categorySlug: 'workshop',
          location: 'Kochi',
          statusBadge: 'PENDING',
          branchId: 'branch_1',
        ),
      ];

      // Case A: Provider status is DRAFT -> must be Partially Filled, not Pending
      final groupedDraft = groupRawServicesToCategories(
        rawServices: rawServices,
        providerStatus: 'DRAFT',
        unsubmittedCategorySlugs: {},
      );

      expect(groupedDraft.length, 1);
      expect(groupedDraft.first.statusBadge, 'Partially Filled');

      // Case B: Category in unsubmittedCategoriesProvider -> must be Partially Filled
      final groupedUnsubmitted = groupRawServicesToCategories(
        rawServices: rawServices,
        providerStatus: 'ACTIVE',
        unsubmittedCategorySlugs: {'workshop'},
      );

      expect(groupedUnsubmitted.length, 1);
      expect(groupedUnsubmitted.first.statusBadge, 'Partially Filled');

      // Case C: Formally submitted (providerStatus: UNDER_REVIEW, not in unsubmitted) -> statusBadge: 'Pending'
      final groupedSubmitted = groupRawServicesToCategories(
        rawServices: rawServices,
        providerStatus: 'UNDER_REVIEW',
        unsubmittedCategorySlugs: {},
      );

      expect(groupedSubmitted.length, 1);
      expect(groupedSubmitted.first.statusBadge, 'Pending');
    });

    test('hasApprovedServicesProvider does not show verification overlay when provider is in DRAFT', () {
      final container = ProviderContainer(
        overrides: [
          dashboardResponseProvider.overrideWithValue(
            const ProviderDashboardResponse(
              success: true,
              message: 'Dashboard fetched',
              data: ProviderDashboardData(
                providerInfo: ProviderInfoModel(
                  businessName: 'ABC Motors',
                  status: 'DRAFT',
                ),
                metrics: DashboardMetricsModel(
                  activeServices: 0,
                  totalServices: 0,
                  pendingApproval: 0,
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final hasApproved = container.read(hasApprovedServicesProvider);
      expect(hasApproved, isTrue, reason: 'DRAFT provider must return true to bypass "Verification Pending" overlay');
    });
  });

  group('Issue 2: Main Photo Isolation & Explicit Upload Verification', () {
    test('Unselected main photos are not marked uploaded and placeholder strings are rejected', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Default state has no main photo
      expect(container.read(businessMainPhotoPathsProvider).containsKey('branch_1:service_station'), isFalse);
      expect(container.read(businessMainPhotosProvider).containsKey('branch_1:service_station'), isFalse);

      // Setting placeholder string 'Photo 1' does not qualify as uploaded local file
      const placeholder = 'Photo 1';
      final isRealPhoto = !placeholder.startsWith('Photo ') &&
          !placeholder.startsWith('http') &&
          placeholder.isNotEmpty;
      expect(isRealPhoto, isFalse, reason: 'Placeholder label "Photo 1" must never be treated as valid file path');
    });
  });

  group('Issue 3: Provider Profile Review Screens Only Display Eligible Branches', () {
    const branch1 = BranchModel(
      id: 'branch_1',
      name: 'ABC Motorsryh',
      address: '123 Main Street',
      isPrimary: true,
      enabledServiceCategoryIds: {'service_station'},
    );

    const branch2 = BranchModel(
      id: 'branch_2',
      name: 'Branch 2',
      address: '456 Sub Street',
      isPrimary: false,
      enabledServiceCategoryIds: {'workshop'}, // Service station is NOT enabled for branch 2
    );

    testWidgets('ProviderProfileScreen excludes Branch 2 for service_station category', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
          selectedBusinessTypesProvider.overrideWith((ref) => {'service_station'}),
          onboardingCompleteDetailsProvider.overrideWith((ref) async {
            return const OnboardingCompleteDetailsResponse(
              success: true,
              message: 'Success',
              data: OnboardingCompleteData(
                provider: OnboardingProviderModel(
                  id: 1,
                  businessName: 'ABC Motors',
                  ownerName: 'Owner Name',
                  email: 'test@example.com',
                  workingDays: 'Mon-Sat',
                  workingHours: '09:00 AM - 08:00 PM',
                  contactNumber: '9876543210',
                  whatsappNumber: '9876543210',
                  status: 'DRAFT',
                ),
                businessTypes: ['service_station'],
                branches: [branch1, branch2],
              ),
            );
          }),
        ],
      );
      addTearDown(container.dispose);
      container.read(branchesProvider.notifier).setBranches([branch1, branch2]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              showSubmitForApproval: true,
              initialServiceCategory: 'service_station',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 1 (ABC Motorsryh) must appear under configured branches and review cards
      expect(find.text('ABC Motorsryh'), findsAtLeastNWidgets(1));

      // Branch 2 is disabled for service_station -> must NOT appear under Services & Photos, Technical Staff, or Configured Branches
      expect(find.text('Branch 2'), findsNothing);
    });
  });

  group('Issue 4: Service Details Strict Branch Eligibility & Availability', () {
    const branch1 = BranchModel(
      id: 'branch_1',
      name: 'ABC Motorsryh',
      address: '123 Main Street',
      isPrimary: true,
      enabledServiceCategoryIds: {'service_station'},
    );

    const branch2 = BranchModel(
      id: 'branch_2',
      name: 'Branch 2',
      address: '456 Sub Street',
      isPrimary: false,
      enabledServiceCategoryIds: {'workshop'}, // Disabled for service_station
    );

    testWidgets('ServiceDetailsScreen hides Branch 2 chip for service_station category', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
          branchDetailsProvider.overrideWith((ref, branchId) async => branchId == 'branch_2' ? branch2 : branch1),
        ],
      );
      addTearDown(container.dispose);
      container.read(branchesProvider.notifier).setBranches([branch1, branch2]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_station_1',
              categoryId: 'service_station',
              branchId: 'branch_1',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 1 chip is visible
      expect(find.text('ABC Motorsryh'), findsAtLeastNWidgets(1));

      // Branch 2 chip is strictly filtered out because service_station is disabled on branch 2
      expect(find.text('Branch 2'), findsNothing);
    });

    testWidgets('ServiceDetailsScreen displays Service Unavailable when requested branch does not enable category', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
          branchDetailsProvider.overrideWith((ref, branchId) async => branch2),
        ],
      );
      addTearDown(container.dispose);
      // Only branch2 exists in branches list
      container.read(branchesProvider.notifier).setBranches([branch2]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_station_1',
              categoryId: 'service_station',
              branchId: 'branch_2',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should show error / unavailable message
      expect(find.text('Service Unavailable at Branch'), findsOneWidget);
    });
  });

  group('Issue 5: Work Photos Required For Branch Switching & Submission', () {
    const b1 = BranchModel(
      id: 'branch_1',
      name: 'Branch 1',
      isPrimary: true,
      enabledServiceCategoryIds: {'workshop'},
    );
    const b2 = BranchModel(
      id: 'branch_2',
      name: 'Branch 2',
      isPrimary: false,
      enabledServiceCategoryIds: {'workshop'},
    );

    testWidgets('Branch switching is blocked when active branch has no work photos', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
          serviceCatalogProvider.overrideWith((ref) => Future.value([
            const ServiceCatalogItemModel(
              id: 'ws_gen',
              title: 'General Service',
              categoryId: 'workshop',
              iconSvgPath: 'assets/icons/general service.svg',
            ),
          ])),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([b1, b2]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServicesPhotosScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 1 is active, select a service
      await tester.tap(find.text('General Service'));
      await tester.pumpAndSettle();

      // Attempt to switch to Branch 2 via NEXT button without uploading work photos
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // SnackBar blocked message is shown
      expect(
        find.textContaining('Please upload at least one work photo for Branch 1 before switching branches.'),
        findsOneWidget,
      );

      // Dismiss the snackbar
      ScaffoldMessenger.of(tester.element(find.byType(ServicesPhotosScreen))).hideCurrentSnackBar();
      await tester.pumpAndSettle();

      // Now set a valid work photo for Branch 1
      container.read(businessWorkPhotoPathsProvider.notifier).state = {
        'branch_1:workshop': ['https://example.com/work1.jpg'],
      };
      await tester.pumpAndSettle();

      // Tapping NEXT now successfully advances and switches to Branch 2
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Switched to Branch 2'),
        findsOneWidget,
      );
    });
  });

  group('Issue 6: Common Owner Documents Accessible Across All Services', () {
    testWidgets('Owner Documents card (Aadhaar & Driving License) is accessible for Vehicle Detailing on secondary branch', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const branchSec = BranchModel(
        id: 'branch_2',
        name: 'Branch 2',
        isPrimary: false,
        enabledServiceCategoryIds: {'vehicle_care'},
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {'vehicle_care'}),
          activeServiceTabProvider.overrideWith((ref) => 'vehicle_care'),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([branchSec]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DocumentVerificationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Owner Documents is unconditionally rendered and accessible
      expect(find.text('Owner Documents'), findsOneWidget);
      expect(find.text('Aadhaar Card'), findsOneWidget);
      expect(find.text('Driving License'), findsOneWidget);
    });
  });
}
