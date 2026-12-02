import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/sections/services/parking/parking_section.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class _FakeOnboardingRepositoryForSync implements OnboardingRepository {
  final Map<String, ServiceBusinessDetailsModel> mockCategoryDetails = {};

  @override
  Future<ServiceBusinessDetailsModel?> fetchCategoryBusinessDetails({
    required String categoryId,
    required String branchId,
  }) async {
    return mockCategoryDetails['$branchId:$categoryId'];
  }

  @override
  Future<OnboardingCompleteDetailsResponse> getOnboardingComplete() async {
    return const OnboardingCompleteDetailsResponse(
      success: true,
      message: 'OK',
      data: OnboardingCompleteData(
        provider: OnboardingProviderModel(
          businessName: 'YathraCare HQ',
          ownerName: 'Test Owner',
          email: 'hq@yathracare.com',
          contactNumber: '+919876543210',
          whatsappNumber: '+919876543210',
          workingDays: 'Mon-Sat',
          workingHours: '09:00 AM - 09:00 PM',
        ),
        businessTypes: [ServiceIdentifiers.parking],
        branches: [
          BranchModel(
            id: 'branch_1793776544_352',
            name: 'Kochi Main Branch',
            address: '123 MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
            contactNumber: '+919876543210',
            whatsappNumber: '+919876543210',
            enabledServiceCategoryIds: {ServiceIdentifiers.parking},
          ),
          BranchModel(
            id: 'branch_secondary_999',
            name: 'Aluva Branch',
            address: '456 Aluva Bypass',
            landmark: 'Opp Bus Stand',
            isPrimary: false,
            contactNumber: '+919876543211',
            whatsappNumber: '+919876543211',
            enabledServiceCategoryIds: {ServiceIdentifiers.parking},
          ),
        ],
      ),
    );
  }

  @override
  Future<ServicesPhotosResponse> getServicesPhotos({
    required String branchId,
    String? categoryId,
  }) async {
    return const ServicesPhotosResponse(
      success: true,
      message: 'OK',
      data: ServicesPhotosData(),
    );
  }

  @override
  Future<bool> completeOnboarding() async => true;

  @override
  Future<Map<String, dynamic>?> getOnboardingCompleteData() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestBranchListNotifier extends BranchListNotifier {
  final List<BranchModel> _initial;
  _TestBranchListNotifier(this._initial);

  @override
  List<BranchModel> build() => _initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Category Business Details & Provider Profile Sync Tests', () {
    late _FakeOnboardingRepositoryForSync fakeRepo;

    setUp(() {
      fakeRepo = _FakeOnboardingRepositoryForSync();
    });

    test('categoryBusinessDetailsProvider retrieves and caches details for branch & category',
        () async {
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      fakeRepo.mockCategoryDetails['branch_1793776544_352:parking'] =
          const ServiceBusinessDetailsModel(
        categoryId: 'parking',
        categoryTitle: 'Parking',
        totalSlots: 22222,
        availableSlots: 100,
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brands: ['Maruti Suzuki', 'Hyundai'],
        amenities: ['CCTV Surveillance', 'Covered Parking'],
        stationHighlights: ['24/7 Access', 'Security Guard'],
        isConfigured: true,
      );

      final result = await container.read(
        categoryBusinessDetailsProvider(
          const CategoryBusinessDetailsArgs(
            categoryId: 'parking',
            branchId: 'branch_1793776544_352',
          ),
        ).future,
      );

      expect(result, isNotNull);
      expect(result!.totalSlots, equals(22222));
      expect(result.availableSlots, equals(100));
      expect(result.supportedVehicleTypes,
          containsAll(['Four Wheeler / Car', 'Two Wheeler / Bike']));
      expect(result.brands, contains('Maruti Suzuki'));
      expect(result.amenities, contains('CCTV Surveillance'));
      expect(result.stationHighlights, contains('24/7 Access'));

      // Check it synchronized to perServiceBusinessDetailsProvider
      final perService = container.read(perServiceBusinessDetailsProvider);
      expect(perService['branch_1793776544_352:parking'], isNotNull);
      expect(perService['branch_1793776544_352:parking']!.totalSlots, equals(22222));
    });

    testWidgets(
        'ProviderProfileScreen displays category-specific details and does not show "Not configured"',
        (tester) async {
      fakeRepo.mockCategoryDetails['branch_1793776544_352:parking'] =
          const ServiceBusinessDetailsModel(
        categoryId: 'parking',
        categoryTitle: 'Parking',
        totalSlots: 22222,
        availableSlots: 150,
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brands: ['Honda', 'Toyota'],
        amenities: ['CCTV Surveillance', 'EV Charging Spot'],
        stationHighlights: ['Covered Facility'],
        isConfigured: true,
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(fakeRepo),
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.parking}),
          activeBranchTabProvider
              .overrideWith((ref) => 'branch_1793776544_352'),
          activeServiceTabProvider
              .overrideWith((ref) => ServiceIdentifiers.parking),
          branchesProvider.overrideWith(() => _TestBranchListNotifier([
                const BranchModel(
                  id: 'branch_1793776544_352',
                  name: 'Kochi Main Branch',
                  address: '123 MG Road, Kochi',
                  isPrimary: true,
                  enabledServiceCategoryIds: {ServiceIdentifiers.parking},
                ),
              ])),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: ServiceIdentifiers.parking,
              initialBranchId: 'branch_1793776544_352',
            ),
          ),
        ),
      );

      // Settle async fetch of categoryBusinessDetailsProvider
      await tester.pumpAndSettle();

      // Verify the parking fields are rendered
      expect(find.text('22222 Slots'), findsOneWidget);
      expect(find.text('150 Slots'), findsOneWidget);
      expect(find.text('Four Wheeler / Car, Two Wheeler / Bike'), findsOneWidget);
      expect(find.text('Honda, Toyota'), findsOneWidget);
      expect(find.text('CCTV Surveillance, EV Charging Spot'), findsOneWidget);
      expect(find.text('Covered Facility'), findsOneWidget);

      // Verify "Not configured for this branch" is NOT displayed
      expect(find.text('Not configured for this branch'), findsNothing);
    });

    testWidgets(
        'ProviderProfileScreen shows "Not configured for this branch" when branch has unconfigured details',
        (tester) async {
      // Do not populate mockCategoryDetails for branch_secondary_999

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(fakeRepo),
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.parking}),
          activeBranchTabProvider
              .overrideWith((ref) => 'branch_secondary_999'),
          activeServiceTabProvider
              .overrideWith((ref) => ServiceIdentifiers.parking),
          branchesProvider.overrideWith(() => _TestBranchListNotifier([
                const BranchModel(
                  id: 'branch_secondary_999',
                  name: 'Aluva Branch',
                  address: '456 Aluva Bypass',
                  isPrimary: false,
                  enabledServiceCategoryIds: {ServiceIdentifiers.parking},
                ),
              ])),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: ServiceIdentifiers.parking,
              initialBranchId: 'branch_secondary_999',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Since no details are configured for this branch, it must show empty state
      expect(find.text('Not configured for this branch'), findsOneWidget);
      expect(find.text('22222 Slots'), findsNothing);
    });

    testWidgets('ParkingSection widget renders total slots, available slots, amenities, and highlights',
        (tester) async {
      final totalSlotsCtrl = TextEditingController(text: '100');
      final availableSlotsCtrl = TextEditingController(text: '40');
      List<String> selectedAmenities = ['CCTV Surveillance'];
      List<String> selectedHighlights = ['24/7 Access'];
      bool addAmenityTapped = false;
      bool addHighlightTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return ParkingSection(
                  totalSlotsController: totalSlotsCtrl,
                  availableSlotsController: availableSlotsCtrl,
                  availableAmenities: const ['CCTV Surveillance', 'Covered Parking', 'EV Charging'],
                  selectedAmenities: selectedAmenities,
                  onAmenitiesChanged: (updated) {
                    setState(() {
                      selectedAmenities = updated;
                    });
                  },
                  onAddAmenityTap: () => addAmenityTapped = true,
                  availableHighlights: const ['24/7 Access', 'Security Guard', 'Valet Parking'],
                  selectedHighlights: selectedHighlights,
                  onHighlightsChanged: (updated) {
                    setState(() {
                      selectedHighlights = updated;
                    });
                  },
                  onAddHighlightTap: () => addHighlightTapped = true,
                );
              },
            ),
          ),
        ),
      );

      // Verify fields exist
      expect(find.text('Total Parking Slots'), findsOneWidget);
      expect(find.text('Available Parking Slots'), findsOneWidget);
      expect(find.text('Parking Amenities'), findsOneWidget);
      expect(find.text('Facility Highlights'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('CCTV Surveillance'), findsOneWidget);
      expect(find.text('24/7 Access'), findsOneWidget);

      // Tap an unselected amenity ('Covered Parking')
      await tester.tap(find.text('Covered Parking'));
      await tester.pumpAndSettle();
      expect(selectedAmenities, contains('Covered Parking'));

      // Tap an unselected highlight ('Security Guard')
      await tester.tap(find.text('Security Guard'));
      await tester.pumpAndSettle();
      expect(selectedHighlights, contains('Security Guard'));

      // Tap add buttons
      await tester.tap(find.text('Add Amenity'));
      expect(addAmenityTapped, isTrue);

      await tester.tap(find.text('Add Highlight'));
      expect(addHighlightTapped, isTrue);
    });
  });
}
