import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/fuel_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/fuel_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/taxi_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/doorstep_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/towing_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/workshop_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/doorstep_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/towing_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/taxi_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/workshop_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class SpyTowingRepository implements TowingRepository {
  int saveCount = 0;
  TowingBusinessDetailsModel? lastSavedPayload;
  bool shouldSucceed = true;

  @override
  Future<TowingDetailsResponse> saveTowingDetails(
      TowingBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const TowingDetailsResponse(
        success: false,
        message: 'Server validation error',
      );
    }
    return TowingDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<TowingDetailsResponse> getTowingDetails(String branchId) async {
    return const TowingDetailsResponse(
      success: false,
      message: 'Not implemented',
    );
  }
}

class SpyDoorstepRepository implements DoorstepRepository {
  int saveCount = 0;
  DoorstepBusinessDetailsModel? lastSavedPayload;
  bool shouldSucceed = true;

  @override
  Future<DoorstepDetailsResponse> saveDoorstepDetails(
      DoorstepBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const DoorstepDetailsResponse(
        success: false,
        message: 'Server validation error',
      );
    }
    return DoorstepDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<DoorstepDetailsResponse> getDoorstepDetails(String branchId) async {
    return const DoorstepDetailsResponse(
      success: false,
      message: 'Not implemented',
    );
  }
}

class SpyFuelRepository implements FuelRepository {
  int saveCount = 0;
  FuelBusinessDetailsModel? lastSavedPayload;
  bool shouldSucceed = true;

  @override
  Future<FuelDetailsResponse> saveFuelDetails(
      FuelBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const FuelDetailsResponse(
        success: false,
        message: 'Server validation error',
      );
    }
    return FuelDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<FuelDetailsResponse> getFuelDetails(String branchId) async {
    return const FuelDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}

class SpyWorkshopRepository implements WorkshopRepository {
  int saveCount = 0;
  WorkshopBusinessDetailsModel? lastSavedPayload;
  bool shouldSucceed = true;

  @override
  Future<WorkshopDetailsResponse> saveWorkshopDetails(
      WorkshopBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const WorkshopDetailsResponse(
        success: false,
        message: 'Server validation error',
      );
    }
    return WorkshopDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<WorkshopDetailsResponse> getWorkshopDetails(String branchId) async {
    return const WorkshopDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}

class SpyTaxiRepository implements TaxiRepository {
  int saveCount = 0;
  TaxiBusinessDetailsModel? lastSavedPayload;
  bool shouldSucceed = true;

