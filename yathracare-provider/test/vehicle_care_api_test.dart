import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_care_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/vehicle_care_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Vehicle Care Business Details Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Business details saved successfully",
      "data": {
        "id": 2,
        "provider_id": 30,
        "branch_id": "branch_1792744686_333",
        "branch": {
          "id": "branch_1792744686_333",
          "name": "Main Branch",
          "address": "123, MG Road, Kochi",
          "landmark": "Near Metro",
          "latitude": 9.9312,
          "longitude": 76.2673,
          "contact_number": "+919876543210",
          "whatsapp_number": "+919876543210",
          "working_days": "Mon-Sun",
          "working_hours": "09:00 - 21:00",
          "is_primary": true,
          "enabled_service_category_ids": ["vehicle_care"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-23T08:38:06.000000Z",
          "updated_at": "2026-10-27T05:59:19.000000Z"
        },
        "business_name": "ABC Vehicle Care Motors",
        "owner_name": "John Davis",
        "email": "example@gmail.com",
        "working_days": "mon",
        "working_hours": "09:00 - 21:00",
        "contact_number": "+919876543210",
        "whatsapp_number": "+919876543210",
        "landmark": "Near Metro",
        "address": "123, MG Road, Kochi",
        "locations": [
          {
            "id": "branch_1792744686_333",
            "name": "Main Branch",
            "address": "123, MG Road, Kochi",
            "landmark": "Near Metro",
            "latitude": 9.9312,
            "longitude": 76.2673,
            "contact_number": "+919876543210",
            "whatsapp_number": "+919876543210",
            "working_days": "Mon-Sun",
            "working_hours": "09:00 - 21:00",
            "is_primary": true,
            "enabled_service_category_ids": ["vehicle_care"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T05:59:19.000000Z"
          }
        ],
        "branches": [
          {
            "id": "branch_1792744686_333",
            "name": "Main Branch",
            "address": "123, MG Road, Kochi",
            "landmark": "Near Metro",
            "latitude": 9.9312,
            "longitude": 76.2673,
            "contact_number": "+919876543210",
            "whatsapp_number": "+919876543210",
            "working_days": "Mon-Sun",
            "working_hours": "09:00 - 21:00",
            "is_primary": true,
            "enabled_service_category_ids": ["vehicle_care"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T05:59:19.000000Z"
          }
        ],
        "service_radius": "10km",
        "vehicles_serviced": [
          "Two Wheeler / Bike",
          "Four Wheeler / Car",
          "Three Wheeler / Auto",
          "Commercial Vehicle",
          "Heavy Vehicle (Bus / Truck)",
          "Electric Vehicle (EV)"
        ],
        "brands_supported": ["Maruti Suzuki", "Hyundai"],
        "about": "Description about Vehicle Care services",
        "years_of_experience": 5,
        "languages_known": ["Malayalam", "English", "Hindi"],
        "vehicles_supported": [
          "Two Wheeler / Bike",
          "Four Wheeler / Car",
          "Three Wheeler / Auto",
          "Commercial Vehicle",
          "Heavy Vehicle (Bus / Truck)",
          "Electric Vehicle (EV)"
        ]
      }
    };

    test('VehicleCareDetailsResponse.fromJson parses complete response safely',
        () {
      final response = VehicleCareDetailsResponse.fromJson(sampleResponseJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, equals(2));
      expect(data.providerId, equals(30));
      expect(data.branchId, equals('branch_1792744686_333'));
      expect(data.businessName, equals('ABC Vehicle Care Motors'));
      expect(data.ownerName, equals('John Davis'));
      expect(data.email, equals('example@gmail.com'));
      expect(data.workingDays, equals('mon'));
      expect(data.workingHours, equals('09:00 - 21:00'));
      expect(data.contactNumber, equals('+919876543210'));
      expect(data.whatsappNumber, equals('+919876543210'));
      expect(data.serviceRadius, equals('10km'));
      expect(data.about, equals('Description about Vehicle Care services'));
      expect(data.yearsOfExperience, equals(5));
      expect(data.languagesKnown, equals(['Malayalam', 'English', 'Hindi']));
      expect(data.brandsSupported, equals(['Maruti Suzuki', 'Hyundai']));
      expect(data.vehiclesServiced.length, equals(6));
      expect(data.vehiclesSupported.length, equals(6));

      // Branch
      expect(data.branch, isNotNull);
      expect(data.branch!.id, equals('branch_1792744686_333'));
      expect(data.branch!.name, equals('Main Branch'));
      expect(data.branch!.isPrimary, isTrue);
      expect(data.branch!.workingDays, equals('Mon-Sun'));
      expect(data.branch!.workingHours, equals('09:00 - 21:00'));

      // Locations & Branches
      expect(data.locations.length, equals(1));
      expect(data.locations.first.address, equals('123, MG Road, Kochi'));
      expect(data.locations.first.landmark, equals('Near Metro'));
      expect(data.locations.first.isPrimary, isTrue);
      expect(data.branches.length, equals(1));
    });

    test(
        'VehicleCareBusinessDetailsModel.toJson matches the exact request body contract',
        () {
      const model = VehicleCareBusinessDetailsModel(
        businessName: 'ABC Vehicle Care Motors',
        ownerName: 'John Davis',
        locations: [
          VehicleCareLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        vehiclesServiced: [
          'Two Wheeler / Bike',
          'Four Wheeler / Car',
          'Three Wheeler / Auto',
          'Commercial Vehicle',
          'Heavy Vehicle (Bus / Truck)',
          'Electric Vehicle (EV)',
        ],
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        about: 'Description about Vehicle Care services',
        yearsOfExperience: 5,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final json = model.toJson();

      expect(json['business_name'], equals('ABC Vehicle Care Motors'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['service_radius'], equals('10km'));
      expect(
          json['vehicles_serviced'],
          equals([
            'Two Wheeler / Bike',
            'Four Wheeler / Car',
            'Three Wheeler / Auto',
            'Commercial Vehicle',
            'Heavy Vehicle (Bus / Truck)',
            'Electric Vehicle (EV)',
          ]));
      expect(json['brands_supported'], equals(['Maruti Suzuki', 'Hyundai']));
      expect(json['about'], equals('Description about Vehicle Care services'));
      expect(json['years_of_experience'], equals(5));
      expect(
          json['languages_known'], equals(['Malayalam', 'English', 'Hindi']));
      expect(json['working_days'], equals('mon'));
      expect(json['working_hours'], equals('09:00 - 21:00'));
      expect(json['contact_number'], equals('+919876543210'));
      expect(json['whatsapp_number'], equals('+919876543210'));
      expect(json['email'], equals('example@gmail.com'));

      // Verify locations
      expect(json['locations'], isA<List>());
      final locs = json['locations'] as List;
      expect(locs.length, equals(1));
      expect(
          locs[0],
          equals({
            'address': '123, MG Road, Kochi',
            'landmark': 'Near Metro',
            'is_primary': true,
          }));

      // Confirm no forbidden or extra fields
      expect(json.containsKey('branch_id'), isFalse);
      expect(json.containsKey('contact_numbers'), isFalse);
      expect(json.containsKey('whatsapp_numbers'), isFalse);
      expect(json.containsKey('languages'), isFalse);
      expect(json.containsKey('vehicles_supported'), isFalse);
    });

    test('fromServiceBusinessDetails converts form data and branch accurately',
        () {
      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.vehicleCare,
        categoryTitle: 'Vehicle Care',
        businessName: 'My Vehicle Care Hub',
        ownerName: 'Alex Turner',
        contactNumbers: ['+919876500000'],
        whatsappNumbers: ['+919876500000'],
        email: 'alex@example.com',
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        about: 'Comprehensive vehicle care and washing station',
        yearsOfExperience: 6,
        languages: ['English', 'Malayalam'],
        brands: ['Maruti Suzuki', 'Tata'],
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
        serviceArea: '15km',
      );

      const branch = BranchModel(
        id: 'branch_vc_123',
        name: 'Kochi Vehicle Care Branch',
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
        contactNumber: '+919876500000',
        whatsappNumber: '+919876500000',
        isPrimary: true,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 - 21:00',
      );

      final model = VehicleCareBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_vc_123',
        details: formDetails,
        branch: branch,
      );

      expect(model.businessName, equals('My Vehicle Care Hub'));
      expect(model.ownerName, equals('Alex Turner'));
      expect(model.email, equals('alex@example.com'));
      expect(model.contactNumber, equals('+919876500000'));
      expect(model.whatsappNumber, equals('+919876500000'));
      expect(model.workingDays, equals('mon'));
      expect(model.workingHours, equals('09:00 - 21:00'));
      expect(model.about,
          equals('Comprehensive vehicle care and washing station'));
      expect(model.yearsOfExperience, equals(6));
      expect(model.languagesKnown, equals(['English', 'Malayalam']));
      expect(model.brandsSupported, equals(['Maruti Suzuki', 'Tata']));
      expect(model.vehiclesServiced,
          equals(['Four Wheeler / Car', 'Two Wheeler / Bike']));
      expect(model.serviceRadius, equals('15km'));

      expect(model.locations.length, equals(1));
      expect(model.locations.first.address, equals('MG Road, Ernakulam'));
      expect(model.locations.first.landmark, equals('Near Metro Station'));
      expect(model.locations.first.isPrimary, isTrue);
    });

    test(
        'toServiceBusinessDetailsModel maps response data back without duplicate vehicle selections',
        () {
      final backendModel = VehicleCareBusinessDetailsModel.fromJson(
        sampleResponseJson['data'] as Map<String, dynamic>,
      );

      final mapped = backendModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.vehicleCare,
        categoryTitle: 'Vehicle Care',
      );

      expect(mapped.categoryId, equals(ServiceIdentifiers.vehicleCare));
      expect(mapped.businessName, equals('ABC Vehicle Care Motors'));
      expect(mapped.ownerName, equals('John Davis'));
      expect(mapped.email, equals('example@gmail.com'));
      expect(mapped.contactNumber, equals('+919876543210'));
      expect(mapped.whatsappNumber, equals('+919876543210'));
      expect(mapped.workingDays, equals('mon'));
      expect(mapped.workingHours, equals('09:00 - 21:00'));
      expect(mapped.about, equals('Description about Vehicle Care services'));
      expect(mapped.yearsOfExperience, equals(5));
      expect(mapped.languages, equals(['Malayalam', 'English', 'Hindi']));
      expect(mapped.brands, equals(['Maruti Suzuki', 'Hyundai']));
      expect(mapped.supportedVehicleTypes.length, equals(6));
      expect(mapped.serviceArea, equals('10km'));
    });
  });

  group('VehicleCareRepositoryImpl API and Error Handling Tests', () {
    test(
        'saveVehicleCareDetails sends POST request and parses success response',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(
                options.path, equals(ApiEndpoints.vehicleCareBusinessDetails));
            expect(options.method, equals('POST'));

            final body = options.data as Map<String, dynamic>;
            expect(body['business_name'], equals('ABC Vehicle Care Motors'));
            expect(
                body['brands_supported'], equals(['Maruti Suzuki', 'Hyundai']));
            expect(body['years_of_experience'], equals(5));
            expect(body['working_days'], equals('mon'));
            expect(body['working_hours'], equals('09:00 - 21:00'));
            expect(body.containsKey('branch_id'), isFalse);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Business details saved successfully",
                  "data": {
                    "id": 2,
                    "provider_id": 30,
                    "branch_id": "branch_1792744686_333",
                    "business_name": "ABC Vehicle Care Motors",
                    "owner_name": "John Davis",
                    "email": "example@gmail.com",
                    "working_days": "mon",
                    "working_hours": "09:00 - 21:00",
                    "contact_number": "+919876543210",
                    "whatsapp_number": "+919876543210",
                    "landmark": "Near Metro",
                    "address": "123, MG Road, Kochi",
                    "locations": [],
                    "branches": [],
                    "service_radius": "10km",
                    "about": "Description about Vehicle Care services",
                    "years_of_experience": 5,
                    "languages_known": ["Malayalam", "English", "Hindi"],
                    "brands_supported": ["Maruti Suzuki", "Hyundai"],
                    "vehicles_serviced": ["Four Wheeler / Car"],
                    "vehicles_supported": ["Four Wheeler / Car"]
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = VehicleCareRepositoryImpl(dio: dio);

      const requestModel = VehicleCareBusinessDetailsModel(
        businessName: 'ABC Vehicle Care Motors',
        ownerName: 'John Davis',
        locations: [
          VehicleCareLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        vehiclesServiced: ['Four Wheeler / Car'],
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        about: 'Description about Vehicle Care services',
        yearsOfExperience: 5,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final response = await repo.saveVehicleCareDetails(requestModel);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data?.id, equals(2));
      expect(response.data?.branchId, equals('branch_1792744686_333'));
      expect(response.data?.businessName, equals('ABC Vehicle Care Motors'));
    });

    test(
        'saveVehicleCareDetails extracts backend 422 validation errors cleanly',
        () async {
      final dio = Dio();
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
                    "message": "The given data was invalid.",
                    "errors": {
                      "brands_supported": [
                        "The brands supported field is required."
                      ],
                      "years_of_experience": [
                        "The years of experience must be an integer."
                      ]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = VehicleCareRepositoryImpl(dio: dio);

      const requestModel = VehicleCareBusinessDetailsModel(
        businessName: '',
        ownerName: '',
        locations: [],
        serviceRadius: '10km',
        vehiclesServiced: [],
        brandsSupported: [],
        about: '',
        yearsOfExperience: 0,
        languagesKnown: [],
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final response = await repo.saveVehicleCareDetails(requestModel);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['brands_supported'],
          contains('The brands supported field is required.'));
      expect(response.errors?['years_of_experience'],
          contains('The years of experience must be an integer.'));
    });

    test('vehicleCareRepositoryProvider builds VehicleCareRepository correctly',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(vehicleCareRepositoryProvider);
      expect(repo, isA<VehicleCareRepository>());
    });
  });
}
