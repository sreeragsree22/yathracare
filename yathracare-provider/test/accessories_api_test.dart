import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/accessories_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/accessories_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Accessories Business Details Model & Serialization Tests', () {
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
          "enabled_service_category_ids": ["accessories"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-23T08:38:06.000000Z",
          "updated_at": "2026-10-27T06:47:08.000000Z"
        },
        "business_name": "ABC Accessories Motors",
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
            "enabled_service_category_ids": ["accessories"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T06:47:08.000000Z"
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
            "enabled_service_category_ids": ["accessories"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T06:47:08.000000Z"
          }
        ],
        "service_radius": "10km",
        "vehicles_supported": [
          "Two Wheeler / Bike",
          "Four Wheeler / Car",
          "Three Wheeler / Auto",
          "Commercial Vehicle",
          "Heavy Vehicle (Bus / Truck)",
          "Electric Vehicle (EV)"
        ],
        "brands_supported": ["Maruti Suzuki", "Hyundai"],
        "about": "Description about Accessories services",
        "years_of_experience": 5
      }
    };

    test('AccessoriesDetailsResponse.fromJson parses complete response safely',
        () {
      final response = AccessoriesDetailsResponse.fromJson(sampleResponseJson);
      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 2);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792744686_333');
      expect(data.businessName, 'ABC Accessories Motors');
      expect(data.ownerName, 'John Davis');
      expect(data.email, 'example@gmail.com');
      expect(data.workingDays, 'mon');
      expect(data.workingHours, '09:00 - 21:00');
      expect(data.contactNumber, '+919876543210');
      expect(data.whatsappNumber, '+919876543210');
      expect(data.serviceRadius, '10km');
      expect(data.about, 'Description about Accessories services');
      expect(data.yearsOfExperience, 5);

      expect(data.vehiclesSupported.length, 6);
      expect(data.vehiclesSupported, contains('Two Wheeler / Bike'));
      expect(data.vehiclesSupported, contains('Electric Vehicle (EV)'));

      expect(data.brandsSupported.length, 2);
      expect(data.brandsSupported, contains('Maruti Suzuki'));
      expect(data.brandsSupported, contains('Hyundai'));

      expect(data.locations.length, 1);
      expect(data.locations.first.address, '123, MG Road, Kochi');
      expect(data.locations.first.landmark, 'Near Metro');
      expect(data.locations.first.isPrimary, isTrue);

      expect(data.branches.length, 1);
      expect(data.branches.first.id, 'branch_1792744686_333');
      expect(data.branches.first.workingDays, 'Mon-Sun');
    });

    test(
        'AccessoriesBusinessDetailsModel.toJson matches exact API request contract',
        () {
      const model = AccessoriesBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Accessories Motors',
        ownerName: 'John Davis',
        locations: [
          AccessoriesLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        vehiclesSupported: [
          'Two Wheeler / Bike',
          'Four Wheeler / Car',
          'Three Wheeler / Auto',
          'Commercial Vehicle',
          'Heavy Vehicle (Bus / Truck)',
          'Electric Vehicle (EV)',
        ],
        brandsSupported: [
          'Maruti Suzuki',
          'Hyundai',
        ],
        about: 'Description about Accessories services',
        yearsOfExperience: 5,
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final json = model.toJson();

      // Check all required keys exist
      expect(json['business_name'], 'ABC Accessories Motors');
      expect(json['owner_name'], 'John Davis');
      expect(json['service_radius'], '10km');
      expect(json['about'], 'Description about Accessories services');
      expect(json['years_of_experience'], 5);
      expect(json['working_days'], 'mon');
      expect(json['working_hours'], '09:00 - 21:00');
      expect(json['contact_number'], '+919876543210');
      expect(json['whatsapp_number'], '+919876543210');
      expect(json['email'], 'example@gmail.com');

      // Check vehicles_supported list
      expect(json['vehicles_supported'], isA<List>());
      expect(
          (json['vehicles_supported'] as List), contains('Two Wheeler / Bike'));

      // Check brands_supported list
      expect(json['brands_supported'], isA<List>());
      expect((json['brands_supported'] as List), contains('Maruti Suzuki'));
      expect((json['brands_supported'] as List), contains('Hyundai'));

      // Check locations
      expect(json['locations'], isA<List>());
      final locList = json['locations'] as List;
      expect(locList.length, 1);
      final loc = locList.first as Map<String, dynamic>;
      expect(loc['address'], '123, MG Road, Kochi');
      expect(loc['landmark'], 'Near Metro');
      expect(loc['is_primary'], isTrue);

      // Verify branch_id is preserved for multi-branch backend mapping
      expect(json['branch_id'], 'branch_1792744686_333');
      expect(json.containsKey('provider_id'), isFalse);
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('languages'), isFalse);
      expect(json.containsKey('languages_known'), isFalse);
    });

    test(
        'AccessoriesBusinessDetailsModel.fromServiceBusinessDetails builds model correctly from UI state',
        () {
      const details = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.accessories,
        categoryTitle: 'Accessories',
        businessName: 'ABC Accessories Motors',
        ownerName: 'John Davis',
        address: '123, MG Road, Kochi',
        landmark: 'Near Metro',
        serviceArea: '10km',
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumbers: ['+919876543210'],
        whatsappNumbers: ['+919876543210'],
        email: 'example@gmail.com',
        about: 'Description about Accessories services',
        yearsOfExperience: 5,
        supportedVehicleTypes: [
          'Two Wheeler / Bike',
          'Four Wheeler / Car',
        ],
        brands: [
          'Maruti Suzuki',
          'Hyundai',
        ],
      );

      const branch = BranchModel(
        id: 'branch_1792744686_333',
        name: 'Main Branch',
        address: '123, MG Road, Kochi',
        landmark: 'Near Metro',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 - 21:00',
        isPrimary: true,
      );

      final model = AccessoriesBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_1792744686_333',
        details: details,
        branch: branch,
      );

      expect(model.branchId, 'branch_1792744686_333');
      expect(model.businessName, 'ABC Accessories Motors');
      expect(model.ownerName, 'John Davis');
      expect(model.serviceRadius, '10km');
      expect(model.vehiclesSupported,
          ['Two Wheeler / Bike', 'Four Wheeler / Car']);
      expect(model.brandsSupported, ['Maruti Suzuki', 'Hyundai']);
      expect(model.about, 'Description about Accessories services');
      expect(model.yearsOfExperience, 5);
      expect(model.workingDays, 'mon');
      expect(model.workingHours, '09:00 - 21:00');
      expect(model.contactNumber, '+919876543210');
      expect(model.whatsappNumber, '+919876543210');
      expect(model.email, 'example@gmail.com');
      expect(model.locations.length, 1);
      expect(model.locations.first.address, '123, MG Road, Kochi');
      expect(model.locations.first.isPrimary, isTrue);
    });

    test(
        'AccessoriesBusinessDetailsModel.toServiceBusinessDetailsModel maps back to UI state correctly',
        () {
      final response = AccessoriesDetailsResponse.fromJson(sampleResponseJson);
      final backendModel = response.data!;

      final uiModel = backendModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.accessories,
        categoryTitle: 'Accessories',
      );

      expect(uiModel.categoryId, ServiceIdentifiers.accessories);
      expect(uiModel.businessName, 'ABC Accessories Motors');
      expect(uiModel.ownerName, 'John Davis');
      expect(uiModel.address, '123, MG Road, Kochi');
      expect(uiModel.landmark, 'Near Metro');
      expect(uiModel.serviceArea, '10km');
      expect(uiModel.workingDays, 'mon');
      expect(uiModel.workingHours, '09:00 - 21:00');
      expect(uiModel.contactNumber, '+919876543210');
      expect(uiModel.whatsappNumber, '+919876543210');
      expect(uiModel.email, 'example@gmail.com');
      expect(uiModel.about, 'Description about Accessories services');
      expect(uiModel.yearsOfExperience, 5);
      expect(uiModel.supportedVehicleTypes.length, 6);
      expect(uiModel.brands.length, 2);
      expect(uiModel.brands, contains('Maruti Suzuki'));
      expect(uiModel.brands, contains('Hyundai'));
    });
  });

  group('AccessoriesRepository Dio Integration Tests', () {
    late Dio dio;
    late AccessoriesRepository repository;

    final successResponseBody = {
      "success": true,
      "message": "Business details saved successfully",
      "data": {
        "id": 2,
        "provider_id": 30,
        "branch_id": "branch_1792744686_333",
        "business_name": "ABC Accessories Motors",
        "owner_name": "John Davis",
        "email": "example@gmail.com",
        "working_days": "mon",
        "working_hours": "09:00 - 21:00",
        "contact_number": "+919876543210",
        "whatsapp_number": "+919876543210",
        "address": "123, MG Road, Kochi",
        "landmark": "Near Metro",
        "service_radius": "10km",
        "vehicles_supported": [
          "Two Wheeler / Bike",
          "Four Wheeler / Car",
        ],
        "brands_supported": [
          "Maruti Suzuki",
          "Hyundai",
        ],
        "about": "Description about Accessories services",
        "years_of_experience": 5,
        "locations": [],
        "branches": [],
      }
    };

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      repository = AccessoriesRepositoryImpl(dio: dio);
    });

    test(
        'saveAccessoriesDetails submits POST request and parses success response',
        () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.accessoriesBusinessDetails);
            expect(options.method, 'POST');

            final body = options.data as Map<String, dynamic>;
            expect(body['business_name'], 'ABC Accessories Motors');
            expect(body['owner_name'], 'John Davis');
            expect(body['service_radius'], '10km');
            expect(body['about'], 'Description about Accessories services');
            expect(body['years_of_experience'], 5);
            expect(body['vehicles_supported'], isA<List>());
            expect(body['brands_supported'], isA<List>());
            expect(body['working_days'], 'mon');

            return handler.resolve(
              Response(
                requestOptions: options,
                data: successResponseBody,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      const requestModel = AccessoriesBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Accessories Motors',
        ownerName: 'John Davis',
        locations: [
          AccessoriesLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        serviceRadius: '10km',
        vehiclesSupported: ['Two Wheeler / Bike', 'Four Wheeler / Car'],
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        about: 'Description about Accessories services',
        yearsOfExperience: 5,
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final result = await repository.saveAccessoriesDetails(requestModel);

      expect(result.success, isTrue);
      expect(result.message, 'Business details saved successfully');
      expect(result.data, isNotNull);
      expect(result.data!.branchId, 'branch_1792744686_333');
      expect(result.data!.businessName, 'ABC Accessories Motors');
      expect(result.data!.brandsSupported, contains('Maruti Suzuki'));
    });

    test('saveAccessoriesDetails handles 422 error response gracefully',
        () async {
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
                      "business_name": ["The business name field is required."],
                      "email": ["The email must be a valid email address."]
                    }
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      const requestModel = AccessoriesBusinessDetailsModel(
        businessName: '',
        ownerName: 'John Davis',
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'invalid-email',
      );

      final result = await repository.saveAccessoriesDetails(requestModel);

      expect(result.success, isFalse);
      expect(result.message, contains('The given data was invalid.'));
      expect(result.errors, isNotNull);
      expect(result.errors?['business_name'],
          contains('The business name field is required.'));
    });

    test(
        'getAccessoriesDetails sends GET request with branch_id query parameter',
        () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.accessoriesBusinessDetails);
            expect(options.method, 'GET');
            expect(
                options.queryParameters['branch_id'], 'branch_1792744686_333');

            return handler.resolve(
              Response(
                requestOptions: options,
                data: successResponseBody,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      final result =
          await repository.getAccessoriesDetails('branch_1792744686_333');

      expect(result.success, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.branchId, 'branch_1792744686_333');
    });

    test('accessoriesRepositoryProvider provides instance via Riverpod', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(accessoriesRepositoryProvider);
      expect(repo, isA<AccessoriesRepository>());
    });
  });
}
