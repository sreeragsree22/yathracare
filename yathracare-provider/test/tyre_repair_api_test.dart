import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/tyre_repair_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/tyre_repair_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Tyre Repair Business Details Model & Serialization Tests', () {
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
          "working_hours": "09:00",
          "is_primary": true,
          "enabled_service_category_ids": ["tyre_repair"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-23T08:38:06.000000Z",
          "updated_at": "2026-10-27T05:40:40.000000Z"
        },
        "business_name": "ABC Tyre Repair Motors",
        "owner_name": "John Davis",
        "email": "example@gmail.com",
        "working_days": "monday",
        "working_hours": "09:00",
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
            "working_hours": "09:00",
            "is_primary": true,
            "enabled_service_category_ids": ["tyre_repair"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T05:40:40.000000Z"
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
            "working_hours": "09:00",
            "is_primary": true,
            "enabled_service_category_ids": ["tyre_repair"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T05:40:40.000000Z"
          }
        ],
        "service_radius": "10km",
        "about": "Description about Tyre Repair services",
        "years_of_experience": 5,
        "languages_known": ["Malayalam", "English", "Hindi"],
        "supported_tyre_brands": ["MRF", "CEAT", "Apollo"],
        "jobs_completed": 1000
      }
    };

    test('TyreRepairDetailsResponse.fromJson parses complete response safely',
        () {
      final response = TyreRepairDetailsResponse.fromJson(sampleResponseJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, equals(2));
      expect(data.providerId, equals(30));
      expect(data.branchId, equals('branch_1792744686_333'));
      expect(data.businessName, equals('ABC Tyre Repair Motors'));
      expect(data.ownerName, equals('John Davis'));
      expect(data.email, equals('example@gmail.com'));
      expect(data.workingDays, equals('monday'));
      expect(data.workingHours, equals('09:00'));
      expect(data.contactNumber, equals('+919876543210'));
      expect(data.whatsappNumber, equals('+919876543210'));
      expect(data.serviceRadius, equals('10km'));
      expect(data.about, equals('Description about Tyre Repair services'));
      expect(data.yearsOfExperience, equals(5));
      expect(data.jobsCompleted, equals(1000));
      expect(data.languagesKnown, equals(['Malayalam', 'English', 'Hindi']));
      expect(data.supportedTyreBrands, equals(['MRF', 'CEAT', 'Apollo']));

      // Branch
      expect(data.branch, isNotNull);
      expect(data.branch!.id, equals('branch_1792744686_333'));
      expect(data.branch!.name, equals('Main Branch'));
      expect(data.branch!.isPrimary, isTrue);
      expect(data.branch!.workingDays, equals('Mon-Sun'));
      expect(data.branch!.workingHours, equals('09:00'));

      // Locations & Branches
      expect(data.locations.length, equals(1));
      expect(data.locations.first.address, equals('123, MG Road, Kochi'));
      expect(data.locations.first.landmark, equals('Near Metro'));
      expect(data.locations.first.isPrimary, isTrue);
      expect(data.branches.length, equals(1));
    });

    test(
        'TyreRepairBusinessDetailsModel.toJson matches the exact request body contract',
        () {
      const model = TyreRepairBusinessDetailsModel(
        businessName: 'ABC Tyre Repair Motors',
        ownerName: 'John Davis',
        locations: [
          TyreRepairLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        supportedTyreBrands: ['MRF', 'CEAT', 'Apollo'],
        about: 'Description about Tyre Repair services',
        yearsOfExperience: 5,
        jobsCompleted: 1000,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'monday',
        workingHours: '09:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final json = model.toJson();

      expect(json['business_name'], equals('ABC Tyre Repair Motors'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['service_radius'], equals('10km'));
      expect(json['supported_tyre_brands'], equals(['MRF', 'CEAT', 'Apollo']));
      expect(json['about'], equals('Description about Tyre Repair services'));
      expect(json['years_of_experience'], equals(5));
      expect(json['jobs_completed'], equals(1000));
      expect(
          json['languages_known'], equals(['Malayalam', 'English', 'Hindi']));
      expect(json['working_days'], equals('monday'));
      expect(json['working_hours'], equals('09:00'));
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

      // Confirm no forbidden or plural fields
      expect(json.containsKey('branch_id'), isFalse);
      expect(json.containsKey('contact_numbers'), isFalse);
      expect(json.containsKey('whatsapp_numbers'), isFalse);
      expect(json.containsKey('languages'), isFalse);
    });

    test('fromServiceBusinessDetails converts form data and branch accurately',
        () {
      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.tyreRepair,
        categoryTitle: 'Tyre Repair',
        businessName: 'My Tyre Care Hub',
        ownerName: 'Alex Turner',
        contactNumbers: ['+919876500000'],
        whatsappNumbers: ['+919876500000'],
        email: 'alex@example.com',
        workingDays: 'monday',
        workingHours: '09:00',
        about: 'Premium tyre repair with mobile van',
        yearsOfExperience: 7,
        jobsCompleted: 1500,
        languages: ['English', 'Malayalam'],
        supportedTyreBrands: ['Bridgestone', 'Michelin'],
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
        serviceArea: '15km',
      );

      const branch = BranchModel(
        id: 'branch_custom_123',
        name: 'Kochi Central Branch',
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
        contactNumber: '+919876500000',
        whatsappNumber: '+919876500000',
        isPrimary: true,
        workingDays: 'Mon-Sun',
        workingHours: '09:00',
      );

      final model = TyreRepairBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_custom_123',
        details: formDetails,
        branch: branch,
      );

      expect(model.businessName, equals('My Tyre Care Hub'));
      expect(model.ownerName, equals('Alex Turner'));
      expect(model.email, equals('alex@example.com'));
      expect(model.contactNumber, equals('+919876500000'));
      expect(model.whatsappNumber, equals('+919876500000'));
      expect(model.workingDays, equals('monday'));
      expect(model.workingHours, equals('09:00'));
      expect(model.about, equals('Premium tyre repair with mobile van'));
      expect(model.yearsOfExperience, equals(7));
      expect(model.jobsCompleted, equals(1500));
      expect(model.languagesKnown, equals(['English', 'Malayalam']));
      expect(model.supportedTyreBrands, equals(['Bridgestone', 'Michelin']));
      expect(model.serviceRadius, equals('15km'));

      expect(model.locations.length, equals(1));
      expect(model.locations.first.address, equals('MG Road, Ernakulam'));
      expect(model.locations.first.landmark, equals('Near Metro Station'));
      expect(model.locations.first.isPrimary, isTrue);
    });

    test('toServiceBusinessDetailsModel maps response data back accurately',
        () {
      final backendModel = TyreRepairBusinessDetailsModel.fromJson(
        sampleResponseJson['data'] as Map<String, dynamic>,
      );

      final mapped = backendModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.tyreRepair,
        categoryTitle: 'Tyre Repair',
      );

      expect(mapped.categoryId, equals(ServiceIdentifiers.tyreRepair));
      expect(mapped.businessName, equals('ABC Tyre Repair Motors'));
      expect(mapped.ownerName, equals('John Davis'));
      expect(mapped.email, equals('example@gmail.com'));
      expect(mapped.contactNumber, equals('+919876543210'));
      expect(mapped.whatsappNumber, equals('+919876543210'));
      expect(mapped.workingDays, equals('monday'));
      expect(mapped.workingHours, equals('09:00'));
      expect(mapped.about, equals('Description about Tyre Repair services'));
      expect(mapped.yearsOfExperience, equals(5));
      expect(mapped.jobsCompleted, equals(1000));
      expect(mapped.languages, equals(['Malayalam', 'English', 'Hindi']));
      expect(mapped.supportedTyreBrands, equals(['MRF', 'CEAT', 'Apollo']));
      expect(mapped.serviceArea, equals('10km'));
    });
  });

  group('TyreRepairRepositoryImpl API and Error Handling Tests', () {
    test('saveTyreRepairDetails sends POST request and parses success response',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(
                options.path, equals(ApiEndpoints.tyreRepairBusinessDetails));
            expect(options.method, equals('POST'));

            final body = options.data as Map<String, dynamic>;
            expect(body['business_name'], equals('ABC Tyre Repair Motors'));
            expect(body['supported_tyre_brands'],
                equals(['MRF', 'CEAT', 'Apollo']));
            expect(body['years_of_experience'], equals(5));
            expect(body['jobs_completed'], equals(1000));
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
                    "business_name": "ABC Tyre Repair Motors",
                    "owner_name": "John Davis",
                    "email": "example@gmail.com",
                    "working_days": "monday",
                    "working_hours": "09:00",
                    "contact_number": "+919876543210",
                    "whatsapp_number": "+919876543210",
                    "landmark": "Near Metro",
                    "address": "123, MG Road, Kochi",
                    "locations": [],
                    "branches": [],
                    "service_radius": "10km",
                    "about": "Description about Tyre Repair services",
                    "years_of_experience": 5,
                    "languages_known": ["Malayalam", "English", "Hindi"],
                    "supported_tyre_brands": ["MRF", "CEAT", "Apollo"],
                    "jobs_completed": 1000
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = TyreRepairRepositoryImpl(dio: dio);

      const requestModel = TyreRepairBusinessDetailsModel(
        businessName: 'ABC Tyre Repair Motors',
        ownerName: 'John Davis',
        locations: [
          TyreRepairLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        supportedTyreBrands: ['MRF', 'CEAT', 'Apollo'],
        about: 'Description about Tyre Repair services',
        yearsOfExperience: 5,
        jobsCompleted: 1000,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'monday',
        workingHours: '09:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final response = await repo.saveTyreRepairDetails(requestModel);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data?.id, equals(2));
      expect(response.data?.businessName, equals('ABC Tyre Repair Motors'));
    });

    test('saveTyreRepairDetails extracts backend 422 validation errors cleanly',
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
                      "supported_tyre_brands": [
                        "The supported tyre brands field is required."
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

      final repo = TyreRepairRepositoryImpl(dio: dio);

      const requestModel = TyreRepairBusinessDetailsModel(
        businessName: '',
        ownerName: '',
        locations: [],
        serviceRadius: '10km',
        supportedTyreBrands: [],
        about: '',
        yearsOfExperience: 0,
        jobsCompleted: 0,
        languagesKnown: [],
        workingDays: 'monday',
        workingHours: '09:00',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final response = await repo.saveTyreRepairDetails(requestModel);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['supported_tyre_brands'],
          contains('The supported tyre brands field is required.'));
      expect(response.errors?['years_of_experience'],
          contains('The years of experience must be an integer.'));
    });

    test('tyreRepairRepositoryProvider builds TyreRepairRepository correctly',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(tyreRepairRepositoryProvider);
      expect(repo, isA<TyreRepairRepository>());
    });
  });
}
