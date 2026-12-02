import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';

void main() {
  final repo = ApiServiceDetailsRepository();

  const testBranch = BranchModel(
    id: 'branch_1',
    name: 'Kochi Main Hub',
    address: '456 Marine Drive, Kochi',
    landmark: 'Near High Court',
    contactNumber: '+919876543210',
    workingDays: 'Mon - Sat',
    workingHours: '08:00 AM - 08:00 PM',
    isPrimary: true,
  );

  group('All 17 Categories Data Mapping & Zero Fake Defaults Verification', () {
    test('1. Workshop: maps specific fields & universal fields correctly', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_ws',
        categoryId: ServiceIdentifiers.workshop,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.workshop,
          categoryTitle: 'Workshop',
          businessName: 'Speedy Motors',
          ownerName: 'Arun Kumar',
          email: 'arun@speedymotors.com',
          contactNumbers: ['+919876543210'],
          whatsappNumbers: ['+919876543210'],
          workingDays: 'Mon - Sat',
          workingHours: '09:00 AM - 07:00 PM',
          serviceArea: '15 km',
          yearsOfExperience: 12,
          customersServed: 450,
          paymentMethods: ['Cash', 'UPI', 'Cards'],
          supportedVehicleTypes: ['Car', 'SUV', 'Hatchback'],
          brands: ['Toyota', 'Honda', 'Hyundai'],
          servicesOffered: ['Engine Diagnostics', 'Brake Service'],
        ),
      );

      expect(details.categoryId, equals(ServiceIdentifiers.workshop));
      expect(details.serviceName, equals('Speedy Motors'));
      expect(details.yearsOfExperience, equals(12));
      expect(details.customersServed, equals(450));
      expect(details.paymentMethods, equals(['Cash', 'UPI', 'Cards']));
      expect(details.supportedVehicles, equals(['Car', 'SUV', 'Hatchback']));
      expect(details.brands.map((b) => b.name).toList(), equals(['Toyota', 'Honda', 'Hyundai']));
      expect(details.servicesOffered.map((s) => s.title).toList(), equals(['Engine Diagnostics', 'Brake Service']));
      expect(details.categorySpecificFields['service_radius'], equals('15 km'));
      expect(details.categorySpecificFields['business_name'], equals('Speedy Motors'));
      expect(details.categorySpecificFields['owner_name'], equals('Arun Kumar'));
      expect(details.categorySpecificFields['email'], equals('arun@speedymotors.com'));
      expect(details.rating, equals(0.0)); // No fake 4.8
      expect(details.reviewsCount, equals(0)); // No fake 32
    });

    test('2. Fuel: maps fuel_types, station_amenities, highlights, pre_order', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_fuel',
        categoryId: ServiceIdentifiers.fuel,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.fuel,
          categoryTitle: 'Fuel Station',
          businessName: 'Green Fuels Station',
          availableFuelTypes: ['Petrol', 'Diesel', 'CNG'],
          amenities: ['Air / Water', 'Restrooms', 'ATM'],
          stationHighlights: ['24x7 Open', 'Fast Queue'],
          reorderFuelAvailable: true,
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['fuel_types'], equals(['Petrol', 'Diesel', 'CNG']));
      expect(fields['station_amenities'], equals(['Air / Water', 'Restrooms', 'ATM']));
      expect(fields['station_highlights'], equals(['24x7 Open', 'Fast Queue']));
      expect(fields['pre_order_fuel_available'], isTrue);
      expect(fields['business_name'], equals('Green Fuels Station'));
    });

    test('3. Taxi Service: maps fleet details, vehicle types, payment methods', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_taxi',
        categoryId: ServiceIdentifiers.taxiService,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.taxiService,
          categoryTitle: 'Taxi Service',
          businessName: 'City Cabs Express',
          availableVehicleTypes: ['Sedan', 'SUV'],
          paymentMethods: ['Cash', 'UPI'],
          taxiVehicles: [
            TaxiVehicleItem(
              id: 'tx_1',
              modelName: 'Toyota Innova Crysta',
              carNumber: 'KL-07-CD-1234',
              vehicleType: 'SUV',
              seatingCapacity: 7,
            ),
          ],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['vehicle_types'], equals(['Sedan', 'SUV']));
      expect(fields['payment_methods'], equals(['Cash', 'UPI']));
      expect(fields['taxi_fleet_details'], isA<List>());
      final fleet = fields['taxi_fleet_details'] as List;
      expect(fleet.first['model_name'], equals('Toyota Innova Crysta'));
      expect(fleet.first['registration_number'], equals('KL-07-CD-1234'));
      expect(fleet.first['seating_capacity'], equals(7));
    });

    test('4. Doorstep Service: maps supported vehicles, brands, experience', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_doorstep',
        categoryId: ServiceIdentifiers.doorstepService,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.doorstepService,
          categoryTitle: 'Doorstep Service',
          businessName: 'Doorstep Auto Care',
          supportedVehicleTypes: ['Bike', 'Scooter'],
          brands: ['Honda', 'Yamaha'],
          yearsOfExperience: 5,
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['vehicles_supported'], equals(['Bike', 'Scooter']));
      expect(fields['brands_supported'], equals(['Honda', 'Yamaha']));
      expect(fields['years_of_experience'], equals(5));
      expect(details.supportedVehicles, equals(['Bike', 'Scooter']));
    });

    test('5. Towing: maps all 4 guarantees & transit features', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_tow',
        categoryId: ServiceIdentifiers.towing,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.towing,
          categoryTitle: 'Towing Service',
          businessName: 'Highway Rescue',
          isLicensed: true,
          isInsured: true,
          has24x7LiveSupport: true,
          noHiddenCharges: true,
          paymentMethods: ['UPI', 'Cash'],
          supportedVehicleTypes: ['Car', 'SUV', 'Truck'],
          yearsOfExperience: 8,
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['valid_commercial_towing_license'], isTrue);
      expect(fields['fully_insured_transit_service'], isTrue);
      expect(fields['live_support_24x7'], isTrue);
      expect(fields['no_hidden_charges_guarantee'], isTrue);
      expect(fields['payment_methods'], equals(['UPI', 'Cash']));
      expect(fields['vehicles_supported'], equals(['Car', 'SUV', 'Truck']));
      expect(fields['years_of_experience'], equals(8));
    });

    test('6. Service Station: maps service_radius, brands, vehicles', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_ss',
        categoryId: ServiceIdentifiers.serviceStation,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.serviceStation,
          categoryTitle: 'Service Station',
          businessName: 'Express Service Station',
          serviceArea: '20 km',
          brands: ['Maruti', 'Tata'],
          supportedVehicleTypes: ['Car', 'Van'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['service_radius'], equals('20 km'));
      expect(fields['brands_supported'], equals(['Maruti', 'Tata']));
      expect(fields['vehicles_supported'], equals(['Car', 'Van']));
    });

    test('7. EV Charging: maps total & available slots, amenities, highlights', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_ev',
        categoryId: ServiceIdentifiers.evCharging,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.evCharging,
          categoryTitle: 'EV Charging',
          businessName: 'VoltCharge Hub',
          totalEvSlots: 8,
          availableEvSlots: 3,
          amenities: ['Cafeteria', 'Wi-Fi', 'Restroom'],
          stationHighlights: ['CCS2 Fast Charger', '150kW Ultra Fast'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['total_ev_slots'], equals(8));
      expect(fields['available_ev_slots'], equals(3));
      expect(fields['station_amenities'], equals(['Cafeteria', 'Wi-Fi', 'Restroom']));
      expect(fields['station_highlights'], equals(['CCS2 Fast Charger', '150kW Ultra Fast']));
    });

    test('8. Vehicle Detailing: maps brands, vehicles, languages, experience', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_detailing',
        categoryId: ServiceIdentifiers.vehicleDetailing,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.vehicleDetailing,
          categoryTitle: 'Vehicle Detailing',
          businessName: 'Gloss Pro Detailing',
          brands: ['3M', 'Meguiars'],
          supportedVehicleTypes: ['Luxury Car', 'SUV'],
          languages: ['English', 'Malayalam'],
          yearsOfExperience: 6,
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['brands_supported'], equals(['3M', 'Meguiars']));
      expect(fields['vehicles_supported'], equals(['Luxury Car', 'SUV']));
      expect(fields['languages_known'], equals(['English', 'Malayalam']));
      expect(fields['years_of_experience'], equals(6));
    });

    test('9. Pollution Check: maps experience & languages', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_pc',
        categoryId: ServiceIdentifiers.pollutionCheck,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.pollutionCheck,
          categoryTitle: 'Pollution Check',
          businessName: 'Govt Authorized Smoke Testing',
          yearsOfExperience: 9,
          languages: ['English', 'Malayalam', 'Hindi'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['years_of_experience'], equals(9));
      expect(fields['languages_known'], equals(['English', 'Malayalam', 'Hindi']));
    });

    test('10. Marketplace: maps popular vehicles, available vehicle types, why choose', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_mp',
        categoryId: ServiceIdentifiers.marketplace,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.marketplace,
          categoryTitle: 'Market Place',
          businessName: 'Kochi Auto Marketplace',
          availableVehicleTypes: ['Hatchback', 'Sedan', 'SUV'],
          whyChoose: ['Verified History', '7-Day Return Guarantee'],
          deliveryAvailable: true,
          brands: ['Hyundai', 'Kia'],
          languages: ['English', 'Malayalam'],
          popularVehicles: [
            MarketplacePopularVehicleItem(
              id: 'pv_1',
              name: 'Hyundai Creta 2022',
              category: 'SUV',
              fuelType: 'Diesel',
              imagePath: 'assets/images/car1.png',
            ),
          ],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['popular_vehicles'], isA<List>());
      final pList = fields['popular_vehicles'] as List;
      expect(pList.first['model_name'], equals('Hyundai Creta 2022'));
      expect(fields['available_vehicle_types'], equals(['Hatchback', 'Sedan', 'SUV']));
      expect(fields['why_choose_us'], equals(['Verified History', '7-Day Return Guarantee']));
      expect(fields['vehicle_home_delivery_available'], isTrue);
      expect(fields['brands_supported'], equals(['Hyundai', 'Kia']));
    });

    test('11. Vehicle Scrap: maps government registration, license, staff, pickup', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_scrap',
        categoryId: ServiceIdentifiers.vehicleScrap,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.vehicleScrap,
          categoryTitle: 'Vehicle Scrap',
          businessName: 'Green Scrap Facility',
          isRegistered: true,
          isLicensed: true,
          hasExpertStaff: true,
          has24x7LiveSupport: true,
          noHiddenCharges: true,
          isPickupAvailable: true,
          paymentMethods: ['Bank Transfer', 'UPI'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['government_registered_facility'], isTrue);
      expect(fields['license_verified'], isTrue);
      expect(fields['expert_staff_and_technicians'], isTrue);
      expect(fields['live_support_24x7'], isTrue);
      expect(fields['no_hidden_charges_guarantee'], isTrue);
      expect(fields['free_pickup_service'], isTrue);
      expect(fields['payment_methods'], equals(['Bank Transfer', 'UPI']));
    });

    test('12. Ambulance: preserves full 5-section fields and 24x7 availability', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_amb',
        categoryId: ServiceIdentifiers.ambulance,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.ambulance,
          categoryTitle: 'Ambulance',
          businessName: 'Kerala EMS 24/7',
          ownerName: 'Dr. Joseph',
          email: 'ems@keralahealth.org',
          contactNumbers: ['+919999000111'],
          whatsappNumbers: ['+919999000222'],
          is24x7Available: true,
          serviceRadius: '35 km',
          ambulanceTypes: ['ICU Ventilator', 'Basic Life Support'],
          servicesOffered: ['Emergency Transport', 'Oxygen Support'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['ambulance_types'], equals(['ICU Ventilator', 'Basic Life Support']));
      expect(fields['services_offered'], equals(['Emergency Transport', 'Oxygen Support']));
      expect(fields['is_24x7_available'], isTrue);
      expect(fields['service_radius'], equals('35 km'));
      expect(fields['business_name'], equals('Kerala EMS 24/7'));
      expect(fields['owner_name'], equals('Dr. Joseph'));
      expect(fields['email'], equals('ems@keralahealth.org'));
      expect(fields['contact_numbers'], equals(['+919999000111']));
      expect(fields['whatsapp_numbers'], equals(['+919999000222']));
    });

    test('13. Rental: maps car_rental and bike_rental with popular models', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_rent',
        categoryId: ServiceIdentifiers.rental,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.rental,
          categoryTitle: 'Rental',
          businessName: 'DriveGo Rentals',
          availableCarTypes: ['Sedan', 'SUV'],
          carWhyChoose: ['Zero Deposit', 'Unlimited KM'],
          carDeliveryAvailable: true,
          availableBikeTypes: ['Cruiser', 'Scooter'],
          bikeWhyChoose: ['Free Helmet', 'Sanitized'],
          bikeDeliveryAvailable: false,
          popularCars: [
            RentalVehicleItem(
              id: 'rc_1',
              name: 'Mahindra Thar',
              vehicleType: 'Car',
              category: 'SUV',
              fuelType: 'Diesel',
              pricePerDay: 3500.0,
            ),
          ],
          popularBikes: [
            RentalVehicleItem(
              id: 'rb_1',
              name: 'Royal Enfield Classic 350',
              vehicleType: 'Bike',
              category: 'Cruiser',
              fuelType: 'Petrol',
              pricePerDay: 1200.0,
            ),
          ],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['car_rental'], isA<Map>());
      expect(fields['bike_rental'], isA<Map>());
      final car = fields['car_rental'] as Map;
      expect(car['available_car_types'], equals(['Sedan', 'SUV']));
      expect(car['why_choose_us'], equals(['Zero Deposit', 'Unlimited KM']));
      expect(car['vehicle_home_delivery_available'], isTrue);
      final pCars = car['popular_rental_cars'] as List;
      expect(pCars.first['model_name'], equals('Mahindra Thar'));
      expect(pCars.first['price_per_day'], equals(3500.0));

      final bike = fields['bike_rental'] as Map;
      expect(bike['available_bike_types'], equals(['Cruiser', 'Scooter']));
      final pBikes = bike['popular_rental_bikes'] as List;
      expect(pBikes.first['model_name'], equals('Royal Enfield Classic 350'));
    });

    test('14. Tyre Repair: maps tyre brands, jobs completed, experience', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_tyre',
        categoryId: ServiceIdentifiers.tyreRepair,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.tyreRepair,
          categoryTitle: 'Tyre Repair',
          businessName: 'MRF Tyre Care Point',
          supportedTyreBrands: ['MRF', 'Apollo', 'Michelin'],
          jobsCompleted: 1200,
          yearsOfExperience: 10,
          languages: ['Malayalam', 'Tamil'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['supported_tyre_brands'], equals(['MRF', 'Apollo', 'Michelin']));
      expect(fields['jobs_completed'], equals(1200));
      expect(fields['years_of_experience'], equals(10));
      expect(fields['languages_known'], equals(['Malayalam', 'Tamil']));
      // Tyre brands are in details.brands as brand items
      expect(details.brands.map((b) => b.name).toList(), equals(['MRF', 'Apollo', 'Michelin']));
    });

    test('15. Vehicle Care: strict isolation from Vehicle Detailing', () async {
      final careDetails = await repo.getServiceDetails(
        serviceId: 'srv_care',
        categoryId: ServiceIdentifiers.vehicleCare,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.vehicleCare,
          categoryTitle: 'Vehicle Care',
          businessName: 'Daily Vehicle Care Express',
          brands: ['Castrol', 'Mobil'],
          supportedVehicleTypes: ['Bike', 'Car'],
          yearsOfExperience: 4,
          languages: ['Malayalam', 'English'],
        ),
      );

      final detailingDetails = await repo.getServiceDetails(
        serviceId: 'srv_det',
        categoryId: ServiceIdentifiers.vehicleDetailing,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.vehicleDetailing,
          categoryTitle: 'Vehicle Detailing',
          businessName: 'Ceramic Pro Detailing Studio',
          brands: ['Ceramic Pro', 'Gtechniq'],
          supportedVehicleTypes: ['Luxury Car'],
          yearsOfExperience: 7,
          languages: ['English'],
        ),
      );

      // Verify complete isolation
      expect(careDetails.categoryId, equals(ServiceIdentifiers.vehicleCare));
      expect(detailingDetails.categoryId, equals(ServiceIdentifiers.vehicleDetailing));
      expect(careDetails.serviceName, equals('Daily Vehicle Care Express'));
      expect(detailingDetails.serviceName, equals('Ceramic Pro Detailing Studio'));
      expect(careDetails.categorySpecificFields['brands_supported'], equals(['Castrol', 'Mobil']));
      expect(detailingDetails.categorySpecificFields['brands_supported'], equals(['Ceramic Pro', 'Gtechniq']));
    });

    test('16. Parking: maps total & available slots, station amenities, highlights', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_park',
        categoryId: ServiceIdentifiers.parking,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.parking,
          categoryTitle: 'Parking Hub',
          businessName: 'Metro Safe Parking',
          totalSlots: 100,
          availableSlots: 45,
          amenities: ['CCTV', 'Covered Parking', 'Security Guard'],
          stationHighlights: ['Multi-level', 'Valet Available'],
          supportedVehicleTypes: ['Car', 'Bike'],
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['total_parking_slots'], equals(100));
      expect(fields['available_parking_slots'], equals(45));
      expect(fields['amenities'], equals(['CCTV', 'Covered Parking', 'Security Guard']));
      expect(fields['station_highlights'], equals(['Multi-level', 'Valet Available']));
      expect(fields['vehicles_supported'], equals(['Car', 'Bike']));
    });

    test('17. Accessories: maps service_radius, brands, vehicles, experience', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_acc',
        categoryId: ServiceIdentifiers.accessories,
        branchId: testBranch.id,
        branch: testBranch,
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.accessories,
          categoryTitle: 'Accessories Store',
          businessName: 'Car Decor & Accessories',
          serviceArea: '10 km',
          brands: ['Pioneer', 'Sony', 'JBL'],
          supportedVehicleTypes: ['Car', 'SUV'],
          yearsOfExperience: 5,
        ),
      );

      final fields = details.categorySpecificFields;
      expect(fields['service_radius'], equals('10 km'));
      expect(fields['brands_supported'], equals(['Pioneer', 'Sony', 'JBL']));
      expect(fields['vehicles_supported'], equals(['Car', 'SUV']));
      expect(fields['years_of_experience'], equals(5));
    });

    test('Zero fake defaults: empty model does not produce John Davis or fabricated data', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_empty',
        categoryId: ServiceIdentifiers.workshop,
        branchId: 'b_empty',
        onboardingDetails: const ServiceBusinessDetailsModel(
          categoryId: ServiceIdentifiers.workshop,
          categoryTitle: 'Workshop',
        ),
      );

      // Model fields must not have fabricated defaults
      expect(details.rating, equals(0.0));
      expect(details.reviewsCount, equals(0));
      expect(details.description, isEmpty);
      expect(details.locationText, isEmpty);
      expect(details.statusText, isEmpty);
      expect(details.categorySpecificFields.containsKey('owner_name'), isFalse);
      expect(details.categorySpecificFields.containsKey('email'), isFalse);
      expect(details.categorySpecificFields.containsKey('address'), isFalse);
    });

    test('Price mapping: preserves price from serviceItem', () async {
      final details = await repo.getServiceDetails(
        serviceId: 'srv_priced',
        categoryId: ServiceIdentifiers.workshop,
        branchId: testBranch.id,
        serviceItem: const ServiceItemModel(
          id: 'srv_priced',
          name: 'Custom Workshop',
          category: 'Workshop',
          location: 'Kochi',
          price: 999.0,
          servicesOffered: ['Oil Change'],
        ),
      );

      expect(details.price, equals(999.0));
      expect(details.servicesOffered.first.price, equals(999.0));
    });
  });
}
