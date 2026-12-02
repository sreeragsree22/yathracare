import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/photos_gallery_tab.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/supported_vehicles_section.dart';

class MockVerifiableOnboardingRepository extends Fake
    implements OnboardingRepository {
  MockVerifiableOnboardingRepository({
    this.categoryDetailsMap = const {},
    this.servicesPhotosResponse,
    this.completeDataResponse,
  });

  final Map<String, ServiceBusinessDetailsModel> categoryDetailsMap;
  final ServicesPhotosResponse? servicesPhotosResponse;
  final OnboardingCompleteDetailsResponse? completeDataResponse;

  final List<String> fetchedCategories = [];
  final List<String> fetchedBranches = [];

  @override
  Future<ServiceBusinessDetailsModel?> fetchCategoryBusinessDetails({
    required String categoryId,
    required String branchId,
  }) async {
    fetchedCategories.add(categoryId);
    fetchedBranches.add(branchId);
    final key = '$branchId:$categoryId';
    return categoryDetailsMap[key] ?? categoryDetailsMap[categoryId];
  }

  @override
  Future<ServicesPhotosResponse> getServicesPhotos({
    required String branchId,
    String? categoryId,
  }) async {
    return servicesPhotosResponse ??
        const ServicesPhotosResponse(
          success: true,
          message: 'Photos retrieved',
          data: ServicesPhotosData(
            branchId: 'branch_1',
            workPhotos: {},
            mainPhotos: {},
          ),
        );
  }

  @override
  Future<OnboardingCompleteDetailsResponse> getOnboardingComplete() async {
    return completeDataResponse ??
        const OnboardingCompleteDetailsResponse(
          success: true,
          message: 'Complete details retrieved',
          data: OnboardingCompleteData(
            businessTypes: ['Workshop', 'Parking'],
            branches: [
              BranchModel(
                id: 'branch_1',
                name: 'Kochi Main Branch',
                address: 'MG Road, Kochi',
                isPrimary: true,
              ),
              BranchModel(
                id: 'branch_1793776544_352',
                name: 'Aluva Sub-Branch',
                address: 'Bypass, Aluva',
                isPrimary: false,
              ),
            ],
          ),
        );
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    if (branchId == 'branch_1793776544_352') {
      return const BranchModel(
        id: 'branch_1793776544_352',
        name: 'Aluva Sub-Branch',
        address: 'Bypass, Aluva',
        workingHours: '08:00 AM - 10:00 PM',
        isPrimary: false,
      );
    }
    return const BranchModel(
      id: 'branch_1',
      name: 'Kochi Main Branch',
      address: 'MG Road, Kochi',
      workingHours: '09:00 AM - 09:00 PM',
      isPrimary: true,
    );
  }
}

