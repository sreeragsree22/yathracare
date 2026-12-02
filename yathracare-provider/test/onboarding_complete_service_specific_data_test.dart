import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';

void main() {
  group('Service-Specific Data Mapping Tests', () {
    test('Accessories category parses exact backend fields from service_data and root', () {
      final json = {
        'id': 3,
        'provider_id': 30,
        'branch_id': 'branch_1792757021_504',
        'category_id': 'accessories',
        'business_name': 'Super Auto Accessories',
        'owner_name': 'John Doe',
        'email': 'john@accessories.com',
        'address': 'Kochi, Kerala',
        'working_days': ['Monday', 'Tuesday', 'Wednesday'],
        'working_hours': '09:00 AM - 08:00 PM',
        'contact_number': '9876543210',
        'whatsapp_number': '9876543210',
        'customers_served': 120,
        'service_data': {
          'service_radius': '25 km',
          'vehicles_supported': ['Car', 'Bike', 'Heavy Vehicle'],
          'brands_supported': ['Maruti Suzuki', 'Hyundai', 'Honda'],
          'about': 'Premium accessories fitment center',
          'years_of_experience': 7,
          'supported_languages': ['English', 'Malayalam', 'Hindi'],
          'payment_methods': ['UPI', 'Credit Card', 'Cash'],
        },
      };

      final model = OnboardingBusinessDetailModel.fromJson('branch_1792757021_504:accessories', json);
      expect(model.branchId, 'branch_1792757021_504');
      expect(model.categoryId, 'accessories');
      expect(model.serviceData['service_radius'], '25 km');
      expect(model.serviceData['vehicles_supported'], ['Car', 'Bike', 'Heavy Vehicle']);
      expect(model.serviceData['brands_supported'], ['Maruti Suzuki', 'Hyundai', 'Honda']);
      expect(model.serviceData['about'], 'Premium accessories fitment center');
      expect(model.serviceData['years_of_experience'], 7);

      final serviceDetails = model.toServiceBusinessDetailsModel();
      expect(serviceDetails.rawServiceData['service_radius'], '25 km');
      expect(serviceDetails.supportedVehicleTypes, ['Car', 'Bike', 'Heavy Vehicle']);
      expect(serviceDetails.brands, ['Maruti Suzuki', 'Hyundai', 'Honda']);
      expect(serviceDetails.about, 'Premium accessories fitment center');
      expect(serviceDetails.yearsOfExperience, 7);
      expect(serviceDetails.customersServed, 120);
      expect(serviceDetails.languages, ['English', 'Malayalam', 'Hindi']);
      expect(serviceDetails.paymentMethods, ['UPI', 'Credit Card', 'Cash']);
    });

    test('EV Charging and Parking categories parse slots and amenities', () {
      final evJson = {
        'category_id': 'ev_charging',
        'branch_id': 'b1',
        'business_name': 'Green Charge Hub',
        'service_data': {
          'available_ev_slots': 4,
          'total_ev_slots': 8,
          'station_highlights': ['Ultra Fast DC', 'Solar Powered'],
          'station_amenities': ['Cafeteria', 'WiFi', 'Restroom'],
        },
      };

      final evModel = OnboardingBusinessDetailModel.fromJson('b1:ev_charging', evJson).toServiceBusinessDetailsModel();
      expect(evModel.availableEvSlots, 4);
      expect(evModel.totalEvSlots, 8);
      expect(evModel.stationHighlights, ['Ultra Fast DC', 'Solar Powered']);
      expect(evModel.amenities, ['Cafeteria', 'WiFi', 'Restroom']);

      final parkingJson = {
        'category_id': 'parking',
        'branch_id': 'b1',
        'business_name': 'SafePark Central',
        'service_data': {
          'total_parking_slots': 50,
          'amenities': ['CCTV', 'Covered Roof', '24x7 Guard'],
        },
      };

      final parkModel = OnboardingBusinessDetailModel.fromJson('b1:parking', parkingJson).toServiceBusinessDetailsModel();
      expect(parkModel.totalSlots, 50);
      expect(parkModel.amenities, ['CCTV', 'Covered Roof', '24x7 Guard']);
    });

    test('Rental service parses nested car_rental and bike_rental structures', () {
      final rentalJson = {
        'category_id': 'rental',
        'branch_id': 'b1',
        'service_data': {
          'car_rental': {
            'available_car_types': ['SUV', 'Sedan', 'Hatchback'],
            'why_choose_us': ['Zero Deposit', 'Unlimited KM'],
            'vehicle_home_delivery_available': true,
          },
          'bike_rental': {
            'available_bike_types': ['Cruiser', 'Scooter'],
            'why_choose_us': ['Free Helmets', 'Clean Bikes'],
            'vehicle_home_delivery_available': false,
          },
        },
      };

      final rentalModel = OnboardingBusinessDetailModel.fromJson('b1:rental', rentalJson).toServiceBusinessDetailsModel();
      expect(rentalModel.availableCarTypes, ['SUV', 'Sedan', 'Hatchback']);
      expect(rentalModel.carWhyChoose, ['Zero Deposit', 'Unlimited KM']);
      expect(rentalModel.carDeliveryAvailable, true);
      expect(rentalModel.availableBikeTypes, ['Cruiser', 'Scooter']);
      expect(rentalModel.bikeWhyChoose, ['Free Helmets', 'Clean Bikes']);
      expect(rentalModel.bikeDeliveryAvailable, false);
    });

    test('Towing and Vehicle Scrap parse capability indicators', () {
      final towingJson = {
        'category_id': 'towing',
        'branch_id': 'b1',
        'service_data': {
          'is_licensed': true,
          'is_insured': true,
          'has_24x7_live_support': true,
          'no_hidden_charges': true,
        },
      };

      final towingModel = OnboardingBusinessDetailModel.fromJson('b1:towing', towingJson).toServiceBusinessDetailsModel();
      expect(towingModel.isLicensed, true);
      expect(towingModel.isInsured, true);
      expect(towingModel.has24x7LiveSupport, true);
      expect(towingModel.noHiddenCharges, true);

      final scrapJson = {
        'category_id': 'vehicle_scrap',
        'branch_id': 'b1',
        'service_data': {
          'is_scrap_yard_registered': true,
          'has_expert_evaluators': true,
          'provides_free_pickup': true,
        },
      };

      final scrapModel = OnboardingBusinessDetailModel.fromJson('b1:vehicle_scrap', scrapJson).toServiceBusinessDetailsModel();
      expect(scrapModel.isRegistered, true);
      expect(scrapModel.hasExpertStaff, true);
      expect(scrapModel.isPickupAvailable, true);
    });

    test('Tyre repair and Fuel services parse specific lists and booleans', () {
      final tyreJson = {
        'category_id': 'tyre_repair',
        'branch_id': 'b1',
        'service_data': {
          'supported_tyre_brands': ['MRF', 'Apollo', 'Michelin'],
          'jobs_completed': 350,
        },
      };

      final tyreModel = OnboardingBusinessDetailModel.fromJson('b1:tyre_repair', tyreJson).toServiceBusinessDetailsModel();
      expect(tyreModel.supportedTyreBrands, ['MRF', 'Apollo', 'Michelin']);
      expect(tyreModel.jobsCompleted, 350);

      final fuelJson = {
        'category_id': 'fuel',
        'branch_id': 'b1',
        'service_data': {
          'available_fuel_types': ['Petrol', 'Diesel', 'CNG'],
          'pre_order_fuel_available': true,
        },
      };

      final fuelModel = OnboardingBusinessDetailModel.fromJson('b1:fuel', fuelJson).toServiceBusinessDetailsModel();
      expect(fuelModel.availableFuelTypes, ['Petrol', 'Diesel', 'CNG']);
      expect(fuelModel.reorderFuelAvailable, true);
    });

    test('Multi-branch resolution: branch A never accesses branch B category details', () {
      final detailsMap = <String, OnboardingBusinessDetailModel>{
        'branch_100:workshop': OnboardingBusinessDetailModel.fromJson('branch_100:workshop', {
          'branch_id': 'branch_100',
          'category_id': 'workshop',
          'business_name': 'Branch 100 Workshop',
          'service_data': {'service_radius': '10 km'},
        }),
        'branch_200:workshop': OnboardingBusinessDetailModel.fromJson('branch_200:workshop', {
          'branch_id': 'branch_200',
          'category_id': 'workshop',
          'business_name': 'Branch 200 Workshop',
          'service_data': {'service_radius': '50 km'},
        }),
        'accessories': OnboardingBusinessDetailModel.fromJson('accessories', {
          'branch_id': 'branch_100',
          'category_id': 'accessories',
          'business_name': 'Branch 100 Accessories',
        }),
      };

      // Query branch 100 workshop via ProviderProfileScreen and Model resolver
      final b100Workshop = OnboardingBusinessDetailModel.resolveBranchBusinessDetail(
        businessDetails: detailsMap,
        branchId: 'branch_100',
        categoryId: 'workshop',
      );
      expect(b100Workshop, isNotNull);
      expect(b100Workshop!.businessName, 'Branch 100 Workshop');
      expect(b100Workshop.serviceData['service_radius'], '10 km');

      // Query branch 200 workshop
      final b200Workshop = ProviderProfileScreen.resolveBranchBusinessDetail(
        businessDetails: detailsMap,
        branchId: 'branch_200',
        categoryId: 'workshop',
      );
      expect(b200Workshop, isNotNull);
      expect(b200Workshop!.businessName, 'Branch 200 Workshop');
      expect(b200Workshop.serviceData['service_radius'], '50 km');

      // Query branch 200 accessories - must be NULL because accessories belongs to branch 100
      final b200Acc = ProviderProfileScreen.resolveBranchBusinessDetail(
        businessDetails: detailsMap,
        branchId: 'branch_200',
        categoryId: 'accessories',
      );
      expect(b200Acc, isNull);
    });

    test('Absence of service data fields does NOT invent dummy defaults', () {
      final minimalJson = {
        'category_id': 'accessories',
        'branch_id': 'b1',
        'business_name': 'Minimal Acc',
        'service_data': <String, dynamic>{},
      };

      final model = OnboardingBusinessDetailModel.fromJson('b1:accessories', minimalJson).toServiceBusinessDetailsModel();
      expect(model.supportedVehicleTypes, isEmpty);
      expect(model.brands, isEmpty);
      expect(model.about, isEmpty);
      expect(model.yearsOfExperience, isNull);
      expect(model.totalSlots, isNull);
      expect(model.availableEvSlots, isNull);
      expect(model.availableFuelTypes, isEmpty);
    });
  });
}
