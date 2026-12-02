import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockCatalog = [
    const ServiceCatalogItemModel(
      id: 'ws_general',
      title: 'General Service',
      categoryId: ServiceIdentifiers.workshop,
      iconSvgPath: 'assets/icons/workshop.svg',
      isSelected: false,
    ),
    const ServiceCatalogItemModel(
      id: 'ws_oil',
      title: 'Oil Change',
      categoryId: ServiceIdentifiers.workshop,
      iconSvgPath: 'assets/icons/workshop.svg',
      isSelected: false,
    ),
    const ServiceCatalogItemModel(
      id: 'amb_basic',
      title: 'Basic Ambulance',
      categoryId: ServiceIdentifiers.ambulance,
      iconSvgPath: 'assets/icons/ambulance.svg',
      isSelected: false,
    ),
  ];

  const primaryBranchWithWorkshop = BranchModel(
    id: 'branch_hq_101',
    name: 'Main Branch',
    address: '123 MG Road, Kochi',
    contactNumber: '9876543210',
    whatsappNumber: '9876543210',
    workingDays: 'Mon-Sun',
    workingHours: '09:00 AM - 09:00 PM',
    isPrimary: true,
    enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
  );

  const subBranchAluvaWithAmbulance = BranchModel(
    id: 'branch_aluva_202',
    name: 'Aluva Highway Sub-Branch',
    address: '456 Highway Road, Aluva',
    contactNumber: '9447123456',
    whatsappNumber: '9447123456',
    workingDays: 'Mon-Sat',
    workingHours: '09:00 AM - 06:00 PM',
    isPrimary: false,
    enabledServiceCategoryIds: {ServiceIdentifiers.ambulance},
  );

  const subBranchNoServices = BranchModel(
    id: 'branch_disabled_303',
    name: 'Disabled Sub-Branch',
    address: '789 ByPass, Kakkanad',
    contactNumber: '9447123789',
    whatsappNumber: '9447123789',
    workingDays: 'Mon-Sat',
    workingHours: '09:00 AM - 06:00 PM',
    isPrimary: false,
    enabledServiceCategoryIds: {},
  );

  Widget createTestWidget(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        onGenerateRoute: AppRouter.generateRoute,
        home: const ServicesPhotosScreen(),
        routes: {
          AppRouter.staffAvailability: (context) => const Scaffold(
                body: Text('STAFF_AVAILABILITY_SCREEN'),
              ),
        },
      ),
    );
  }

  group('ServicesPhotosScreen - Eligible Branches & Deduplication', () {
    testWidgets(
        '1. Excludes branches with 0 enabled services, deduplicates duplicate branch IDs, and shows HQ badge on primary',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.ambulance},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Add branches including duplicate branch IDs and a disabled branch
      container.read(branchesProvider.notifier).setBranches([
        primaryBranchWithWorkshop,
        subBranchAluvaWithAmbulance,
        // DUPLICATE of Aluva branch (same ID) to simulate user's screenshot bug
        subBranchAluvaWithAmbulance.copyWith(name: 'Aluva Highway Sub-Branch Duplicate'),
        subBranchNoServices,
      ]);

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // Verify header is shown because there are 2 eligible branches (Main Branch & Aluva)
      expect(find.text('Select Branch to Configure Services & Photos:'), findsOneWidget);

      // Verify Main Branch appears once with HQ badge
      expect(find.text('Main Branch'), findsOneWidget);
      expect(find.text('HQ'), findsOneWidget);

      // Verify Aluva branch appears EXACTLY ONCE (duplicate deduplicated!)
      expect(find.text('Aluva Highway Sub-Branch'), findsOneWidget);
      expect(find.text('Aluva Highway Sub-Branch Duplicate'), findsNothing);

      // Verify disabled branch is NOT shown
      expect(find.text('Disabled Sub-Branch'), findsNothing);

      // Initially, Main Branch is selected and shows Workshop services
      expect(find.text('General Service'), findsOneWidget);
      expect(find.text('Oil Change'), findsOneWidget);
      // Ambulance is NOT enabled on Main Branch, so ambulance services must NOT be shown!
      expect(find.text('Basic Ambulance'), findsNothing);
    });

    testWidgets(
        '2. Primary branch is excluded if it has no enabled services, and only eligible sub-branch is shown',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const primaryWithNoServices = BranchModel(
        id: 'branch_hq_empty',
        name: 'Empty HQ',
        address: 'HQ address',
        isPrimary: true,
        enabledServiceCategoryIds: {},
      );

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.ambulance},
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        primaryWithNoServices,
        subBranchAluvaWithAmbulance,
      ]);

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // Primary branch has 0 services, so it is excluded!
      expect(find.text('Empty HQ'), findsNothing);

      // Only Aluva branch is eligible, so it is automatically active
      expect(find.text('Basic Ambulance'), findsOneWidget);
      expect(find.text('General Service'), findsNothing);
    });

    testWidgets(
        '3. Switching branches preserves selections made on Branch 1 without data leakage to Branch 2',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Branch 2 also has workshop so we can verify checkbox states don't leak
      const subBranchWithWorkshop = BranchModel(
        id: 'branch_sub_ws',
        name: 'Sub-Branch 2',
        address: 'Sub address',
        isPrimary: false,
        enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
      );

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        primaryBranchWithWorkshop,
        subBranchWithWorkshop,
      ]);
      container.read(businessWorkPhotoPathsProvider.notifier).state = {
        '${primaryBranchWithWorkshop.id}:${ServiceIdentifiers.workshop}': [
          'https://example.com/work_photo1.jpg'
        ],
        '${subBranchWithWorkshop.id}:${ServiceIdentifiers.workshop}': [
          'https://example.com/work_photo2.jpg'
        ],
      };

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // 1. On Main Branch: select 'General Service'
      await tester.tap(find.text('General Service'));
      await tester.pumpAndSettle();

      // 2. Switch to Sub-Branch 2
      await tester.tap(find.text('Sub-Branch 2'));
      await tester.pumpAndSettle();

      // On Sub-Branch 2, 'General Service' should NOT be selected!
      // Select 'Oil Change' on Sub-Branch 2
      await tester.tap(find.text('Oil Change'));
      await tester.pumpAndSettle();

      // 3. Switch back to Main Branch
      await tester.tap(find.text('Main Branch'));
      await tester.pumpAndSettle();

      // Verify Main Branch has 'General Service' checked, and 'Oil Change' unchecked
      final branchServices = container.read(branchServicesProvider);
      final hqServices = branchServices[primaryBranchWithWorkshop.id]!;
      final subServices = branchServices[subBranchWithWorkshop.id]!;

      expect(hqServices.firstWhere((s) => s.id == 'ws_general').isSelected, isTrue);
      expect(hqServices.firstWhere((s) => s.id == 'ws_oil').isSelected, isFalse);

      expect(subServices.firstWhere((s) => s.id == 'ws_general').isSelected, isFalse);
      expect(subServices.firstWhere((s) => s.id == 'ws_oil').isSelected, isTrue);
    });

    testWidgets(
        '4. Sequential navigation: NEXT advances across branches, and BACK navigates to previous branch',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.ambulance},
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        primaryBranchWithWorkshop,
        subBranchAluvaWithAmbulance,
      ]);
      container.read(businessWorkPhotoPathsProvider.notifier).state = {
        '${primaryBranchWithWorkshop.id}:${ServiceIdentifiers.workshop}': [
          'https://example.com/work_photo1.jpg'
        ],
        '${subBranchAluvaWithAmbulance.id}:${ServiceIdentifiers.ambulance}': [
          'https://example.com/work_photo2.jpg'
        ],
      };

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // Initially on Branch 1 (Main Branch): select General Service
      await tester.tap(find.text('General Service'));
      await tester.pumpAndSettle();

      // Button on first branch of two should say 'NEXT'
      expect(find.text('NEXT'), findsOneWidget);
      expect(find.text('CONTINUE'), findsNothing);

      // Tap NEXT to advance to Aluva branch
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Now on Aluva branch: button should say 'CONTINUE' because it is the last eligible branch
      expect(find.text('CONTINUE'), findsOneWidget);
      expect(find.text('NEXT'), findsNothing);
      expect(find.text('Basic Ambulance'), findsOneWidget);

      // Tap BACK button in bottom bar: should navigate back to Main Branch
      await tester.tap(find.text('BACK'));
      await tester.pumpAndSettle();

      // Back on Main Branch: button is NEXT again, and General Service is still selected
      expect(find.text('NEXT'), findsOneWidget);
      expect(find.text('General Service'), findsOneWidget);
    });

    testWidgets(
        '5. Deduplicates branches with identical names and different IDs (eliminates duplicate chips)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop, ServiceIdentifiers.ambulance},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Simulate screenshot scenario:
      // 1: Main Branch (HQ)
      // 2: Aluva Highway Sub-Branch (Server branch ID)
      // 3: Aluva Highway Sub-Branch (Local branch ID - duplicate name)
      // 4: Aluva Highway (different sub-branch)
      container.read(branchesProvider.notifier).setBranches([
        primaryBranchWithWorkshop,
        subBranchAluvaWithAmbulance,
        subBranchAluvaWithAmbulance.copyWith(
          id: 'branch_local_ghost_999',
          name: 'Aluva Highway Sub-Branch',
        ),
        const BranchModel(
          id: 'branch_aluva_unique_404',
          name: 'Aluva Highway',
          address: 'Aluva Highway 2',
          isPrimary: false,
          enabledServiceCategoryIds: {ServiceIdentifiers.ambulance},
        ),
      ]);
      container.read(businessWorkPhotoPathsProvider.notifier).state = {
        '${primaryBranchWithWorkshop.id}:${ServiceIdentifiers.workshop}': [
          'https://example.com/work_photo1.jpg'
        ],
        '${subBranchAluvaWithAmbulance.id}:${ServiceIdentifiers.ambulance}': [
          'https://example.com/work_photo2.jpg'
        ],
      };

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // Verify chips:
      // 'Main Branch' appears once
      expect(find.text('Main Branch'), findsOneWidget);
      // 'Aluva Highway Sub-Branch' appears EXACTLY ONCE (duplicate name eliminated)
      expect(find.text('Aluva Highway Sub-Branch'), findsOneWidget);
      // 'Aluva Highway' appears once
      expect(find.text('Aluva Highway'), findsOneWidget);

      // Verify that selecting 'Aluva Highway Sub-Branch' renders services and does not stay blank
      await tester.tap(find.text('Aluva Highway Sub-Branch'));
      await tester.pumpAndSettle();

      expect(find.text('Basic Ambulance'), findsOneWidget);
    });

    testWidgets(
        '6. Branch displays its enabled services and photos even when selectedBusinessTypes in Riverpod is empty',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          serviceCatalogProvider.overrideWith((ref) => Future.value(mockCatalog)),
          // selectedBusinessTypes is EMPTY
          selectedBusinessTypesProvider.overrideWith(
            (ref) => <String>{},
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        subBranchAluvaWithAmbulance,
      ]);

      await tester.pumpWidget(createTestWidget(container));
      await tester.pumpAndSettle();

      // Should render Ambulance services and photos rather than blank screen
      expect(find.text('Basic Ambulance'), findsOneWidget);
      expect(find.text('Upload AMBULANCE Main Photo (Optional)'), findsOneWidget);
    });
  });
}