void main() {
  const mainBranch = BranchModel(
    id: 'branch_1',
    name: 'Kochi Main Branch',
    address: 'MG Road, Kochi',
    isPrimary: true,
  );
  const aluvaBranch = BranchModel(
    id: 'branch_1793776544_352',
    name: 'Aluva Sub-Branch',
    address: 'Bypass, Aluva',
    isPrimary: false,
  );

  testWidgets('Parking category-specific slots & vehicles display correctly without leaks', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1080, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockRepo = MockVerifiableOnboardingRepository(
      categoryDetailsMap: {
        'branch_1:parking': const ServiceBusinessDetailsModel(
          categoryId: 'parking',
          categoryTitle: 'Parking Area',
          businessName: 'Yathra Safe Parking',
          about: '24/7 covered secure parking facility.',
          address: 'MG Road, Kochi',
          supportedVehicleTypes: ['4_wheeler', 'heavy_vehicle'],
          totalSlots: 45,
          rawServiceData: {
            'total_parking_slots': 45,
          },
        ),
      },
      servicesPhotosResponse: const ServicesPhotosResponse(
        success: true,
        message: 'Photos',
        data: ServicesPhotosData(
          branchId: 'branch_1',
          workPhotos: {
            'branch_1:parking': [
              'https://relaxplzz.com/yatracare/public/storage/photos/parking1.jpg'
            ],
            'branch_1:workshop': [
              'https://relaxplzz.com/yatracare/public/storage/photos/workshop1.jpg'
            ],
          },
          mainPhotos: {},
        ),
      ),
    );

    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(mockRepo),
        branchDetailsProvider.overrideWith((ref, branchId) async {
          if (branchId == mainBranch.id) return mainBranch;
          if (branchId == aluvaBranch.id) return aluvaBranch;
          return mainBranch;
        }),
      ],
    );
    addTearDown(container.dispose);

    container.read(branchesProvider.notifier).setBranches([mainBranch, aluvaBranch]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ServiceDetailsScreen(
            serviceId: 'srv_parking',
            categoryId: 'parking',
            branchId: 'branch_1',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Parking business name, slots, and vehicle types
    expect(find.text('Yathra Safe Parking'), findsOneWidget);
    expect(find.text('Total Parking Slots:'), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
    expect(find.text('Supported Vehicles'), findsOneWidget);
    expect(find.byType(SupportedVehiclesSection), findsOneWidget);

    // Switch to Photos tab
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    // Verify only parking photo is loaded, NOT workshop photo
    final photosTab = tester.widget<PhotosGalleryTab>(find.byType(PhotosGalleryTab));
    expect(photosTab.photos, contains('https://relaxplzz.com/yatracare/storage/app/public/photos/parking1.jpg'));
    expect(photosTab.photos.contains('https://relaxplzz.com/yatracare/storage/app/public/photos/workshop1.jpg'), isFalse);
  });

  testWidgets('Ambulance displays common business details with zero extra service fields', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1080, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockRepo = MockVerifiableOnboardingRepository(
      categoryDetailsMap: {
        'branch_1:ambulance': const ServiceBusinessDetailsModel(
          categoryId: 'ambulance',
          categoryTitle: 'Ambulance Service',
          businessName: 'Rapid Response Medical Care',
          about: 'Emergency & ICU road ambulances with ventilator support.',
          address: 'MG Road, Kochi',
          supportedVehicleTypes: ['ambulance'],
          yearsOfExperience: 10,
          customersServed: 1200,
          languages: ['English', 'Malayalam', 'Hindi'],
          rawServiceData: {
            'ambulance_types': ['ICU Ambulance', 'Basic Life Support (BLS)'],
          },
        ),
      },
    );

    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(mockRepo),
        branchDetailsProvider.overrideWith((ref, branchId) async {
          if (branchId == mainBranch.id) return mainBranch;
          if (branchId == aluvaBranch.id) return aluvaBranch;
          return mainBranch;
        }),
      ],
    );
    addTearDown(container.dispose);

    container.read(branchesProvider.notifier).setBranches([mainBranch, aluvaBranch]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ServiceDetailsScreen(
            serviceId: 'srv_ambulance',
            categoryId: 'ambulance',
            branchId: 'branch_1',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Rapid Response Medical Care'), findsOneWidget);
    expect(find.text('10+ Years'), findsNothing);
    expect(find.text('1200+ Customers'), findsNothing);
    expect(find.text('Ambulance Types:'), findsNothing);
  });

  testWidgets('Tyre Repair tyre brands display in Brands Section and Features', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1080, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockRepo = MockVerifiableOnboardingRepository(
      categoryDetailsMap: {
        'branch_1:tyre_repair': const ServiceBusinessDetailsModel(
          categoryId: 'tyre_repair',
          categoryTitle: 'Tyre Repair',
          businessName: 'MRF Tyre Care Hub',
          supportedTyreBrands: ['MRF', 'Michelin', 'Bridgestone'],
          supportedVehicleTypes: ['2_wheeler', '4_wheeler'],
          paymentMethods: ['Cash', 'UPI', 'Cards'],
          rawServiceData: {
            'supported_tyre_brands': ['MRF', 'Michelin', 'Bridgestone'],
          },
        ),
      },
    );

    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(mockRepo),
        branchDetailsProvider.overrideWith((ref, branchId) async {
          if (branchId == mainBranch.id) return mainBranch;
          if (branchId == aluvaBranch.id) return aluvaBranch;
          return mainBranch;
        }),
      ],
    );
    addTearDown(container.dispose);

    container.read(branchesProvider.notifier).setBranches([mainBranch, aluvaBranch]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ServiceDetailsScreen(
            serviceId: 'srv_tyre',
            categoryId: 'tyre_repair',
            branchId: 'branch_1',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('MRF Tyre Care Hub'), findsOneWidget);
    expect(find.text('Supported Tyre Brands:'), findsOneWidget);
    expect(find.text('MRF, Michelin, Bridgestone'), findsOneWidget);
    expect(find.text('Payment Methods:'), findsNothing);
  });

  testWidgets('Sub-branch switching reloads dedicated branch data without cross-branch photo bleed', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1080, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final mockRepo = MockVerifiableOnboardingRepository(
      categoryDetailsMap: {
        'branch_1:towing': const ServiceBusinessDetailsModel(
          categoryId: 'towing',
          categoryTitle: 'Towing Service',
          businessName: 'Kochi Central Towing',
          address: 'MG Road, Kochi',
          isLicensed: true,
          isInsured: true,
          has24x7LiveSupport: true,
        ),
        'branch_1793776544_352:towing': const ServiceBusinessDetailsModel(
          categoryId: 'towing',
          categoryTitle: 'Towing Service',
          businessName: 'Aluva Highway Heavy Recovery',
          address: 'Bypass, Aluva',
          isLicensed: true,
          isInsured: true,
          has24x7LiveSupport: true,
        ),
      },
      servicesPhotosResponse: const ServicesPhotosResponse(
        success: true,
        message: 'Photos',
        data: ServicesPhotosData(
          branchId: 'branch_1793776544_352',
          workPhotos: {
            'branch_1793776544_352:towing': [
              'https://relaxplzz.com/yatracare/public/storage/photos/aluva_tow.jpg'
            ],
            'branch_1:towing': [
              'https://relaxplzz.com/yatracare/public/storage/photos/kochi_tow.jpg'
            ],
          },
          mainPhotos: {},
        ),
      ),
    );

    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(mockRepo),
        branchDetailsProvider.overrideWith((ref, branchId) async {
          if (branchId == mainBranch.id) return mainBranch;
          if (branchId == aluvaBranch.id) return aluvaBranch;
          return mainBranch;
        }),
      ],
    );
    addTearDown(container.dispose);

    container.read(branchesProvider.notifier).setBranches([mainBranch, aluvaBranch]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: ServiceDetailsScreen(
            serviceId: 'srv_towing',
            categoryId: 'towing',
            branchId: 'branch_1',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Initially Main Branch (Kochi Central Towing)
    expect(find.text('Kochi Central Towing'), findsOneWidget);
    expect(find.text('Valid Commercial Towing License:'), findsOneWidget);

    // Switch branch to Aluva Sub-Branch
    await tester.tap(find.text('Aluva Sub-Branch'));
    await tester.pumpAndSettle();

    // Now Aluva Sub-Branch details should be displayed
    expect(find.text('Aluva Highway Heavy Recovery'), findsOneWidget);
    expect(find.text('Bypass, Aluva'), findsOneWidget);

    // Switch to photos tab
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    final photosTab = tester.widget<PhotosGalleryTab>(find.byType(PhotosGalleryTab));
    // Verify Aluva photo is present, Kochi photo is excluded
    expect(photosTab.photos, contains('https://relaxplzz.com/yatracare/storage/app/public/photos/aluva_tow.jpg'));
    expect(photosTab.photos.contains('https://relaxplzz.com/yatracare/storage/app/public/photos/kochi_tow.jpg'), isFalse);
  });
}
