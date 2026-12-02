import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';
import 'package:yathracare_provider/features/service_details/presentation/widgets/additional_service_info_section.dart';

class Mock17CategoriesOnboardingRepository extends Fake
    implements OnboardingRepository {
  Mock17CategoriesOnboardingRepository({
    this.categoryDetailsMap = const {},
  });

  final Map<String, ServiceBusinessDetailsModel> categoryDetailsMap;
  final List<String> fetchedRequests = [];

  @override
  Future<ServiceBusinessDetailsModel?> fetchCategoryBusinessDetails({
    required String categoryId,
    required String branchId,
  }) async {
    fetchedRequests.add('$branchId:$categoryId');
    return categoryDetailsMap['$branchId:$categoryId'] ??
        categoryDetailsMap[categoryId];
  }

  @override
  Future<ServicesPhotosResponse> getServicesPhotos({
    required String branchId,
    String? categoryId,
  }) async {
    return const ServicesPhotosResponse(
      success: true,
      message: 'Success',
      data: ServicesPhotosData(branchId: 'branch_1'),
    );
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    return BranchModel(
      id: branchId,
      name: branchId == 'branch_1' ? 'Kochi Main' : 'Aluva Sub-Branch',
      address: '123 Test Street, Kerala',
      workingDays: 'Mon-Sat',
      workingHours: '09:00 AM - 08:00 PM',
      isPrimary: branchId == 'branch_1',
      enabledServiceCategoryIds: const {'workshop'},
    );
  }
}

