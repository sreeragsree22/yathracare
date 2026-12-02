import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/workshop_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/workshop_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Workshop Business Details Model & Serialization Tests', () {
    test('WorkshopBusinessDetailsModel.fromJson parses exact backend response',
        () {
      final backendResponse = {
        "success": true,
        "message": "Business details saved successfully",
        "data": {
          "id": 4,
          "provider_id": 30,
          "branch_id": "branch_1792730136_616",
          "branch": {
            "id": "branch_1792730136_616",
            "name": "Aluva Highway Sub-Branch",
            "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
            "landmark": "Adjacent to IOCL Fuel Station",
            "latitude": 10.10842,
            "longitude": 76.35621,
            "contact_number": "9447123456",
            "whatsapp_number": "9447123456",
            "working_days": "Mon-Sun",
            "working_hours": "24 Hours",
            "is_primary": false,
            "enabled_service_category_ids": [
              "workshop",
              "towing",
              "tyre_repair"
            ],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T04:35:36.000000Z",
            "updated_at": "2026-10-23T08:38:06.000000Z"
          },
          "business_name": "Antigravity Express Workshop - Aluva",
          "owner_name": "Rajesh Kumar",
          "email": "aluva.workshop@antigravitycare.com",
          "working_days": "Mon-Sun",
          "working_hours": ["08:00 AM - 10:00 PM"],
          "contact_numbers": 9447123456,
          "whatsapp_numbers": 9447123456,
          "contact_number": "9447123456",
          "whatsapp_number": "9447123456",
          "locations": [
            {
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
              "is_primary": true,
              "enabled_service_category_ids": ["taxi_service"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-23T08:38:06.000000Z",
              "updated_at": "2026-10-23T08:38:06.000000Z"
            }
          ],
          "service_radius": "20 km",
          "vehicles_supported": ["Two Wheeler", "Four Wheeler"],
          "brands_supported": [
            "Maruti Suzuki",
            "Hyundai",
            "Tata Motors",
            "Mahindra"
          ],
          "about":
              "Certified high-speed express diagnostic and repair facility at Aluva Bypass.",
          "years_of_experience": 12,
          "customers_served": 4500,
          "payment_methods": ["Cash", "UPI", "Cards"]
        }
      };

      final parsedResponse = WorkshopDetailsResponse.fromJson(backendResponse);

      expect(parsedResponse.success, isTrue);
      expect(parsedResponse.message, 'Business details saved successfully');
      expect(parsedResponse.data, isNotNull);

      final model = parsedResponse.data!;
      expect(model.id, 4);
      expect(model.providerId, 30);
      expect(model.branchId, 'branch_1792730136_616');
      expect(model.businessName, 'Antigravity Express Workshop - Aluva');
      expect(model.ownerName, 'Rajesh Kumar');
      expect(model.email, 'aluva.workshop@antigravitycare.com');
      expect(model.workingDays, 'Mon-Sun');
      expect(model.workingHours, ['08:00 AM - 10:00 PM']);
      expect(model.contactNumber, '9447123456');
      expect(model.whatsappNumber, '9447123456');
      expect(model.serviceRadius, '20 km');
      expect(model.vehiclesSupported, ['Two Wheeler', 'Four Wheeler']);
      expect(model.brandsSupported,
          ['Maruti Suzuki', 'Hyundai', 'Tata Motors', 'Mahindra']);
      expect(model.about, contains('Certified high-speed express'));
      expect(model.yearsOfExperience, 12);
      expect(model.customersServed, 4500);
      expect(model.paymentMethods, ['Cash', 'UPI', 'Cards']);
      expect(model.branch?.name, 'Aluva Highway Sub-Branch');
      expect(model.locations?.length, 1);
    });

    test(
        'toJson produces expected request payload for POST /api/workshop/business-details',
        () {
      const model = WorkshopBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Express Auto Care',
        ownerName: 'Sunil Varma',
        serviceRadius: '15 km',
        vehiclesSupported: ['Two Wheeler', 'Four Wheeler'],
        brandsSupported: ['Honda', 'Toyota'],
        about: 'Premium multi-brand car & bike care.',
        yearsOfExperience: 8,
        customersServed: 3200,
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sat',
        workingHours: ['08:30 AM - 08:30 PM'],
        contactNumber: '9847012345',
        whatsappNumber: '9847012345',
        email: 'sunil@expressauto.com',
      );

      final payload = model.toJson();

      expect(payload['branch_id'], 'branch_1792744686_333');
      expect(payload['business_name'], 'Express Auto Care');
      expect(payload['owner_name'], 'Sunil Varma');
      expect(payload['service_radius'], '15 km');
      expect(payload['vehicles_supported'], ['Two Wheeler', 'Four Wheeler']);
      expect(payload['brands_supported'], ['Honda', 'Toyota']);
      expect(payload['about'], 'Premium multi-brand car & bike care.');
      expect(payload['years_of_experience'], 8);
      expect(payload['customers_served'], 3200);
      expect(payload['payment_methods'], ['Cash', 'UPI']);
      expect(payload['working_days'], 'Mon-Sat');
      expect(payload['working_hours'], ['08:30 AM - 08:30 PM']);
      expect(payload['contact_number'], '9847012345');
      expect(payload['whatsapp_number'], '9847012345');
      expect(payload['email'], 'sunil@expressauto.com');
    });

    test(
        'Defensive parsing handles numeric/list contacts, string working_hours, and nulls',
        () {
      final defensiveJson = {
        "branch": {
          "id": 12345, // numeric id
        },
        "business_name": "Defensive Workshop",
        "contact_numbers": [9876543210, "9876543211"], // mixed list
        "whatsapp_numbers": 9876543210, // number
        "working_hours": "09:00 AM - 07:00 PM", // string instead of list
        "vehicles_supported": null,
        "years_of_experience": "15", // string number
        "customers_served": null,
      };

      final parsed = WorkshopBusinessDetailsModel.fromJson(defensiveJson);

      expect(parsed.branchId, '12345');
      expect(parsed.contactNumber, '9876543210');
      expect(parsed.whatsappNumber, '9876543210');
      expect(parsed.workingHours, ['09:00 AM - 07:00 PM']);
      expect(parsed.vehiclesSupported, isEmpty);
      expect(parsed.yearsOfExperience, 15);
      expect(parsed.customersServed, isNull);
    });

    test(
        'Bi-directional conversion between Workshop and ServiceBusinessDetailsModel',
        () {
      const branch = BranchModel(
        id: 'branch_abc_999',
        name: 'Kalamassery Branch',
        contactNumber: '9111222333',
        whatsappNumber: '9111222333',
        workingDays: 'Mon-Sun',
        workingHours: '08:00 AM - 08:00 PM',
      );

      const serviceDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.workshop,
        categoryTitle: 'Workshop',
        businessName: 'Kalamassery Motors',
        ownerName: 'Anil Kumar',
        serviceArea: '25 km',
        supportedVehicleTypes: ['Two Wheeler', 'Commercial Vehicle'],
        brands: ['Maruti Suzuki', 'Tata Motors'],
        about: 'Trusted repair facility.',
        yearsOfExperience: 10,
        customersServed: 5000,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
        workingDays: 'Mon-Sun',
        workingHours: '08:00 AM - 08:00 PM',
        contactNumbers: ['9111222333'],
        whatsappNumbers: ['9111222333'],
        email: 'anil@kalamassery.com',
      );

      final workshopModel =
          WorkshopBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: branch.id,
        details: serviceDetails,
        branch: branch,
      );

      expect(workshopModel.branchId, 'branch_abc_999');
      expect(workshopModel.businessName, 'Kalamassery Motors');
      expect(workshopModel.serviceRadius, '25 km');
      expect(workshopModel.workingHours, ['08:00 AM - 08:00 PM']);

      final convertedBack = workshopModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.workshop,
        categoryTitle: 'Workshop',
      );

      expect(convertedBack.businessName, 'Kalamassery Motors');
      expect(convertedBack.serviceArea, '25 km');
      expect(convertedBack.contactNumber, '9111222333');
      expect(convertedBack.yearsOfExperience, 10);
      expect(convertedBack.customersServed, 5000);
      expect(convertedBack.brands, ['Maruti Suzuki', 'Tata Motors']);
    });
  });

  group('WorkshopRepository Network Contract Tests', () {
    late Dio testDio;
    late WorkshopRepository repo;

    setUp(() {
      testDio =
          Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      repo = WorkshopRepositoryImpl(dio: testDio);
    });

    test(
        'POST /workshop/business-details sends correct body and uses configured endpoint',
        () async {
      RequestOptions? interceptedRequest;

      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          interceptedRequest = options;
          return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              "success": true,
              "message": "Business details saved successfully",
              "data": {
                "id": 99,
                "branch_id": "branch_1792744686_333",
                "business_name": "Test Express Workshop",
                "owner_name": "Test Owner",
                "service_radius": "20 km",
                "working_days": "Mon-Sun",
                "working_hours": ["09:00 AM - 09:00 PM"],
                "contact_number": "9876543210",
                "whatsapp_number": "9876543210",
                "email": "test@workshop.com"
              }
            },
          ));
        },
      ));

      const payload = WorkshopBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Test Express Workshop',
        ownerName: 'Test Owner',
        serviceRadius: '20 km',
        workingDays: 'Mon-Sun',
        workingHours: ['09:00 AM - 09:00 PM'],
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
        email: 'test@workshop.com',
      );

      final result = await repo.saveWorkshopDetails(payload);

      expect(result.success, isTrue);
      expect(result.message, 'Business details saved successfully');
      expect(result.data?.id, 99);
      expect(result.data?.branchId, 'branch_1792744686_333');

      expect(interceptedRequest, isNotNull);
      expect(interceptedRequest!.path, ApiEndpoints.workshopBusinessDetails);
      expect(interceptedRequest!.method, 'POST');
      expect((interceptedRequest!.data as Map)['branch_id'],
          'branch_1792744686_333');
    });

    test(
        'GET /workshop/business-details passes branch_id query parameter and parses result',
        () async {
      RequestOptions? interceptedRequest;

      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          interceptedRequest = options;
          return handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              "success": true,
              "message": "Workshop details retrieved successfully",
              "data": {
                "id": 4,
                "branch_id": "branch_1792744686_333",
                "business_name": "Aluva Expressway Workshop",
                "owner_name": "Rajesh Kumar",
                "service_radius": "20 km",
                "working_days": "Mon-Sun",
                "working_hours": ["08:00 AM - 10:00 PM"],
                "contact_number": "9447123456",
                "whatsapp_number": "9447123456",
                "email": "aluva@workshop.com",
                "brands_supported": ["Maruti Suzuki", "Hyundai"]
              }
            },
          ));
        },
      ));

      final result = await repo.getWorkshopDetails('branch_1792744686_333');

      expect(result.success, isTrue);
      expect(result.data?.branchId, 'branch_1792744686_333');
      expect(result.data?.businessName, 'Aluva Expressway Workshop');
      expect(result.data?.brandsSupported, contains('Maruti Suzuki'));

      expect(interceptedRequest, isNotNull);
      expect(interceptedRequest!.path, ApiEndpoints.workshopBusinessDetails);
      expect(interceptedRequest!.method, 'GET');
      expect(interceptedRequest!.queryParameters['branch_id'],
          'branch_1792744686_333');
    });

    test(
        'GET /workshop/business-details handles 404 gracefully without throwing',
        () async {
      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          return handler.reject(DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: {
                "success": false,
                "message": "No business details found for this branch"
              },
            ),
          ));
        },
      ));

      final result = await repo.getWorkshopDetails('branch_new_unconfigured');

      expect(result.success, isFalse);
      expect(result.data, isNull);
      expect(result.message, contains('No saved details'));
    });
  });

  group('Multiple Branches State Isolation Tests', () {
    test(
        'Separate branches maintain independent workshop details in perServiceBusinessDetailsProvider',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      // Branch 1 details
      const b1Details = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.workshop,
        categoryTitle: 'Workshop',
        businessName: 'Kochi Main Workshop',
        ownerName: 'Suresh',
        serviceArea: '15 km',
        brands: ['Honda', 'Toyota'],
        workingHours: '09:00 AM - 06:00 PM',
      );
      notifier.updateDetails(
        ServiceIdentifiers.workshop,
        b1Details,
        branchId: 'branch_1792744686_333',
        isManuallyEdited: true,
      );

      // Branch 2 details
      const b2Details = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.workshop,
        categoryTitle: 'Workshop',
        businessName: 'Aluva Sub-Branch Workshop',
        ownerName: 'Rajesh',
        serviceArea: '25 km',
        brands: ['Tata Motors', 'Mahindra'],
        workingHours: '24 Hours',
      );
      notifier.updateDetails(
        ServiceIdentifiers.workshop,
        b2Details,
        branchId: 'branch_1792730136_616',
        isManuallyEdited: true,
      );

      final stateMap = container.read(perServiceBusinessDetailsProvider);

      final branch1Retrieved =
          stateMap['branch_1792744686_333:${ServiceIdentifiers.workshop}'];
      final branch2Retrieved =
          stateMap['branch_1792730136_616:${ServiceIdentifiers.workshop}'];

      expect(branch1Retrieved?.businessName, 'Kochi Main Workshop');
      expect(branch1Retrieved?.serviceArea, '15 km');
      expect(branch1Retrieved?.brands, ['Honda', 'Toyota']);

      expect(branch2Retrieved?.businessName, 'Aluva Sub-Branch Workshop');
      expect(branch2Retrieved?.serviceArea, '25 km');
      expect(branch2Retrieved?.brands, ['Tata Motors', 'Mahindra']);
    });
  });
}