  @override
  Future<TaxiDetailsResponse> saveTaxiDetails(
      TaxiBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const TaxiDetailsResponse(
        success: false,
        message: 'Server validation error',
      );
    }
    return TaxiDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<TaxiDetailsResponse> getTaxiDetails(String branchId) async {
    return const TaxiDetailsResponse(
      success: false,
      message: 'Not implemented',
    );
  }
}

void main() {
  Widget buildTestApp({required ProviderContainer container}) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: const BusinessDetailsScreen(),
        routes: {
          AppRouter.servicesPhotos: (context) => const Scaffold(
                body: Text('SERVICES_PHOTOS_SCREEN'),
              ),
        },
      ),
    );
  }

  void setupValidFuelDetails(ProviderContainer container, String branchId) {
    final notifier = container.read(perServiceBusinessDetailsProvider.notifier);
    final current = notifier.getDetails(ServiceIdentifiers.fuel, 'Fuel Service',
        branchId: branchId);
    notifier.updateDetails(
      ServiceIdentifiers.fuel,
      current.copyWith(
        businessName: 'Speedy Fuel Station $branchId',
        ownerName: 'Fuel Owner John',
        address: '456 Fuel Road, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        availableFuelTypes: ['Petrol', 'Diesel'],
        amenities: ['Air Filling', 'Restroom'],
        stationHighlights: ['24/7 Service'],
        paymentMethods: ['Cash', 'UPI'],
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
      ),
      branchId: branchId,
    );
  }

  void setupValidWorkshopDetails(ProviderContainer container, String branchId) {
    final notifier = container.read(perServiceBusinessDetailsProvider.notifier);
    final current = notifier.getDetails(ServiceIdentifiers.workshop, 'Workshop',
        branchId: branchId);
    notifier.updateDetails(
      ServiceIdentifiers.workshop,
      current.copyWith(
        businessName: 'Speedy Workshop $branchId',
        ownerName: 'Workshop Owner Bob',
        address: '123 Workshop St, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        supportedVehicleTypes: ['Two Wheeler', 'Four Wheeler'],
        brands: ['Honda', 'Hyundai'],
        paymentMethods: ['Cash', 'UPI'],
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
      ),
      branchId: branchId,
    );
  }

  void setupValidTaxiDetails(ProviderContainer container, String branchId) {
    final notifier = container.read(perServiceBusinessDetailsProvider.notifier);
    final current = notifier.getDetails(
        ServiceIdentifiers.taxiService, 'Taxi Service',
        branchId: branchId);
    notifier.updateDetails(
      ServiceIdentifiers.taxiService,
      current.copyWith(
        businessName: 'City Cabs $branchId',
        ownerName: 'Taxi Owner Alice',
        address: '789 Taxi Lane, Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['9876543210'],
        whatsappNumbers: ['9876543210'],
        availableVehicleTypes: ['Sedan', 'SUV'],
        brands: ['Toyota', 'Maruti Suzuki'],
        paymentMethods: ['Cash', 'UPI'],
        yearsOfExperience: 5,
        taxiVehicles: [
          const TaxiVehicleItem(
            id: 'car_1',
            modelName: 'Toyota Innova',
            carNumber: 'KL-07-AB-1234',
            vehicleType: 'SUV',
            seatingCapacity: 7,
            color: 'White',
            isAvailable: true,
          ),
          const TaxiVehicleItem(
            id: 'car_2',
            modelName: 'Maruti Suzuki Dzire',
            carNumber: 'KL-07-CD-5678',
            vehicleType: 'Sedan',
            seatingCapacity: 4,
            color: 'Silver',
            isAvailable: true,
          ),
        ],
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
      ),
      branchId: branchId,
    );
  }

  void setupValidDoorstepDetails(ProviderContainer container, String branchId) {
    final notifier = container.read(perServiceBusinessDetailsProvider.notifier);
    final current = notifier.getDetails(
        ServiceIdentifiers.doorstepService, 'Doorstep Service',
        branchId: branchId);
    notifier.updateDetails(
      ServiceIdentifiers.doorstepService,
      current.copyWith(
        businessName: 'GAYAA GATA Doorstep Services',
        ownerName: 'John Davis',
        address: '123, MG Road, Kochi, Kerala - 682016',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['7559811652'],
        whatsappNumbers: ['7559811652'],
        serviceArea: '10km',
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brands: ['Maruti Suzuki', 'Hyundai'],
        about: 'Reliable doorstep vehicle servicing and maintenance.',
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        email: 'example123@gmail.com',
      ),
      branchId: branchId,
    );
  }

  void setupValidTowingDetails(ProviderContainer container, String branchId) {
    final notifier = container.read(perServiceBusinessDetailsProvider.notifier);
    final current = notifier.getDetails(
        ServiceIdentifiers.towing, 'Towing Service',
        branchId: branchId);
    notifier.updateDetails(
      ServiceIdentifiers.towing,
      current.copyWith(
        businessName: 'Kerala Towing Services',
        ownerName: 'John Davis',
        address: '123, MG Road, Kochi, Kerala - 682016',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumbers: ['7559811652'],
        whatsappNumbers: ['7559811652'],
        serviceArea: '10km',
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
        email: 'example123@gmail.com',
        isLicensed: true,
        isInsured: true,
        has24x7LiveSupport: true,
        noHiddenCharges: true,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
      ),
      branchId: branchId,
    );
  }

  group('Service-Specific Submission Dispatch Tests', () {
    testWidgets(
        '1. Selecting Fuel only and tapping Continue calls Fuel repo and NEVER Workshop repo',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.fuel}),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '456 Fuel Road, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {ServiceIdentifiers.fuel},
            ),
          );
      setupValidFuelDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify Fuel repository was called exactly once with valid payload
      expect(spyFuel.saveCount, equals(1));
      expect(spyFuel.lastSavedPayload?.businessName,
          equals('Speedy Fuel Station ${branch1.id}'));
      expect(spyFuel.lastSavedPayload?.ownerName, equals('Fuel Owner John'));
      expect(spyFuel.lastSavedPayload?.fuelTypes, contains('Petrol'));

      // Verify Workshop repository was NEVER called
      expect(spyWorkshop.saveCount, equals(0));
      expect(spyWorkshop.lastSavedPayload, isNull);

      // Advanced to services photos
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        '2. Selecting Workshop only and tapping Continue calls Workshop repo and not Fuel repo',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.workshop}),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123 Workshop St, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
            ),
          );
      setupValidWorkshopDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify Workshop repository was called once
      expect(spyWorkshop.saveCount, equals(1));
      expect(spyWorkshop.lastSavedPayload?.businessName,
          equals('Speedy Workshop ${branch1.id}'));
      expect(spyWorkshop.lastSavedPayload?.ownerName,
          equals('Workshop Owner Bob'));

      // Verify Fuel repository was NEVER called
      expect(spyFuel.saveCount, equals(0));
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets('3. Taxi dispatch uses Taxi repository when Taxi is selected',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();
      final spyTaxi = SpyTaxiRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.taxiService}),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
          taxiRepositoryProvider.overrideWithValue(spyTaxi),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '789 Taxi Lane, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {ServiceIdentifiers.taxiService},
            ),
          );
      setupValidTaxiDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyTaxi.saveCount, equals(1));
      expect(spyTaxi.lastSavedPayload?.businessName,
          equals('City Cabs ${branch1.id}'));
      expect(spyTaxi.lastSavedPayload?.ownerName, equals('Taxi Owner Alice'));
      expect(spyWorkshop.saveCount, equals(0));
      expect(spyFuel.saveCount, equals(0));
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets('4. Multiple services dispatch to each repository in sequence',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
              (ref) => {ServiceIdentifiers.fuel, ServiceIdentifiers.workshop}),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: 'Central Complex, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {
                ServiceIdentifiers.fuel,
                ServiceIdentifiers.workshop
              },
            ),
          );
      setupValidFuelDetails(container, branch1.id);
      setupValidWorkshopDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      // First continue should submit Fuel and advance to Workshop
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyFuel.saveCount, equals(1));
      expect(spyWorkshop.saveCount, equals(0));
      // Should now be on Workshop service tab
      expect(container.read(activeServiceTabProvider),
          equals(ServiceIdentifiers.workshop));

      // Second continue should submit Workshop and complete
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyFuel.saveCount, equals(1));
      expect(spyWorkshop.saveCount, equals(1));
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        '5. Failed API submission prevents advancement and does not call next service',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyFuel = SpyFuelRepository()..shouldSucceed = false; // Fuel fails
      final spyWorkshop = SpyWorkshopRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
              (ref) => {ServiceIdentifiers.fuel, ServiceIdentifiers.workshop}),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: 'Central Complex, Kochi',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {
                ServiceIdentifiers.fuel,
                ServiceIdentifiers.workshop
              },
            ),
          );
      setupValidFuelDetails(container, branch1.id);
      setupValidWorkshopDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyFuel.saveCount, equals(1));
      expect(spyWorkshop.saveCount, equals(0));
      // Remains on Fuel service tab
      expect(container.read(activeServiceTabProvider),
          equals(ServiceIdentifiers.fuel));
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);
    });

    testWidgets(
        '8. Selecting Doorstep Service only and tapping Continue calls Doorstep repo and NEVER Workshop or Fuel or Taxi',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyDoorstep = SpyDoorstepRepository();
      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();
      final spyTaxi = SpyTaxiRepository();

      final container = ProviderContainer(
        overrides: [
          doorstepRepositoryProvider.overrideWithValue(spyDoorstep),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
          taxiRepositoryProvider.overrideWithValue(spyTaxi),
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.doorstepService}),
          activeServiceTabProvider
              .overrideWith((ref) => ServiceIdentifiers.doorstepService),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123, MG Road, Kochi, Kerala - 682016',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {ServiceIdentifiers.doorstepService},
            ),
          );
      setupValidDoorstepDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyDoorstep.saveCount, equals(1));
      expect(spyWorkshop.saveCount, equals(0));
      expect(spyFuel.saveCount, equals(0));
      expect(spyTaxi.saveCount, equals(0));

      final payload = spyDoorstep.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals(branch1.id));
      expect(payload.businessName, equals('GAYAA GATA Doorstep Services'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.vehiclesSupported,
          equals(['Four Wheeler / Car', 'Two Wheeler / Bike']));
      expect(payload.brandsSupported, equals(['Maruti Suzuki', 'Hyundai']));
      expect(payload.workingHours,
          equals({'open': '09:00 AM', 'close': '09:00 PM'}));
    });

    testWidgets(
        '9. Selecting Towing Service only and tapping Continue calls Towing repo and NEVER Workshop, Fuel, Taxi, or Doorstep',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spyTowing = SpyTowingRepository();
      final spyDoorstep = SpyDoorstepRepository();
      final spyFuel = SpyFuelRepository();
      final spyWorkshop = SpyWorkshopRepository();
      final spyTaxi = SpyTaxiRepository();

      final container = ProviderContainer(
        overrides: [
          towingRepositoryProvider.overrideWithValue(spyTowing),
          doorstepRepositoryProvider.overrideWithValue(spyDoorstep),
          fuelRepositoryProvider.overrideWithValue(spyFuel),
          workshopRepositoryProvider.overrideWithValue(spyWorkshop),
          taxiRepositoryProvider.overrideWithValue(spyTaxi),
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.towing}),
          activeServiceTabProvider
              .overrideWith((ref) => ServiceIdentifiers.towing),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              address: '123, MG Road, Kochi, Kerala - 682016',
              latitude: 9.9312,
              longitude: 76.2673,
              enabledServiceCategoryIds: {ServiceIdentifiers.towing},
            ),
          );
      setupValidTowingDetails(container, branch1.id);

      await tester.pumpWidget(buildTestApp(container: container));
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(spyTowing.saveCount, equals(1));
      expect(spyWorkshop.saveCount, equals(0));
      expect(spyFuel.saveCount, equals(0));
      expect(spyTaxi.saveCount, equals(0));
      expect(spyDoorstep.saveCount, equals(0));

      final payload = spyTowing.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals(branch1.id));
      expect(payload.businessName, equals('Kerala Towing Services'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.name, equals(branch1.name));
      expect(payload.address, equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.workingHours,
          equals({'open': '06:00 AM', 'close': '10:00 PM'}));
      expect(payload.validCommercialTowingLicense, isTrue);
      expect(payload.fullyInsuredTransitService, isTrue);
      expect(payload.liveSupport24x7, isTrue);
      expect(payload.noHiddenChargesGuarantee, isTrue);
      expect(payload.paymentMethods, equals(['Cash', 'UPI', 'Cards']));
    });
  });
}
