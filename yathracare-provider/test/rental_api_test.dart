import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/rental_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/rental_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Rental Business Details Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Business details saved successfully",
      "data": {
        "id": 3,
        "provider_id": 30,
        "branch_id": "branch_1792823930_793",
        "branch": {
          "id": "branch_1792823930_793",
          "name": "Main Branch",
          "address": "123, MG Road, Kochi, Kerala - 682016",
          "landmark": "Near Metro Pillar 320",
          "latitude": 9.9312,
          "longitude": 76.2673,
          "contact_number": "7559811652",
          "whatsapp_number": "7559811652",
          "working_days": "Mon-Sun",
          "working_hours": "09:00 AM- 09:00 PM",
          "is_primary": true,
          "enabled_service_category_ids": ["rental"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-24T06:38:50.000000Z",
          "updated_at": "2026-10-26T12:04:57.000000Z"
        },
        "business_name": "ABC Rental Motors",
        "owner_name": "John Davis",
        "email": "example@gmail.com",
        "working_days": "Mon-Sun",
        "working_hours": "09:00 AM- 09:00 PM",
        "contact_numbers": ["+919876543210"],
        "whatsapp_numbers": ["+919876543210"],
        "contact_number": "+919876543210",
        "whatsapp_number": "+919876543210",
        "landmark": "Near Metro Pillar 320",
        "address": "123, MG Road, Kochi, Kerala - 682016",
        "locations": [
          {
            "id": "branch_1792823930_793",
            "name": "Main Branch",
            "address": "123, MG Road, Kochi, Kerala - 682016",
            "landmark": "Near Metro Pillar 320",
            "latitude": 9.9312,
            "longitude": 76.2673,
            "contact_number": "7559811652",
            "whatsapp_number": "7559811652",
            "working_days": "Mon-Sun",
            "working_hours": "09:00 AM- 09:00 PM",
            "is_primary": true,
            "enabled_service_category_ids": ["rental"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-24T06:38:50.000000Z",
            "updated_at": "2026-10-26T12:04:57.000000Z"
          }
        ],
        "branches": [
          {
            "id": "branch_1792823930_793",
            "name": "Main Branch",
            "address": "123, MG Road, Kochi, Kerala - 682016",
            "landmark": "Near Metro Pillar 320",
            "latitude": 9.9312,
            "longitude": 76.2673,
            "contact_number": "7559811652",
            "whatsapp_number": "7559811652",
            "working_days": "Mon-Sun",
            "working_hours": "09:00 AM- 09:00 PM",
            "is_primary": true,
            "enabled_service_category_ids": ["rental"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-24T06:38:50.000000Z",
            "updated_at": "2026-10-26T12:04:57.000000Z"
          }
        ],
        "service_radius": "10km",
        "brands_supported": ["Maruti Suzuki", "Hyundai"],
        "about": "Description about rental services",
        "languages_known": ["Malayalam", "English", "Hindi"],
        "car_rental": {
          "available_car_types": ["Hatchback", "Sedan", "SUV", "Luxury", "MUV"],
          "popular_rental_cars": [],
          "why_choose_us": [
            "Clean & Sanitized Cars",
            "24x7 Roadside Assistance",
            "Zero Security Deposit"
          ],
          "doorstep_car_delivery_available": true
        },
        "bike_rental": {
          "available_bike_types": [
            "Scooter",
            "Cruiser",
            "Sports Bike",
            "Commuter Bike",
            "Electric Bike"
          ],
          "popular_rental_bikes": [],
          "why_choose_us": [
            "Complimentary Helmets",
            "Well Serviced Bikes",
            "Affordable Daily / Hourly Rates"
          ],
          "doorstep_bike_delivery_available": true
        }
      }
    };

    test('RentalDetailsResponse.fromJson parses complete response safely', () {
      final response = RentalDetailsResponse.fromJson(sampleResponseJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, equals(3));
      expect(data.providerId, equals(30));
      expect(data.branchId, equals('branch_1792823930_793'));
      expect(data.businessName, equals('ABC Rental Motors'));
      expect(data.ownerName, equals('John Davis'));
      expect(data.email, equals('example@gmail.com'));
      expect(data.workingDays, equals('Mon-Sun'));
      expect(data.workingHours, equals('09:00 AM- 09:00 PM'));
      expect(data.serviceRadius, equals('10km'));
      expect(data.brandsSupported, equals(['Maruti Suzuki', 'Hyundai']));
      expect(data.about, equals('Description about rental services'));
      expect(data.languagesKnown, equals(['Malayalam', 'English', 'Hindi']));

      // Branch
      expect(data.branch, isNotNull);
      expect(data.branch!.id, equals('branch_1792823930_793'));
      expect(data.branch!.name, equals('Main Branch'));
      expect(data.branch!.isPrimary, isTrue);

      // Locations & Branches
      expect(data.locations.length, equals(1));
      expect(data.locations.first.address,
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(data.locations.first.landmark, equals('Near Metro Pillar 320'));
      expect(data.locations.first.isPrimary, isTrue);
      expect(data.branches.length, equals(1));

      // Car Rental
      expect(data.carRental.availableCarTypes,
          equals(['Hatchback', 'Sedan', 'SUV', 'Luxury', 'MUV']));
      expect(data.carRental.popularRentalCars, isEmpty);
      expect(
          data.carRental.whyChooseUs,
          equals([
            'Clean & Sanitized Cars',
            '24x7 Roadside Assistance',
            'Zero Security Deposit'
          ]));
      expect(data.carRental.doorstepCarDeliveryAvailable, isTrue);

      // Bike Rental
      expect(
          data.bikeRental.availableBikeTypes,
          equals([
            'Scooter',
            'Cruiser',
            'Sports Bike',
            'Commuter Bike',
            'Electric Bike'
          ]));
      expect(data.bikeRental.popularRentalBikes, isEmpty);
      expect(
          data.bikeRental.whyChooseUs,
          equals([
            'Complimentary Helmets',
            'Well Serviced Bikes',
            'Affordable Daily / Hourly Rates'
          ]));
      expect(data.bikeRental.doorstepBikeDeliveryAvailable, isTrue);
    });

    test(
        'RentalBusinessDetailsModel.toJson matches the exact request body contract',
        () {
      const model = RentalBusinessDetailsModel(
        businessName: 'ABC Rental Motors',
        ownerName: 'John Davis',
        locations: [
          RentalLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        carRental: CarRentalDetailsModel(
          availableCarTypes: ['Hatchback', 'Sedan', 'SUV', 'Luxury', 'MUV'],
          popularRentalCars: [],
          whyChooseUs: [
            'Clean & Sanitized Cars',
            '24x7 Roadside Assistance',
            'Zero Security Deposit'
          ],
          doorstepCarDeliveryAvailable: true,
        ),
        bikeRental: BikeRentalDetailsModel(
          availableBikeTypes: [
            'Scooter',
            'Cruiser',
            'Sports Bike',
            'Commuter Bike',
            'Electric Bike'
          ],
          popularRentalBikes: [],
          whyChooseUs: [
            'Complimentary Helmets',
            'Well Serviced Bikes',
            'Affordable Daily / Hourly Rates'
          ],
          doorstepBikeDeliveryAvailable: true,
        ),
        about: 'Description about rental services',
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM- 09:00 PM',
        contactNumbers: ['+919876543210'],
        whatsappNumbers: ['+919876543210'],
        email: 'example@gmail.com',
      );

      final json = model.toJson();

      expect(json['business_name'], equals('ABC Rental Motors'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['service_radius'], equals('10km'));
      expect(json['brands_supported'], equals(['Maruti Suzuki', 'Hyundai']));
      expect(json['about'], equals('Description about rental services'));
      expect(
          json['languages_known'], equals(['Malayalam', 'English', 'Hindi']));
      expect(json['working_days'], equals('Mon-Sun'));
      expect(json['working_hours'], equals('09:00 AM- 09:00 PM'));
      expect(json['contact_numbers'], equals(['+919876543210']));
      expect(json['whatsapp_numbers'], equals(['+919876543210']));
      expect(json['email'], equals('example@gmail.com'));

      // Locations object structure
      expect(json['locations'], isA<List>());
      final locList = json['locations'] as List;
      expect(locList.length, equals(1));
      expect(
          locList.first,
          equals({
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
            'is_primary': true,
          }));

      // Car Rental structure
      final car = json['car_rental'] as Map<String, dynamic>;
      expect(car['available_car_types'],
          equals(['Hatchback', 'Sedan', 'SUV', 'Luxury', 'MUV']));
      expect(car['popular_rental_cars'], isEmpty);
      expect(
          car['why_choose_us'],
          equals([
            'Clean & Sanitized Cars',
            '24x7 Roadside Assistance',
            'Zero Security Deposit'
          ]));
      expect(car['doorstep_car_delivery_available'], isTrue);

      // Bike Rental structure
      final bike = json['bike_rental'] as Map<String, dynamic>;
      expect(
          bike['available_bike_types'],
          equals([
            'Scooter',
            'Cruiser',
            'Sports Bike',
            'Commuter Bike',
            'Electric Bike'
          ]));
      expect(bike['popular_rental_bikes'], isEmpty);
      expect(
          bike['why_choose_us'],
          equals([
            'Complimentary Helmets',
            'Well Serviced Bikes',
            'Affordable Daily / Hourly Rates'
          ]));
      expect(bike['doorstep_bike_delivery_available'], isTrue);
    });

    test(
        'fromServiceBusinessDetails converts form state into request model accurately',
        () {
      const branch = BranchModel(
        id: 'branch_101',
        name: 'Kochi Rental Hub',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Pillar 320',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        isPrimary: true,
      );

      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.rental,
        categoryTitle: 'Rental',
        businessName: 'ABC Rental Motors',
        ownerName: 'John Davis',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Pillar 320',
        serviceArea: '10km',
        brands: ['Maruti Suzuki', 'Hyundai'],
        languages: ['Malayalam', 'English', 'Hindi'],
        about: 'Description about rental services',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumbers: ['+919876543210'],
        whatsappNumbers: ['+919876543210'],
        email: 'example@gmail.com',
        availableCarTypes: ['Hatchback', 'Sedan', 'SUV'],
        carWhyChoose: ['Clean & Sanitized Cars', '24x7 Roadside Assistance'],
        carDeliveryAvailable: true,
        availableBikeTypes: ['Scooter', 'Cruiser'],
        bikeWhyChoose: ['Complimentary Helmets', 'Well Serviced Bikes'],
        bikeDeliveryAvailable: true,
      );

      final payloadModel =
          RentalBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_101',
        details: formDetails,
        branch: branch,
      );

      expect(payloadModel.branchId, equals('branch_101'));
      expect(payloadModel.businessName, equals('ABC Rental Motors'));
      expect(payloadModel.ownerName, equals('John Davis'));
      expect(payloadModel.workingHours, equals('09:00 AM- 09:00 PM'));
      expect(payloadModel.carRental.availableCarTypes,
          equals(['Hatchback', 'Sedan', 'SUV']));
      expect(payloadModel.carRental.popularRentalCars, isEmpty);
      expect(payloadModel.carRental.doorstepCarDeliveryAvailable, isTrue);
      expect(payloadModel.bikeRental.availableBikeTypes,
          equals(['Scooter', 'Cruiser']));
      expect(payloadModel.bikeRental.popularRentalBikes, isEmpty);
      expect(payloadModel.bikeRental.doorstepBikeDeliveryAvailable, isTrue);
    });

    test(
        'toServiceBusinessDetailsModel maps backend model back to ServiceBusinessDetailsModel',
        () {
      final backendModel = RentalBusinessDetailsModel.fromJson(
        (sampleResponseJson['data'] as Map<String, dynamic>),
      );

      final formState = backendModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.rental,
        categoryTitle: 'Rental',
      );

      expect(formState.categoryId, equals(ServiceIdentifiers.rental));
      expect(formState.businessName, equals('ABC Rental Motors'));
      expect(formState.ownerName, equals('John Davis'));
      expect(formState.address, equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(formState.landmark, equals('Near Metro Pillar 320'));
      expect(formState.email, equals('example@gmail.com'));
      expect(formState.availableCarTypes.length, equals(5));
      expect(formState.availableBikeTypes.length, equals(5));
      expect(formState.carDeliveryAvailable, isTrue);
      expect(formState.bikeDeliveryAvailable, isTrue);
      expect(formState.deliveryAvailable, isTrue);
    });
  });

  group('Rental Repository Unit Tests', () {
    test(
        'saveRentalDetails executes POST /rental/business-details and parses response',
        () async {
      final dio =
          Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, equals(ApiEndpoints.rentalBusinessDetails));
            expect(options.method, equals('POST'));
            final data = options.data as Map<String, dynamic>;
            expect(data['business_name'], equals('ABC Rental Motors'));
            expect(data['car_rental'], isNotNull);
            expect(data['bike_rental'], isNotNull);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Business details saved successfully",
                  "data": {
                    "id": 3,
                    "provider_id": 30,
                    "branch_id": "branch_1792823930_793",
                    "business_name": "ABC Rental Motors",
                    "owner_name": "John Davis",
                    "email": "example@gmail.com",
                    "working_days": "Mon-Sun",
                    "working_hours": "09:00 AM- 09:00 PM",
                    "contact_numbers": ["+919876543210"],
                    "whatsapp_numbers": ["+919876543210"],
                    "car_rental": {
                      "available_car_types": ["Hatchback"],
                      "popular_rental_cars": [],
                      "why_choose_us": ["Clean & Sanitized Cars"],
                      "doorstep_car_delivery_available": true
                    },
                    "bike_rental": {
                      "available_bike_types": ["Scooter"],
                      "popular_rental_bikes": [],
                      "why_choose_us": ["Complimentary Helmets"],
                      "doorstep_bike_delivery_available": true
                    }
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = RentalRepositoryImpl(dio: dio);
      const payload = RentalBusinessDetailsModel(
        businessName: 'ABC Rental Motors',
        ownerName: 'John Davis',
        email: 'example@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM- 09:00 PM',
      );

      final res = await repo.saveRentalDetails(payload);

      expect(res.success, isTrue);
      expect(res.message, equals('Business details saved successfully'));
      expect(res.data?.id, equals(3));
      expect(res.data?.branchId, equals('branch_1792823930_793'));
    });

    test('saveRentalDetails extracts backend error response properly',
        () async {
      final dio =
          Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    "success": false,
                    "message": "The business name field is required.",
                    "errors": {
                      "business_name": ["The business name field is required."]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = RentalRepositoryImpl(dio: dio);
      const payload = RentalBusinessDetailsModel(
        businessName: '',
        ownerName: 'John Davis',
        email: 'example@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM- 09:00 PM',
      );

      final res = await repo.saveRentalDetails(payload);

      expect(res.success, isFalse);
      expect(res.message, equals('The business name field is required.'));
      expect(res.errors?['business_name'],
          contains('The business name field is required.'));
    });

    test('rentalRepositoryProvider provides RentalRepository instance', () {
      final container = ProviderContainer();
      final repo = container.read(rentalRepositoryProvider);
      expect(repo, isA<RentalRepository>());
    });
  });
}
