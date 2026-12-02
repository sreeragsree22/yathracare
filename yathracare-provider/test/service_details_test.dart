import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/branch_card_item.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/data/models/brand_item_model.dart';
import 'package:yathracare_provider/features/service_details/data/models/service_offered_item_model.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/brand_logo_card.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/photos_gallery_tab.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/services_offered_section.dart';

void main() {
  group('ServiceDetailsRepository & Conditional Logic Tests', () {
    const repo = MockServiceDetailsRepository();

    test('supportsServicesOffered accurately identifies supported service categories', () {
      // Supported categories:
      expect(MockServiceDetailsRepository.supportsServicesOffered('workshop'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('tyre_repair'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('vehicle_care'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('doorstep_service'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('towing'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('service_station'), isTrue);
      expect(MockServiceDetailsRepository.supportsServicesOffered('vehicle_detailing'), isTrue);

      // Unsupported categories:
      expect(MockServiceDetailsRepository.supportsServicesOffered('fuel'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('ev_charging'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('taxi_service'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('rental'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('market_place'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('parking'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('pollution_check'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('driver'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('mechanic'), isFalse);
      expect(MockServiceDetailsRepository.supportsServicesOffered('accessories'), isFalse);
    });

    test('getServiceDetails returns correct hero banner, name, location, and photos without fake defaults', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_1',
        categoryId: 'workshop',
        branchId: 'branch_1',
      );

      expect(details.serviceId, 'srv_1');
      expect(details.categoryId, 'workshop');
      expect(details.heroBannerPath, AppImages.workshopDetailsScreen);
      expect(details.serviceName, 'Workshop');
      expect(details.supportsServicesOffered, isTrue);
      expect(details.servicesOffered, isNotEmpty);
      expect(details.brands, isEmpty);
      expect(details.photos, isEmpty);
    });

    test('getServiceDetails binds branch-specific address and working hours', () async {
      const customBranch = BranchModel(
        id: 'branch_aluva',
        name: 'Aluva Highway Sub-Branch',
        address: 'NH-544 Bypass, Aluva',
        contactNumber: '9447123456',
        whatsappNumber: '9447123456',
        workingDays: 'Mon-Sun',
        workingHours: '24 Hours',
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop'},
      );

      final details = await repo.getServiceDetails(
        serviceId: 'srv_1',
        categoryId: 'workshop',
        branchId: 'branch_aluva',
        branch: customBranch,
      );

      expect(details.branchId, 'branch_aluva');
      expect(details.branchName, 'Aluva Highway Sub-Branch');
      expect(details.locationText, 'NH-544 Bypass, Aluva');
      expect(details.statusText, 'Hours: 24 Hours');
    });

    test('getServiceDetails binds onboardingDetails, vehicles, experience, and real photos', () async {
      const onboardingDetails = ServiceBusinessDetailsModel(
        categoryTitle: 'Workshop',
        categoryId: 'workshop',
        businessName: 'Apex Motor Works',
        about: 'Expert multi-brand car service.',
        address: 'Kochi Highway',
        workingHours: '09:00 AM - 08:00 PM',
        brands: ['Tata', 'Honda'],
        supportedVehicleTypes: ['2_wheeler', '4_wheeler'],
        yearsOfExperience: 8,
        customersServed: 500,
        languages: ['English', 'Malayalam'],
        paymentMethods: ['Cash', 'UPI'],
      );

      final details = await repo.getServiceDetails(
        serviceId: 'srv_1',
        categoryId: 'workshop',
        branchId: 'branch_1',
        onboardingDetails: onboardingDetails,
        photos: ['https://relaxplzz.com/yatracare/public/storage/photos/1.jpg'],
      );

      expect(details.serviceName, 'Apex Motor Works');
      expect(details.description, 'Expert multi-brand car service.');
      expect(details.brands.length, 2);
      expect(details.brands.first.name, 'Tata');
      expect(details.supportedVehicles, ['2_wheeler', '4_wheeler']);
      expect(details.yearsOfExperience, 8);
      expect(details.customersServed, 500);
      expect(details.paymentMethods, ['Cash', 'UPI']);
      expect(details.photos.length, 1);
    });
  });

  group('Dynamic Brands & Initials Avatar Tests', () {
    testWidgets('Predefined brand displays asset logo and brand name', (tester) async {
      const brand = BrandItemModel(
        name: 'Suzuki',
        logoAssetPath: AppImages.brandSuzuki,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BrandLogoCard(brand: brand),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Suzuki'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('Custom brand without logo displays initials avatar and brand name', (tester) async {
      const brand = BrandItemModel(
        name: 'Apex Speed Tuning',
        isCustom: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BrandLogoCard(brand: brand),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Apex Speed Tuning'), findsOneWidget);
      // Initials of "Apex Speed Tuning" -> "AS"
      expect(find.text('AS'), findsOneWidget);
    });
  });

  group('Conditional Services Offered Section Tests', () {
    testWidgets('ServicesOfferedSection is visible for supported services', (tester) async {
      const services = [
        ServiceOfferedItemModel(id: '1', title: 'General Service'),
        ServiceOfferedItemModel(id: '2', title: 'AC Repair'),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ServicesOfferedSection(
              services: services,
              isVisible: true,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Services Offered'), findsOneWidget);
      expect(find.text('General Service'), findsOneWidget);
      expect(find.text('AC Repair'), findsOneWidget);
    });

    testWidgets('ServicesOfferedSection is completely hidden when isVisible is false', (tester) async {
      const services = [
        ServiceOfferedItemModel(id: '1', title: 'Petrol Delivery'),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ServicesOfferedSection(
              services: services,
              isVisible: false,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Services Offered'), findsNothing);
      expect(find.text('Petrol Delivery'), findsNothing);
    });
  });

  group('Photos Gallery Tab Tests', () {
    testWidgets('PhotosGalleryTab renders 4 gallery images', (tester) async {
      const photos = [
        AppImages.photosMock3,
        AppImages.photosMock,
        AppImages.photosMock1,
        AppImages.photosMock2,
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PhotosGalleryTab(photos: photos),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsNWidgets(4));
    });
  });

  group('ServiceDetailsScreen Widget Flow & Tab Navigation Tests', () {
    testWidgets('Renders Service Details, Header, Banner, and switches tabs', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async =>
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
              )),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify Header Title & Action icons
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      // Verify Business Title
      expect(find.text('Main Branch'), findsWidgets);

      // Verify Tabs
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Photos'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);

      // On About Tab by default:
      expect(find.text('Services Offered'), findsOneWidget);
      // Brands section is hidden when no brands configured
      expect(find.text('Brands'), findsNothing);

      // Switch to Photos Tab
      await tester.tap(find.text('Photos'));
      await tester.pumpAndSettle();

      // Photos tab is active:
      expect(find.byType(PhotosGalleryTab), findsOneWidget);

      // Switch to Review Tab
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      expect(find.text('Customer Reviews'), findsOneWidget);
    });
  });

  group('Dashboard Integration Tests', () {
    testWidgets('Dashboard service cards have NO Edit/Delete buttons and navigate to Service Details', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const ProviderDashboardScreen(),
            routes: {
              AppRouter.serviceDetails: (context) => const Scaffold(
                    body: Text('SERVICE_DETAILS_SCREEN'),
                  ),
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Service cards exist
      expect(find.byType(ServiceCardItem), findsWidgets);

      // In the Service cards, edit and delete buttons are REMOVED
      // (The edit button on dashboard header or actions must not appear in service cards)
      final serviceCard = find.byType(ServiceCardItem).first;
      expect(
        find.descendant(of: serviceCard, matching: find.byIcon(Icons.edit_outlined)),
        findsNothing,
      );
      expect(
        find.descendant(of: serviceCard, matching: find.byIcon(Icons.delete_outline_rounded)),
        findsNothing,
      );

      // Dedicated Branches section is displayed separately
      expect(find.textContaining('Your Branches'), findsOneWidget);
      expect(find.byType(BranchCardItem), findsWidgets);

      // Tapping a service card navigates to Service Details
      await tester.tap(serviceCard);
      await tester.pumpAndSettle();

      expect(find.text('SERVICE_DETAILS_SCREEN'), findsOneWidget);
    });
  });

  group('ServiceDetailsScreen Branch Switching & API Integration Tests', () {
    const mainBranch = BranchModel(
      id: 'branch_main_101',
      name: 'Main Branch',
      address: '123 MG Road, Kochi, Kerala- 682016',
      contactNumber: '9876543210',
      whatsappNumber: '9876543210',
      workingDays: 'Mon-Sun',
      workingHours: '09:00 AM - 09:00 PM',
      isPrimary: true,
      enabledServiceCategoryIds: {'workshop'},
    );

    const aluvaBranch = BranchModel(
      id: 'branch_aluva_202',
      name: 'Aluva Highway Branch',
      address: '456 Highway Bypass, Aluva, Kerala- 683101',
      contactNumber: '9447123456',
      whatsappNumber: '9447123456',
      workingDays: 'Mon-Sat',
      workingHours: '08:00 AM - 06:00 PM',
      isPrimary: false,
      enabledServiceCategoryIds: {'workshop'},
    );

    const tvmBranch = BranchModel(
      id: 'branch_tvm_303',
      name: 'Trivandrum City Branch',
      address: '789 MG Road, Trivandrum, Kerala- 695001',
      contactNumber: '9123456789',
      whatsappNumber: '9123456789',
      workingDays: 'Mon-Fri',
      workingHours: '10:00 AM - 05:00 PM',
      isPrimary: false,
      enabledServiceCategoryIds: {'workshop'},
    );

    testWidgets('Displays all available branches in horizontal list with Main Branch selected by default', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async =>
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
              )),
          branchDetailsProvider.overrideWith((ref, branchId) async {
            if (branchId == mainBranch.id) return mainBranch;
            if (branchId == aluvaBranch.id) return aluvaBranch;
            throw Exception('Branch not found');
          }),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        aluvaBranch,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Horizontal list shows Select Branch label
      expect(find.text('Select Branch'), findsOneWidget);

      // Both branches appear as chips
      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Aluva Highway Branch'), findsOneWidget);

      // Main Branch details are displayed by default
      expect(find.text('123 MG Road, Kochi, Kerala- 682016'), findsOneWidget);
      expect(find.text('Hours: 09:00 AM - 09:00 PM'), findsOneWidget);
    });

    testWidgets('Tapping another branch fetches via GET API, shows loading state, and updates details', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fetchedBranchIds = <String>[];

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async =>
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
              )),
          branchDetailsProvider.overrideWith((ref, branchId) async {
            fetchedBranchIds.add(branchId);
            // Simulate brief latency for loading verification
            await Future<void>.delayed(const Duration(milliseconds: 50));
            if (branchId == mainBranch.id) return mainBranch;
            if (branchId == aluvaBranch.id) return aluvaBranch;
            throw Exception('Branch not found: $branchId');
          }),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        aluvaBranch,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      // Main branch is initially loaded
      expect(find.text('123 MG Road, Kochi, Kerala- 682016'), findsOneWidget);
      expect(fetchedBranchIds, contains(mainBranch.id));

      // Tap on Aluva Highway Branch
      await tester.tap(find.text('Aluva Highway Branch'));
      await tester.pump();

      // While loading: loading indicator is displayed, previous address is gone
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading branch details...'), findsOneWidget);
      expect(find.text('123 MG Road, Kochi, Kerala- 682016'), findsNothing);

      // Complete fetch
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      // Aluva Branch details are now displayed
      expect(find.text('456 Highway Bypass, Aluva, Kerala- 683101'), findsOneWidget);
      expect(find.text('Hours: 08:00 AM - 06:00 PM'), findsOneWidget);
      expect(fetchedBranchIds, contains(aluvaBranch.id));
    });

    testWidgets('Handles API failure with error state and retry mechanism', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      bool shouldFailAluva = true;

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async =>
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
              )),
          branchDetailsProvider.overrideWith((ref, branchId) async {
            if (branchId == mainBranch.id) return mainBranch;
            if (branchId == aluvaBranch.id) {
              if (shouldFailAluva) {
                throw Exception('Connection timeout from branch server');
              }
              return aluvaBranch;
            }
            throw Exception('Branch not found: $branchId');
          }),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        aluvaBranch,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Main branch is active
      expect(find.text('123 MG Road, Kochi, Kerala- 682016'), findsOneWidget);

      // Tap Aluva branch (which will fail)
      await tester.tap(find.text('Aluva Highway Branch'));
      await tester.pumpAndSettle();

      // Error view is displayed with Retry button
      expect(find.text('Failed to load branch details'), findsOneWidget);
      expect(find.textContaining('Connection timeout'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Retry'), findsOneWidget);

      // Previous data is NOT displayed as if it belongs to Aluva
      expect(find.text('123 MG Road, Kochi, Kerala- 682016'), findsNothing);

      // Branch chips are still visible and interactive
      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Aluva Highway Branch'), findsWidgets);

      // Fix failure and tap Retry
      shouldFailAluva = false;
      await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
      await tester.pump();
      await tester.pumpAndSettle();

      // Retry succeeds: Aluva details now displayed
      expect(find.text('456 Highway Bypass, Aluva, Kerala- 683101'), findsOneWidget);
      expect(find.text('Hours: 08:00 AM - 06:00 PM'), findsOneWidget);
    });

    testWidgets('Rapid branch switching isolates requests and shows only the final active branch', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async =>
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
              )),
          branchDetailsProvider.overrideWith((ref, branchId) async {
            // Main branch returns quickly, Aluva takes 100ms, TVM takes 20ms
            if (branchId == mainBranch.id) return mainBranch;
            if (branchId == aluvaBranch.id) {
              await Future<void>.delayed(const Duration(milliseconds: 100));
              return aluvaBranch;
            }
            if (branchId == tvmBranch.id) {
              await Future<void>.delayed(const Duration(milliseconds: 20));
              return tvmBranch;
            }
            throw Exception('Unknown branch');
          }),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        aluvaBranch,
        tvmBranch,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Rapidly tap Aluva, then immediately tap TVM before Aluva finishes
      await tester.tap(find.text('Aluva Highway Branch'));
      await tester.pump(const Duration(milliseconds: 10)); // Aluva is still in-flight

      await tester.tap(find.text('Trivandrum City Branch'));
      await tester.pump();

      // Advance time so both complete
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();

      // TVM was the last requested branch -> TVM details MUST be displayed
      expect(find.text('789 MG Road, Trivandrum, Kerala- 695001'), findsOneWidget);
      expect(find.text('Hours: 10:00 AM - 05:00 PM'), findsOneWidget);

      // Aluva data must NOT overwrite TVM
      expect(find.text('456 Highway Bypass, Aluva, Kerala- 683101'), findsNothing);
    });
  });
}
