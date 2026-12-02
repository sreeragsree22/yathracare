import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/towing_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/towing_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Towing Business Details Model & Serialization Tests', () {
    test(
        'TowingBusinessDetailsModel.fromJson parses exact verified backend response',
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
            "updated_at": "2026-10-24T08:38:07.000000Z"
          },
          "business_name": "Kerala Towing Services",
          "owner_name": "John Davis",
          "email": "example123@gmail.com",
          "working_days": "Mon-Sun",
          "working_hours": {"open": "06:00 AM", "close": "10:00 PM"},
          "contact_numbers": ["7559811652"],
          "whatsapp_numbers": ["7559811652"],
          "contact_number": "7559811652",
          "whatsapp_number": "7559811652",
          "locations": [
            {
              "id": "branch_1792831087_100",
              "name": "Main Branch",
              "address": "123, MG Road, Kochi, Kerala- 682016",
              "landmark": "",
              "latitude": 9.9312,
              "longitude": 76.2673,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "09:00 AM - 09:00 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["workshop"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-24T08:38:07.000000Z",
              "updated_at": "2026-10-24T08:38:07.000000Z"
            }
          ],
          "branches": [
            {
              "id": "branch_1792831087_100",
              "name": "Main Branch",
              "address": "123, MG Road, Kochi, Kerala- 682016",
              "landmark": "",
              "latitude": 9.9312,
              "longitude": 76.2673,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "09:00 AM - 09:00 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["workshop"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-24T08:38:07.000000Z",
              "updated_at": "2026-10-24T08:38:07.000000Z"
            }
          ],
          "valid_commercial_towing_license": true,
          "fully_insured_transit_service": true,
          "live_support_24x7": true,
          "no_hidden_charges_guarantee": true
        }
      };

      final response = TowingDetailsResponse.fromJson(backendResponse);
      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final model = response.data!;
      expect(model.id, equals(2));
      expect(model.providerId, equals(30));
      // Ensures the requested branch ID is preserved and not overwritten with a location ID
      expect(model.branchId, equals('branch_1792744686_333'));
      expect(model.businessName, equals('Kerala Towing Services'));
      expect(model.ownerName, equals('John Davis'));
      expect(model.email, equals('example123@gmail.com'));
      expect(model.workingDays, equals('Mon-Sun'));
      expect(model.workingHours,
          equals({'open': '06:00 AM', 'close': '10:00 PM'}));
      expect(model.contactNumber, equals('7559811652'));
      expect(model.whatsappNumber, equals('7559811652'));
      expect(model.validCommercialTowingLicense, isTrue);
      expect(model.fullyInsuredTransitService, isTrue);
      expect(model.liveSupport24x7, isTrue);
      expect(model.noHiddenChargesGuarantee, isTrue);
      expect(model.branch, isNotNull);
      expect(model.branch!.id, equals('branch_1792744686_333'));
    });

    test('TowingBusinessDetailsModel.toJson matches confirmed POST payload',
        () {
      const model = TowingBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Kerala Towing Services',
        ownerName: 'John Davis',
        name: 'Kochi Towing Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Station',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: {
          'open': '06:00 AM',
          'close': '10:00 PM',
        },
        isPrimary: false,
        enabledServiceCategoryIds: ['towing'],
        about: 'Reliable towing and roadside assistance services.',
        yearsOfExperience: 5,
        validCommercialTowingLicense: true,
        fullyInsuredTransitService: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
        paymentMethods: [
          'Cash',
          'UPI',
          'Cards',
        ],
      );

      final json = model.toJson();
      expect(json['branch_id'], equals('branch_1792744686_333'));
      expect(json['business_name'], equals('Kerala Towing Services'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['name'], equals('Kochi Towing Branch'));
      expect(json['address'], equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(json['landmark'], equals('Near Metro Station'));
      expect(json['latitude'], equals(9.9312));
      expect(json['longitude'], equals(76.2673));
      expect(json['contact_number'], equals('7559811652'));
      expect(json['whatsapp_number'], equals('7559811652'));
      expect(json['email'], equals('example123@gmail.com'));
      expect(json['working_days'], equals('Mon-Sun'));
      expect(json['working_hours'],
          equals({'open': '06:00 AM', 'close': '10:00 PM'}));
      expect(json['is_primary'], isFalse);
      expect(json['enabled_service_category_ids'], equals(['towing']));
      expect(json['about'],
          equals('Reliable towing and roadside assistance services.'));
      expect(json['years_of_experience'], equals(5));
      expect(json['valid_commercial_towing_license'], isTrue);
      expect(json['fully_insured_transit_service'], isTrue);
      expect(json['live_support_24x7'], isTrue);
      expect(json['no_hidden_charges_guarantee'], isTrue);
      expect(
          json['payment_methods'],
          equals([
            'Cash',
            'UPI',
            'Cards',
          ]));
    });

    test('parseWorkingHours splits string intervals correctly', () {
      final parsed =
          TowingBusinessDetailsModel.parseWorkingHours('06:00 AM - 10:00 PM');
      expect(parsed['open'], equals('06:00 AM'));
      expect(parsed['close'], equals('10:00 PM'));

      final parsedCustom =
          TowingBusinessDetailsModel.parseWorkingHours('08:00 AM - 08:00 PM');
      expect(parsedCustom['open'], equals('08:00 AM'));
      expect(parsedCustom['close'], equals('08:00 PM'));

      final fallback = TowingBusinessDetailsModel.parseWorkingHours('24 Hours');
      expect(fallback['open'], equals('06:00 AM'));
      expect(fallback['close'], equals('10:00 PM'));
    });

    test(
        'fromServiceBusinessDetails converts form state properly with fallback logic',
        () {
      const branch = BranchModel(
        id: 'branch_1792744686_333',
        name: 'Kochi Towing Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Station',
        latitude: 9.9312,
        longitude: 76.2673,
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
        enabledServiceCategoryIds: {'towing'},
      );

      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.towing,
        categoryTitle: 'Towing Service',
        businessName: 'Kerala Towing Services',
        ownerName: 'John Davis',
        contactNumbers: ['7559811652'],
        whatsappNumbers: ['7559811652'],
        email: 'example123@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
        about: 'Reliable towing and roadside assistance services.',
        yearsOfExperience: 5,
        isLicensed: true,
        isInsured: true,
        has24x7LiveSupport: true,
        noHiddenCharges: true,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
      );

      final payload = TowingBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_1792744686_333',
        details: formDetails,
        branch: branch,
      );

      expect(payload.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('Kerala Towing Services'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.name, equals('Kochi Towing Branch'));
      expect(payload.address, equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.landmark, equals('Near Metro Station'));
      expect(payload.latitude, equals(9.9312));
      expect(payload.longitude, equals(76.2673));
      expect(payload.about,
          equals('Reliable towing and roadside assistance services.'));
      expect(payload.yearsOfExperience, equals(5));
      expect(payload.validCommercialTowingLicense, isTrue);
      expect(payload.fullyInsuredTransitService, isTrue);
      expect(payload.liveSupport24x7, isTrue);
      expect(payload.noHiddenChargesGuarantee, isTrue);
      expect(payload.paymentMethods, equals(['Cash', 'UPI', 'Cards']));
      expect(payload.workingHours,
          equals({'open': '06:00 AM', 'close': '10:00 PM'}));
    });

    test(
        'toServiceBusinessDetailsModel maps back to presentation layer state and preserves fallback fields',
        () {
      const model = TowingBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Kerala Towing Services',
        ownerName: 'John Davis',
        name: 'Kochi Towing Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Station',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: {'open': '06:00 AM', 'close': '10:00 PM'},
        validCommercialTowingLicense: true,
        fullyInsuredTransitService: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
      );

      const fallback = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.towing,
        categoryTitle: 'Towing Service',
        paymentMethods: ['Cash', 'UPI', 'Cards'],
        about: 'Custom towing about text',
        yearsOfExperience: 7,
      );

      final formState = model.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.towing,
        categoryTitle: 'Towing Service',
        fallback: fallback,
      );

      expect(formState.categoryId, equals(ServiceIdentifiers.towing));
      expect(formState.businessName, equals('Kerala Towing Services'));
      expect(formState.ownerName, equals('John Davis'));
      expect(formState.workingHours, equals('06:00 AM - 10:00 PM'));
      expect(formState.isLicensed, isTrue);
      expect(formState.isInsured, isTrue);
      expect(formState.has24x7LiveSupport, isTrue);
      expect(formState.noHiddenCharges, isTrue);
      // Fallback fields preserved when not in API response
      expect(formState.paymentMethods, equals(['Cash', 'UPI', 'Cards']));
      expect(formState.about, equals('Custom towing about text'));
      expect(formState.yearsOfExperience, equals(7));
      expect(formState.isManuallyEdited, isTrue);
    });
  });

  group('TowingRepository POST Implementation Tests', () {
    test(
        'TowingRepository.saveTowingDetails submits POST request with correct URL and body',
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
                    'business_name': 'Kerala Towing Services',
                    'owner_name': 'John Davis',
                    'email': 'example123@gmail.com',
                    'working_days': 'Mon-Sun',
                    'working_hours': {
                      'open': '06:00 AM',
                      'close': '10:00 PM',
                    },
                    'contact_number': '7559811652',
                    'whatsapp_number': '7559811652',
                    'valid_commercial_towing_license': true,
                    'fully_insured_transit_service': true,
                    'live_support_24x7': true,
                    'no_hidden_charges_guarantee': true,
                  },
                },
              ),
            );
          },
        ),
      );

      final repo = TowingRepositoryImpl(dio: dio);
      const model = TowingBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Kerala Towing Services',
        ownerName: 'John Davis',
        name: 'Kochi Towing Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Station',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: {'open': '06:00 AM', 'close': '10:00 PM'},
        validCommercialTowingLicense: true,
        fullyInsuredTransitService: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
      );

      final result = await repo.saveTowingDetails(model);

      expect(result.success, isTrue);
      expect(result.message, equals('Business details saved successfully'));
      expect(capturedOptions.method, equals('POST'));
      expect(capturedOptions.path, equals(ApiEndpoints.towingBusinessDetails));
      expect((capturedOptions.data as Map)['branch_id'],
          equals('branch_1792744686_333'));
      expect((capturedOptions.data as Map)['business_name'],
          equals('Kerala Towing Services'));
      expect((capturedOptions.data as Map)['working_hours'],
          equals({'open': '06:00 AM', 'close': '10:00 PM'}));
      expect((capturedOptions.data as Map)['valid_commercial_towing_license'],
          isTrue);
      expect((capturedOptions.data as Map)['payment_methods'],
          equals(['Cash', 'UPI', 'Cards']));
    });

    test('TowingRepository handles HTTP 422 error gracefully', () async {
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

      final repo = TowingRepositoryImpl(dio: dio);
      const model = TowingBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: '',
        ownerName: 'John Davis',
        name: 'Kochi Towing Branch',
        address: '123, MG Road',
        landmark: '',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
        workingDays: 'Mon-Sun',
        workingHours: {'open': '06:00 AM', 'close': '10:00 PM'},
      );

      final result = await repo.saveTowingDetails(model);
      expect(result.success, isFalse);
      expect(
          result.message, equals('The business name field is required.'));
      expect(result.errors, isNotNull);
      expect(result.errors!['business_name'], isNotNull);
    });

    test('TowingRepository provider is available in Riverpod container', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(towingRepositoryProvider);
      expect(repo, isA<TowingRepository>());
    });
  });
}
