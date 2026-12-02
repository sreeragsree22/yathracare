import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/doorstep_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/doorstep_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Doorstep Business Details Model & Serialization Tests', () {
    test(
        'DoorstepBusinessDetailsModel.fromJson parses exact verified backend response',
        () {
      final backendResponse = {
        "success": true,
        "message": "Business details saved successfully",
        "data": {
          "id": 2,
          "provider_id": 30,
          "branch_id": "branch_1792744686_333",
          "branch": {
            "id": "branch_1792744686_333",
            "name": "Main Branch",
            "address": "123, MG Road, Kochi, Kerala- 682016",
            "landmark": "",
            "latitude": 9.9312,
            "longitude": 76.2673,
            "contact_number": "7559811652",
            "whatsapp_number": "7559811652",
            "working_days": "Mon-Sun",
            "working_hours": "09:00 AM - 09:00 PM",
            "is_primary": false,
            "enabled_service_category_ids": [
              "taxi_service",
              "workshop",
              "fuel",
              "doorstep_service",
              "towing"
            ],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-24T06:38:50.000000Z"
          },
          "business_name": "GAYAA GATA Doorstep Services",
          "owner_name": "John Davis",
          "email": "example123@gmail.com",
          "working_days": "Mon-Sun",
          "working_hours": {"open": "09:00 AM", "close": "09:00 PM"},
          "contact_numbers": ["7559811652"],
          "whatsapp_numbers": ["7559811652"],
          "contact_number": "7559811652",
          "whatsapp_number": "7559811652",
          "locations": [
            {
              "id": "branch_1792823930_793",
              "name": "Main Branch",
              "address": "123, MG Road, Kochi, Kerala - 682016",
              "landmark": "Near Metro Station",
              "latitude": 9.9312,
              "longitude": 76.2673,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "09:00 AM - 09:00 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["doorstep_service"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-24T06:38:50.000000Z",
              "updated_at": "2026-10-24T08:29:39.000000Z"
            }
          ],
          "branches": [
            {
              "id": "branch_1792823930_793",
              "name": "Main Branch",
              "address": "123, MG Road, Kochi, Kerala - 682016",
              "landmark": "Near Metro Station",
              "latitude": 9.9312,
              "longitude": 76.2673,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "09:00 AM - 09:00 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["doorstep_service"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-24T06:38:50.000000Z",
              "updated_at": "2026-10-24T08:29:39.000000Z"
            }
          ],
          "vehicles_supported": [
            "Four Wheeler / Car",
            "Two Wheeler / Bike"
          ],
          "years_of_experience": 5
        }
      };

      final response = DoorstepDetailsResponse.fromJson(backendResponse);
      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final model = response.data!;
      expect(model.id, equals(2));
      expect(model.providerId, equals(30));
      expect(model.branchId, equals('branch_1792744686_333'));
      expect(model.businessName, equals('GAYAA GATA Doorstep Services'));
      expect(model.ownerName, equals('John Davis'));
      expect(model.email, equals('example123@gmail.com'));
      expect(model.workingDays, equals('Mon-Sun'));
      expect(model.workingHours,
          equals({'open': '09:00 AM', 'close': '09:00 PM'}));
      expect(model.contactNumber, equals('7559811652'));
      expect(model.whatsappNumber, equals('7559811652'));
      expect(
          model.vehiclesSupported,
          equals([
            'Four Wheeler / Car',
            'Two Wheeler / Bike',
          ]));
      expect(model.yearsOfExperience, equals(5));
      expect(model.branch, isNotNull);
      expect(model.branch!.id, equals('branch_1792744686_333'));
      expect(model.locations.length, equals(1));
      expect(model.locations.first['address'],
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(model.locations.first['landmark'], equals('Near Metro Station'));
    });

    test('DoorstepBusinessDetailsModel.toJson matches confirmed POST payload',
        () {
      const model = DoorstepBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'GAYAA GATA Doorstep Services',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        vehiclesSupported: [
          'Four Wheeler / Car',
          'Two Wheeler / Bike',
        ],
        brandsSupported: [
          'Maruti Suzuki',
          'Hyundai',
        ],
        about: 'Reliable doorstep vehicle servicing and maintenance.',
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: {
          'open': '09:00 AM',
          'close': '09:00 PM',
        },
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
        locations: [
          {
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Station',
          }
        ],
      );

      final json = model.toJson();
      expect(json['branch_id'], equals('branch_1792744686_333'));
      expect(json['business_name'], equals('GAYAA GATA Doorstep Services'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['service_radius'], equals('10km'));
      expect(
          json['vehicles_supported'],
          equals([
            'Four Wheeler / Car',
            'Two Wheeler / Bike',
          ]));
      expect(
          json['brands_supported'],
          equals([
            'Maruti Suzuki',
            'Hyundai',
          ]));
      expect(json['about'],
          equals('Reliable doorstep vehicle servicing and maintenance.'));
      expect(json['years_of_experience'], equals(5));
      expect(json['working_days'], equals('Mon-Sun'));
      expect(json['working_hours'],
          equals({'open': '09:00 AM', 'close': '09:00 PM'}));
      expect(json['contact_number'], equals('7559811652'));
      expect(json['whatsapp_number'], equals('7559811652'));
      expect(json['email'], equals('example123@gmail.com'));
      expect(
          json['locations'],
          equals([
            {
              'address': '123, MG Road, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Station',
            }
          ]));
    });

    test('parseWorkingHours splits string intervals correctly', () {
      final parsed =
          DoorstepBusinessDetailsModel.parseWorkingHours('09:00 AM - 09:00 PM');
      expect(parsed['open'], equals('09:00 AM'));
      expect(parsed['close'], equals('09:00 PM'));

      final parsedCustom =
          DoorstepBusinessDetailsModel.parseWorkingHours('08:30 AM - 06:30 PM');
      expect(parsedCustom['open'], equals('08:30 AM'));
      expect(parsedCustom['close'], equals('06:30 PM'));

      final fallback =
          DoorstepBusinessDetailsModel.parseWorkingHours('24 Hours');
      expect(fallback['open'], equals('09:00 AM'));
      expect(fallback['close'], equals('09:00 PM'));
    });

    test(
        'fromServiceBusinessDetails converts form state properly with fallback logic',
        () {
      const branch = BranchModel(
        id: 'branch_1792744686_333',
        name: 'Main Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Station',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        enabledServiceCategoryIds: {'doorstep_service'},
      );

      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.doorstepService,
        categoryTitle: 'Doorstep Service',
        businessName: 'GAYAA GATA Doorstep Services',
        ownerName: 'John Davis',
        serviceArea: '10km',
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brands: ['Maruti Suzuki', 'Hyundai'],
        about: 'Reliable doorstep vehicle servicing and maintenance.',
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumbers: ['7559811652'],
        whatsappNumbers: ['7559811652'],
        email: 'example123@gmail.com',
        locations: [
          LocationItemModel(
            id: 'loc_1',
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Station',
          ),
        ],
      );

      final payload = DoorstepBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_1792744686_333',
        details: formDetails,
        branch: branch,
      );

      expect(payload.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('GAYAA GATA Doorstep Services'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.vehiclesSupported,
          equals(['Four Wheeler / Car', 'Two Wheeler / Bike']));
      expect(payload.brandsSupported, equals(['Maruti Suzuki', 'Hyundai']));
      expect(payload.about,
          equals('Reliable doorstep vehicle servicing and maintenance.'));
      expect(payload.yearsOfExperience, equals(5));
      expect(payload.workingHours,
          equals({'open': '09:00 AM', 'close': '09:00 PM'}));
      expect(payload.locations.length, equals(1));
      expect(payload.locations.first['address'],
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.locations.first['landmark'], equals('Near Metro Station'));
    });

    test('toServiceBusinessDetailsModel maps back to presentation layer state',
        () {
      const model = DoorstepBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'GAYAA GATA Doorstep Services',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        vehiclesSupported: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        about: 'Reliable doorstep vehicle servicing and maintenance.',
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: {'open': '09:00 AM', 'close': '09:00 PM'},
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final formState = model.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.doorstepService,
        categoryTitle: 'Doorstep Service',
      );

      expect(formState.categoryId, equals(ServiceIdentifiers.doorstepService));
      expect(formState.businessName, equals('GAYAA GATA Doorstep Services'));
      expect(formState.ownerName, equals('John Davis'));
      expect(formState.serviceArea, equals('10km'));
      expect(formState.supportedVehicleTypes,
          equals(['Four Wheeler / Car', 'Two Wheeler / Bike']));
      expect(formState.brands, equals(['Maruti Suzuki', 'Hyundai']));
      expect(formState.workingHours, equals('09:00 AM - 09:00 PM'));
      expect(formState.contactNumbers, equals(['7559811652']));
      expect(formState.whatsappNumbers, equals(['7559811652']));
      expect(formState.email, equals('example123@gmail.com'));
      expect(formState.isManuallyEdited, isTrue);
    });
  });

  group('DoorstepRepository POST Implementation Tests', () {
    test('DoorstepRepository.saveDoorstepDetails submits POST request with correct URL and body',
        () async {
      final dio = Dio();
      late RequestOptions capturedOptions;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedOptions = options;
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Business details saved successfully',
                  'data': {
                    'id': 2,
                    'provider_id': 30,
                    'branch_id': 'branch_1792744686_333',
                    'business_name': 'GAYAA GATA Doorstep Services',
                    'owner_name': 'John Davis',
                    'email': 'example123@gmail.com',
                    'working_days': 'Mon-Sun',
                    'working_hours': {
                      'open': '09:00 AM',
                      'close': '09:00 PM',
                    },
                    'contact_number': '7559811652',
                    'whatsapp_number': '7559811652',
                    'vehicles_supported': [
                      'Four Wheeler / Car',
                      'Two Wheeler / Bike'
                    ],
                    'years_of_experience': 5,
                  },
                },
              ),
            );
          },
        ),
      );

      final repo = DoorstepRepositoryImpl(dio: dio);
      const model = DoorstepBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'GAYAA GATA Doorstep Services',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        vehiclesSupported: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        about: 'Reliable doorstep vehicle servicing and maintenance.',
        yearsOfExperience: 5,
        workingDays: 'Mon-Sun',
        workingHours: {'open': '09:00 AM', 'close': '09:00 PM'},
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final result = await repo.saveDoorstepDetails(model);

      expect(result.success, isTrue);
      expect(result.message, equals('Business details saved successfully'));
      expect(capturedOptions.method, equals('POST'));
      expect(capturedOptions.path, equals(ApiEndpoints.doorstepBusinessDetails));
      expect((capturedOptions.data as Map)['branch_id'],
          equals('branch_1792744686_333'));
      expect((capturedOptions.data as Map)['business_name'],
          equals('GAYAA GATA Doorstep Services'));
      expect((capturedOptions.data as Map)['working_hours'],
          equals({'open': '09:00 AM', 'close': '09:00 PM'}));
    });

    test('DoorstepRepository handles HTTP 422 error gracefully', () async {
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
                    'success': false,
                    'message': 'The business name field is required.',
                    'errors': {
                      'business_name': ['The business name field is required.']
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = DoorstepRepositoryImpl(dio: dio);
      const model = DoorstepBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: '',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        workingDays: 'Mon-Sun',
        workingHours: {'open': '09:00 AM', 'close': '09:00 PM'},
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final result = await repo.saveDoorstepDetails(model);
      expect(result.success, isFalse);
      expect(
          result.message, equals('The business name field is required.'));
      expect(result.errors, isNotNull);
      expect(result.errors!['business_name'], isNotNull);
    });

    test('DoorstepRepository provider is available in Riverpod container', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(doorstepRepositoryProvider);
      expect(repo, isA<DoorstepRepository>());
    });
  });
}