void main() {
  const mainBranch = BranchModel(
    id: 'branch_1',
    name: 'Kochi Main',
    address: '123 Test Street, Kerala',
    isPrimary: true,
    enabledServiceCategoryIds: {'workshop'},
  );

  const subBranch = BranchModel(
    id: 'branch_2',
    name: 'Aluva Sub-Branch',
    address: 'Bypass, Aluva, Kerala',
    isPrimary: false,
    enabledServiceCategoryIds: {'workshop'},
  );

  group('Service Details — Branch Initialization & Switching Tests', () {
    testWidgets('Initializes with explicit widget.branchId directly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockRepo = Mock17CategoriesOnboardingRepository(
        categoryDetailsMap: {
          'branch_2:workshop': const ServiceBusinessDetailsModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            businessName: 'Aluva Fast Workshop',
            serviceArea: '25km',
          ),
        },
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
          branchDetailsProvider.overrideWith((ref, branchId) async =>
              branchId == 'branch_2' ? subBranch : mainBranch),
        ],
      );
      addTearDown(container.dispose);
      container.read(branchesProvider.notifier).setBranches([mainBranch, subBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
              branchId: 'branch_2',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aluva Fast Workshop'), findsOneWidget);
      expect(mockRepo.fetchedRequests, contains('branch_2:workshop'));
    });

    testWidgets('Switching branch chips reloads correct data without stale overwrite', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockRepo = Mock17CategoriesOnboardingRepository(
        categoryDetailsMap: {
          'branch_1:workshop': const ServiceBusinessDetailsModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            businessName: 'Kochi Central Hub',
            serviceArea: '10km',
          ),
          'branch_2:workshop': const ServiceBusinessDetailsModel(
            categoryId: 'workshop',
            categoryTitle: 'Workshop',
            businessName: 'Aluva Express Care',
            serviceArea: '30km',
          ),
        },
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
          branchDetailsProvider.overrideWith((ref, branchId) async =>
              branchId == 'branch_2' ? subBranch : mainBranch),
        ],
      );
      addTearDown(container.dispose);
      container.read(branchesProvider.notifier).setBranches([mainBranch, subBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
              branchId: 'branch_1',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kochi Central Hub'), findsOneWidget);

      // Tap on Aluva Sub-Branch chip
      await tester.tap(find.text('Aluva Sub-Branch'));
      await tester.pumpAndSettle();

      expect(find.text('Aluva Express Care'), findsOneWidget);
      expect(mockRepo.fetchedRequests, contains('branch_2:workshop'));
    });
  });

  group('Service Details — Branch / Category Eligibility & Mismatch Handling', () {
    testWidgets('Displays warning banner when category is not enabled for branch', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const restrictedBranch = BranchModel(
        id: 'branch_res',
        name: 'Restricted Branch',
        enabledServiceCategoryIds: {'parking', 'fuel'},
        isPrimary: true,
      );

      final container = ProviderContainer(
        overrides: [
          branchDetailsProvider.overrideWith((ref, branchId) async => restrictedBranch),
        ],
      );
      addTearDown(container.dispose);
      container.read(branchesProvider.notifier).setBranches([restrictedBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ServiceDetailsScreen(
              serviceId: 'srv_1',
              categoryId: 'workshop',
              branchId: 'branch_res',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Service Unavailable at Branch'), findsOneWidget);
      expect(find.textContaining('not enabled for branch'), findsOneWidget);
    });
  });

  group('Service Details — Structured UI Rendering Tests', () {
    testWidgets('Car and Bike Rental renders separate structured cards', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AdditionalServiceInfoSection(
                categorySpecificFields: {
                  'car_rental': {
                    'available_car_types': ['Sedan', 'SUV'],
                    'why_choose_us': ['24x7 Road Assistance', 'Clean Cars'],
                    'vehicle_home_delivery_available': true,
                  },
                  'bike_rental': {
                    'available_bike_types': ['Sport', 'Scooter'],
                    'why_choose_us': ['Free Helmet Included'],
                    'vehicle_home_delivery_available': false,
                  },
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Car Rental'), findsOneWidget);
      expect(find.text('Bike Rental'), findsOneWidget);
      expect(find.text('Sedan, SUV'), findsOneWidget);
      expect(find.text('Sport, Scooter'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Not Available'), findsOneWidget);
    });

    testWidgets('Taxi Fleet Details renders separate vehicle cards', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AdditionalServiceInfoSection(
                categorySpecificFields: {
                  'taxi_fleet_details': [
                    {
                      'model_name': 'Toyota Innova Crysta',
                      'registration_number': 'KL-07-CD-1234',
                      'vehicle_category': 'SUV',
                      'seating_capacity': 7,
                    },
                    {
                      'model_name': 'Maruti Dzire',
                      'registration_number': 'KL-07-AB-5678',
                      'vehicle_category': 'Sedan',
                      'seating_capacity': 4,
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Taxi Fleet Details (2)'), findsOneWidget);
      expect(find.text('Toyota Innova Crysta'), findsOneWidget);
      expect(find.text('KL-07-CD-1234'), findsOneWidget);
      expect(find.text('7 Seats'), findsOneWidget);
      expect(find.text('Maruti Dzire'), findsOneWidget);
      expect(find.text('4 Seats'), findsOneWidget);
    });

    testWidgets('Vehicle Marketplace popular_vehicles renders separate cards', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AdditionalServiceInfoSection(
                categorySpecificFields: {
                  'popular_vehicles': [
                    {
                      'model_name': 'Hyundai Creta SX',
                      'body_type': 'SUV',
                      'fuel_type': 'Diesel',
                    },
                    {
                      'model_name': 'Tata Nexon EV',
                      'body_type': 'Compact SUV',
                      'fuel_type': 'Electric',
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Popular Vehicles (2)'), findsOneWidget);
      expect(find.text('Hyundai Creta SX'), findsOneWidget);
      expect(find.text('SUV'), findsOneWidget);
      expect(find.text('Diesel'), findsOneWidget);
      expect(find.text('Tata Nexon EV'), findsOneWidget);
      expect(find.text('Electric'), findsOneWidget);
    });
  });

  group('Service Details — All 17 Categories Field Specification Tests', () {
    const repo = ApiServiceDetailsRepository();

    test('1. Workshop: radius, vehicles, brands, about, experience, customers, payment methods', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_workshop',
        categoryId: ServiceIdentifiers.workshop,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'workshop', categoryTitle: 'workshop',
          businessName: 'Speedy Auto Workshop',
          serviceArea: '15km',
          supportedVehicleTypes: ['4_wheeler'],
          brands: ['Maruti Suzuki', 'Hyundai'],
          about: 'Certified multi-brand workshop',
          yearsOfExperience: 8,
          customersServed: 500,
          paymentMethods: ['Cash', 'UPI'],
        ),
      );

      expect(model.categorySpecificFields['service_radius'], '15km');
      expect(model.supportedVehicles, ['4_wheeler']);
      expect(model.brands.map((b) => b.name), containsAll(['Maruti Suzuki', 'Hyundai']));
      expect(model.description, 'Certified multi-brand workshop');
      expect(model.yearsOfExperience, 8);
      expect(model.customersServed, 500);
      expect(model.paymentMethods, ['Cash', 'UPI']);
    });

    test('2. Fuel Station: fuel types, amenities, highlights, pre-order. NO about, brands, exp', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_fuel',
        categoryId: ServiceIdentifiers.fuel,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'fuel', categoryTitle: 'fuel',
          availableFuelTypes: ['Petrol', 'Diesel', 'CNG'],
          amenities: ['Restroom', 'ATM'],
          stationHighlights: ['24x7 Service', 'Digital Payments'],
          reorderFuelAvailable: true,
          about: 'Should not appear',
          yearsOfExperience: 5,
        ),
      );

      expect(model.categorySpecificFields['fuel_types'], ['Petrol', 'Diesel', 'CNG']);
      expect(model.categorySpecificFields['station_amenities'], ['Restroom', 'ATM']);
      expect(model.categorySpecificFields['station_highlights'], ['24x7 Service', 'Digital Payments']);
      expect(model.categorySpecificFields['pre_order_fuel_available'], isTrue);
      expect(model.description, isEmpty);
      expect(model.yearsOfExperience, isNull);
      expect(model.brands, isEmpty);
    });

    test('3. Taxi Service: brands, vehicle types, taxi fleet details', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_taxi',
        categoryId: ServiceIdentifiers.taxiService,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'taxi_service', categoryTitle: 'taxi_service',
          brands: ['Toyota'],
          availableVehicleTypes: ['Sedan', 'SUV'],
          taxiVehicles: [
            TaxiVehicleItem(
              id: '1',
              modelName: 'Innova',
              carNumber: 'KL-01-9999',
              vehicleType: 'SUV',
              seatingCapacity: 7,
            ),
          ],
        ),
      );

      expect(model.brands.map((b) => b.name), contains('Toyota'));
      expect(model.categorySpecificFields['vehicle_types'], ['Sedan', 'SUV']);
      expect((model.categorySpecificFields['taxi_fleet_details'] as List).length, 1);
    });

    test('4. Doorstep Service: vehicles, experience, about. NO brands or payments', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_doorstep',
        categoryId: ServiceIdentifiers.doorstepService,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'doorstep_service', categoryTitle: 'doorstep_service',
          supportedVehicleTypes: ['2_wheeler', '4_wheeler'],
          yearsOfExperience: 6,
          about: 'On-demand mobile doorstep repairs',
          brands: ['Honda'],
          paymentMethods: ['Cash'],
        ),
      );

      expect(model.supportedVehicles, ['2_wheeler', '4_wheeler']);
      expect(model.yearsOfExperience, 6);
      expect(model.description, 'On-demand mobile doorstep repairs');
      expect(model.brands, isEmpty);
      expect(model.paymentMethods, isEmpty);
    });

    test('5. Towing Service: vehicles, license, insurance, support, no hidden charges, payments', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_towing',
        categoryId: ServiceIdentifiers.towing,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'towing', categoryTitle: 'towing',
          supportedVehicleTypes: ['4_wheeler', 'Heavy'],
          isLicensed: true,
          isInsured: true,
          has24x7LiveSupport: true,
          noHiddenCharges: true,
          paymentMethods: ['Cash', 'UPI', 'Netbanking'],
        ),
      );

      expect(model.supportedVehicles, ['4_wheeler', 'Heavy']);
      expect(model.categorySpecificFields['valid_commercial_towing_license'], isTrue);
      expect(model.categorySpecificFields['fully_insured_transit_service'], isTrue);
      expect(model.categorySpecificFields['live_support_24x7'], isTrue);
      expect(model.categorySpecificFields['no_hidden_charges_guarantee'], isTrue);
      expect(model.paymentMethods, ['Cash', 'UPI', 'Netbanking']);
      expect(model.description, isEmpty);
    });

    test('6. Service Station: vehicles, brands, about, radius', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_ss',
        categoryId: ServiceIdentifiers.serviceStation,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'service_station', categoryTitle: 'service_station',
          supportedVehicleTypes: ['2_wheeler', '4_wheeler'],
          brands: ['Honda', 'Yamaha'],
          about: 'Complete express service station',
          serviceArea: '12km',
        ),
      );

      expect(model.supportedVehicles, ['2_wheeler', '4_wheeler']);
      expect(model.brands.map((b) => b.name), containsAll(['Honda', 'Yamaha']));
      expect(model.description, 'Complete express service station');
      expect(model.categorySpecificFields['service_radius'], '12km');
    });

    test('7. EV Charging Station: slots, amenities, highlights. NO about, brands, exp', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_ev',
        categoryId: ServiceIdentifiers.evCharging,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'ev_charging', categoryTitle: 'ev_charging',
          availableEvSlots: 6,
          amenities: ['Cafe', 'WiFi'],
          stationHighlights: ['Fast DC Charging'],
          about: 'Should not show',
          brands: ['Tesla'],
        ),
      );

      expect(model.categorySpecificFields['available_ev_slots'], 6);
      expect(model.categorySpecificFields['station_amenities'], ['Cafe', 'WiFi']);
      expect(model.categorySpecificFields['station_highlights'], ['Fast DC Charging']);
      expect(model.description, isEmpty);
      expect(model.brands, isEmpty);
    });

    test('8. Vehicle Detailing & Wash: vehicles, brands, about, experience, languages', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_detail',
        categoryId: ServiceIdentifiers.vehicleDetailing,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'vehicle_detailing', categoryTitle: 'vehicle_detailing',
          supportedVehicleTypes: ['4_wheeler'],
          brands: ['3M', 'Meguiars'],
          about: 'Ceramic and PPF specialists',
          yearsOfExperience: 4,
          languages: ['English', 'Malayalam'],
        ),
      );

      expect(model.supportedVehicles, ['4_wheeler']);
      expect(model.brands.map((b) => b.name), containsAll(['3M', 'Meguiars']));
      expect(model.description, 'Ceramic and PPF specialists');
      expect(model.yearsOfExperience, 4);
      expect(model.languages, ['English', 'Malayalam']);
    });

    test('9. Pollution Check: about, experience, languages. NO vehicles, brands', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_poll',
        categoryId: ServiceIdentifiers.pollutionCheck,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'pollution_check', categoryTitle: 'pollution_check',
          about: 'Govt certified emission testing center',
          yearsOfExperience: 7,
          languages: ['Malayalam', 'English'],
          supportedVehicleTypes: ['4_wheeler'],
          brands: ['Toyota'],
        ),
      );

      expect(model.description, 'Govt certified emission testing center');
      expect(model.yearsOfExperience, 7);
      expect(model.languages, ['Malayalam', 'English']);
      expect(model.supportedVehicles, isEmpty);
      expect(model.brands, isEmpty);
    });

    test('10. Vehicle Marketplace: brands, popular vehicles, vehicle types, why choose, delivery, about, languages', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_market',
        categoryId: ServiceIdentifiers.marketplace,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'marketplace', categoryTitle: 'marketplace',
          brands: ['Hyundai', 'Tata'],
          popularVehicles: [
            MarketplacePopularVehicleItem(
              id: '1',
              name: 'Tata Punch',
              category: 'SUV',
              fuelType: 'Petrol',
              imagePath: 'assets/images/car1.png',
            ),
          ],
          availableVehicleTypes: ['Hatchback', 'Sedan'],
          whyChoose: ['Verified Inspection'],
          deliveryAvailable: true,
          about: 'Pre-owned certified cars',
          languages: ['English', 'Hindi'],
        ),
      );

      expect(model.brands.map((b) => b.name), containsAll(['Hyundai', 'Tata']));
      expect((model.categorySpecificFields['popular_vehicles'] as List).length, 1);
      expect(model.categorySpecificFields['available_vehicle_types'], ['Hatchback', 'Sedan']);
      expect(model.categorySpecificFields['why_choose_us'], ['Verified Inspection']);
      expect(model.categorySpecificFields['vehicle_home_delivery_available'], isTrue);
      expect(model.description, 'Pre-owned certified cars');
      expect(model.languages, ['English', 'Hindi']);
    });

    test('11. Vehicle Scrap: registered facility, license, expert staff, 24x7, guarantee, payments', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_scrap',
        categoryId: ServiceIdentifiers.vehicleScrap,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'vehicle_scrap', categoryTitle: 'vehicle_scrap',
          isRegistered: true,
          isLicensed: true,
          hasExpertStaff: true,
          has24x7LiveSupport: true,
          noHiddenCharges: true,
          paymentMethods: ['Cash', 'Direct Bank Transfer'],
        ),
      );

      expect(model.categorySpecificFields['government_registered_facility'], isTrue);
      expect(model.categorySpecificFields['license_verified'], isTrue);
      expect(model.categorySpecificFields['expert_staff_and_technicians'], isTrue);
      expect(model.categorySpecificFields['live_support_24x7'], isTrue);
      expect(model.categorySpecificFields['no_hidden_charges_guarantee'], isTrue);
      expect(model.paymentMethods, ['Cash', 'Direct Bank Transfer']);
    });

    test('12. Ambulance: strictly common business details only, ZERO extra service fields', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_amb',
        categoryId: ServiceIdentifiers.ambulance,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'ambulance', categoryTitle: 'ambulance',
          businessName: 'City Lifeline Ambulance',
          about: 'Emergency care',
          yearsOfExperience: 10,
          customersServed: 900,
          paymentMethods: ['Cash'],
          supportedVehicleTypes: ['ambulance'],
        ),
      );

      expect(model.serviceName, 'City Lifeline Ambulance');
      expect(model.description, isEmpty);
      expect(model.yearsOfExperience, isNull);
      expect(model.customersServed, isNull);
      expect(model.supportedVehicles, isEmpty);
      expect(model.paymentMethods, isEmpty);
      expect(model.brands, isEmpty);
      expect(model.categorySpecificFields.containsKey('years_of_experience'), isFalse);
      expect(model.categorySpecificFields.containsKey('customers_served'), isFalse);
      expect(model.categorySpecificFields.containsKey('payment_methods'), isFalse);
      expect(model.categorySpecificFields.containsKey('vehicles_supported'), isFalse);
    });

    test('13. Car and Bike Rental: separated nested maps for car and bike', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_rent',
        categoryId: ServiceIdentifiers.rental,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'rental', categoryTitle: 'rental',
          availableCarTypes: ['Sedan'],
          carWhyChoose: ['Clean interiors'],
          carDeliveryAvailable: true,
          availableBikeTypes: ['Scooter'],
          bikeWhyChoose: ['Helmets included'],
          bikeDeliveryAvailable: false,
        ),
      );

      expect(model.categorySpecificFields['car_rental'], isNotNull);
      expect(model.categorySpecificFields['bike_rental'], isNotNull);
      expect(model.categorySpecificFields['car_rental']['available_car_types'], ['Sedan']);
      expect(model.categorySpecificFields['bike_rental']['available_bike_types'], ['Scooter']);
    });

    test('14. Tyre Repair: supported tyre brands, about, experience, jobs completed, languages', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_tyre',
        categoryId: ServiceIdentifiers.tyreRepair,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'tyre_repair', categoryTitle: 'tyre_repair',
          supportedTyreBrands: ['Apollo', 'MRF'],
          about: 'Expert puncture and wheel alignment',
          yearsOfExperience: 5,
          jobsCompleted: 1500,
          languages: ['Malayalam', 'Tamil'],
        ),
      );

      expect(model.categorySpecificFields['supported_tyre_brands'], ['Apollo', 'MRF']);
      expect(model.categorySpecificFields['jobs_completed'], 1500);
      expect(model.description, 'Expert puncture and wheel alignment');
      expect(model.yearsOfExperience, 5);
      expect(model.languages, ['Malayalam', 'Tamil']);
      expect(model.paymentMethods, isEmpty);
    });

    test('15. Vehicle Care: vehicles, brands, about, experience, languages. NO radius or payments', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_care',
        categoryId: ServiceIdentifiers.vehicleCare,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'vehicle_care', categoryTitle: 'vehicle_care',
          supportedVehicleTypes: ['4_wheeler'],
          brands: ['Maruti', 'Hyundai'],
          about: 'Complete car detailing & maintenance',
          yearsOfExperience: 3,
          languages: ['English'],
          serviceArea: '20km',
        ),
      );

      expect(model.supportedVehicles, ['4_wheeler']);
      expect(model.brands.map((b) => b.name), containsAll(['Maruti', 'Hyundai']));
      expect(model.description, 'Complete car detailing & maintenance');
      expect(model.yearsOfExperience, 3);
      expect(model.languages, ['English']);
      expect(model.categorySpecificFields.containsKey('service_radius'), isFalse);
    });

    test('16. Parking: vehicles serviced, total parking slots ONLY. NO about, brands, exp, radius', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_park',
        categoryId: ServiceIdentifiers.parking,
        branch: mainBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'parking', categoryTitle: 'parking',
          supportedVehicleTypes: ['2_wheeler', '4_wheeler'],
          totalSlots: 50,
          about: 'Should not appear',
          brands: ['MRF'],
          yearsOfExperience: 4,
          serviceArea: '10km',
          deliveryAvailable: true,
        ),
      );

      expect(model.supportedVehicles, ['2_wheeler', '4_wheeler']);
      expect(model.categorySpecificFields['total_parking_slots'], 50);
      expect(model.description, isEmpty);
      expect(model.brands, isEmpty);
      expect(model.yearsOfExperience, isNull);
      expect(model.languages, isEmpty);
      expect(model.categorySpecificFields.containsKey('service_radius'), isFalse);
      expect(model.categorySpecificFields.containsKey('delivery_available'), isFalse);
    });

    test('17. Accessories: vehicles, brands, about, experience, per-branch service radius', () async {
      final model = await repo.getServiceDetails(
        serviceId: 'srv_acc',
        categoryId: ServiceIdentifiers.accessories,
        branch: subBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: 'accessories', categoryTitle: 'accessories',
          supportedVehicleTypes: ['4_wheeler'],
          brands: ['Pioneer', 'Sony'],
          about: 'High-end car audio & lighting',
          yearsOfExperience: 6,
          serviceArea: '25km',
        ),
      );

      expect(model.supportedVehicles, ['4_wheeler']);
      expect(model.brands.map((b) => b.name), containsAll(['Pioneer', 'Sony']));
      expect(model.description, 'High-end car audio & lighting');
      expect(model.yearsOfExperience, 6);
      expect(model.categorySpecificFields['service_radius'], '25km');
    });
  });
}
