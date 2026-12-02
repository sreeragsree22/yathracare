import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/fuel_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/fuel_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Fuel Business Details Model & Serialization Tests', () {
    test(
        'FuelBusinessDetailsModel.fromJson parses exact verified backend response',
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
            "is_primary": true,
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
            "updated_at": "2026-10-23T10:02:55.000000Z"
          },
          "business_name": "ABC Fuel Station",
          "owner_name": "John Davis",
          "email": "example123@gmail.com",
          "working_days": "Mon-Sun",
          "working_hours": ["06:00 AM - 10:00 PM"],
          "contact_numbers": ["7559811652"],
          "whatsapp_numbers": ["7559811652"],
          "contact_number": "7559811652",
          "whatsapp_number": "7559811652",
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
              "updated_at": "2026-10-23T10:02:55.000000Z"
            }
          ],
          "branches": [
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
              "updated_at": "2026-10-23T10:02:55.000000Z"
            }
          ],
          "fuel_types": ["Petrol", "Diesel"],
          "station_amenities": ["Air Filling", "Restroom", "Drinking Water"],
          "station_highlights": ["24/7 Service", "Digital Payments"],
          "pre_order_fuel_available": true
        }
      };

      final parsedResponse = FuelDetailsResponse.fromJson(backendResponse);

      expect(parsedResponse.success, isTrue);
      expect(parsedResponse.message, 'Business details saved successfully');
      expect(parsedResponse.data, isNotNull);

      final model = parsedResponse.data!;
      expect(model.id, 2);
      expect(model.providerId, 30);
      expect(model.branchId, 'branch_1792744686_333');
      expect(model.businessName, 'ABC Fuel Station');
      expect(model.ownerName, 'John Davis');
      expect(model.email, 'example123@gmail.com');
      expect(model.workingDays, 'Mon-Sun');
      expect(model.workingHours, ['06:00 AM - 10:00 PM']);
      expect(model.contactNumber, '7559811652');
      expect(model.whatsappNumber, '7559811652');
      expect(model.fuelTypes, ['Petrol', 'Diesel']);
      expect(model.stationAmenities,
          ['Air Filling', 'Restroom', 'Drinking Water']);
      expect(model.stationHighlights, ['24/7 Service', 'Digital Payments']);
      expect(model.preOrderFuelAvailable, isTrue);
      expect(model.branch?.name, 'Main Branch');
      expect(model.locations?.length, 1);
      expect(model.branches?.length, 1);
    });

    test(
        'toJson serializes to the exact POST request payload expected by server',
        () {
      const model = FuelBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Fuel Station',
        ownerName: 'John Davis',
        serviceRadius: '20 km',
        fuelTypes: ['Petrol', 'Diesel'],
        stationAmenities: ['Air Filling', 'Restroom', 'Drinking Water'],
        stationHighlights: ['24/7 Service', 'Digital Payments'],
        preOrderFuelAvailable: true,
        about: 'Fuel station providing petrol and diesel services.',
        yearsOfExperience: 5,
        customersServed: 1200,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
        workingDays: 'Mon-Sun',
        workingHours: ['06:00 AM - 10:00 PM'],
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json['branch_id'], 'branch_1792744686_333');
      expect(json['business_name'], 'ABC Fuel Station');
      expect(json['owner_name'], 'John Davis');
      expect(json['service_radius'], '20 km');
      expect(json['fuel_types'], ['Petrol', 'Diesel']);
      expect(json['station_amenities'],
          ['Air Filling', 'Restroom', 'Drinking Water']);
      expect(json['station_highlights'], ['24/7 Service', 'Digital Payments']);
      expect(json['pre_order_fuel_available'], isTrue);
      expect(
          json['about'], 'Fuel station providing petrol and diesel services.');
      expect(json['years_of_experience'], 5);
      expect(json['customers_served'], 1200);
      expect(json['payment_methods'], ['Cash', 'UPI', 'Cards']);
      expect(json['working_days'], 'Mon-Sun');
      expect(json['working_hours'], ['06:00 AM - 10:00 PM']);
      expect(json['contact_number'], '7559811652');
      expect(json['whatsapp_number'], '7559811652');
      expect(json['email'], 'example123@gmail.com');
    });

    test('Defensively parses contact numbers and null values safely', () {
      final json = {
        "branch_id": 9999,
        "contact_numbers": ["9876543210"],
        "whatsapp_numbers": null,
        "working_hours": "08:00 AM - 08:00 PM",
        "pre_order_fuel_available": "true",
        "years_of_experience": "7",
      };

      final model = FuelBusinessDetailsModel.fromJson(json);

      expect(model.branchId, '9999');
      expect(model.contactNumber, '9876543210');
      expect(model.whatsappNumber, '');
      expect(model.whatsappNumber, isNot('null'));
      expect(model.workingHours, ['08:00 AM - 08:00 PM']);
      expect(model.preOrderFuelAvailable, isTrue);
      expect(model.yearsOfExperience, 7);
    });

    test(
        'toServiceBusinessDetailsModel and fromServiceBusinessDetails map correctly',
        () {
      const fuelModel = FuelBusinessDetailsModel(
        branchId: 'branch_abc_123',
        businessName: 'Green Energy Fuel Station',
        ownerName: 'Sarah Jenkins',
        serviceRadius: '15 km',
        fuelTypes: ['Petrol', 'Diesel', 'CNG'],
        stationAmenities: ['Restroom', 'EV Air'],
        stationHighlights: ['Eco Friendly'],
        preOrderFuelAvailable: true,
        about: 'Clean fuel and top convenience.',
        yearsOfExperience: 8,
        customersServed: 3200,
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sat',
        workingHours: ['06:00 AM - 11:00 PM'],
        contactNumber: '9123456789',
        whatsappNumber: '9123456789',
        email: 'greenfuel@station.com',
      );

      final serviceDetails = fuelModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.fuel,
        categoryTitle: 'Fuel Delivery',
      );

      expect(serviceDetails.categoryId, ServiceIdentifiers.fuel);
      expect(serviceDetails.businessName, 'Green Energy Fuel Station');
      expect(serviceDetails.ownerName, 'Sarah Jenkins');
      expect(serviceDetails.availableFuelTypes, ['Petrol', 'Diesel', 'CNG']);
      expect(serviceDetails.amenities, ['Restroom', 'EV Air']);
      expect(serviceDetails.stationHighlights, ['Eco Friendly']);
      expect(serviceDetails.reorderFuelAvailable, isTrue);
      expect(serviceDetails.yearsOfExperience, 8);
      expect(serviceDetails.customersServed, 3200);
      expect(serviceDetails.contactNumbers, ['9123456789']);

      // Convert back
      final recreated = FuelBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_abc_123',
        details: serviceDetails,
      );

      expect(recreated.branchId, 'branch_abc_123');
      expect(recreated.businessName, 'Green Energy Fuel Station');
      expect(recreated.fuelTypes, ['Petrol', 'Diesel', 'CNG']);
      expect(recreated.stationAmenities, ['Restroom', 'EV Air']);
      expect(recreated.preOrderFuelAvailable, isTrue);
      expect(recreated.yearsOfExperience, 8);
      expect(recreated.customersServed, 3200);
    });
  });

  group('Fuel Repository Dio Mock Integration Tests', () {
    test('saveFuelDetails successfully posts to /fuel/business-details',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.fuelBusinessDetails);
            expect(options.method, 'POST');
            final data = options.data as Map<String, dynamic>;
            expect(data['branch_id'], 'branch_fuel_999');
            expect(data['business_name'], 'Speedy Fuel Station');
            expect(data['pre_order_fuel_available'], isTrue);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Business details saved successfully",
                  "data": {
                    "id": 10,
                    "branch_id": "branch_fuel_999",
                    "business_name": "Speedy Fuel Station",
                    "fuel_types": ["Petrol", "Diesel"],
                    "pre_order_fuel_available": true
                  }
                },
              ),
            );
          },
        ),
      );

      final repository = FuelRepositoryImpl(dio: dio);

      const requestPayload = FuelBusinessDetailsModel(
        branchId: 'branch_fuel_999',
        businessName: 'Speedy Fuel Station',
        ownerName: 'Alex Mercer',
        serviceRadius: '25 km',
        fuelTypes: ['Petrol', 'Diesel'],
        stationAmenities: ['Restroom'],
        stationHighlights: ['24/7'],
        preOrderFuelAvailable: true,
        about: 'Fast fuel service',
        workingDays: 'Mon-Sun',
        workingHours: ['06:00 AM - 10:00 PM'],
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
        email: 'speedy@fuel.com',
      );

      final response = await repository.saveFuelDetails(requestPayload);

      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data?.id, 10);
      expect(response.data?.branchId, 'branch_fuel_999');
    });

    test('getFuelDetails passes branch_id query parameter and parses result',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.fuelBusinessDetails);
            expect(options.method, 'GET');
            expect(options.queryParameters['branch_id'], 'branch_fuel_999');

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Business details fetched successfully",
                  "data": {
                    "id": 10,
                    "branch_id": "branch_fuel_999",
                    "business_name": "Speedy Fuel Station",
                    "fuel_types": ["Petrol", "Diesel"],
                    "station_amenities": ["Air Filling", "Restroom"],
                    "station_highlights": ["24/7 Service"],
                    "pre_order_fuel_available": true
                  }
                },
              ),
            );
          },
        ),
      );

      final repository = FuelRepositoryImpl(dio: dio);
      final response = await repository.getFuelDetails('branch_fuel_999');

      expect(response.success, isTrue);
      expect(response.message, 'Business details fetched successfully');
      expect(response.data?.branchId, 'branch_fuel_999');
      expect(response.data?.fuelTypes, ['Petrol', 'Diesel']);
      expect(response.data?.preOrderFuelAvailable, isTrue);
    });

    test('getFuelDetails handles 404 cleanly as empty state for new branches',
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
                  statusCode: 404,
                  data: {"message": "No business details found"},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repository = FuelRepositoryImpl(dio: dio);
      final response = await repository.getFuelDetails('brand_new_branch_123');

      expect(response.success, isFalse);
      expect(response.message, 'No saved details found for this branch');
      expect(response.data, isNull);
    });

    test('saveFuelDetails captures server validation errors', () async {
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
                    "message": "Validation failed",
                    "errors": {
                      "fuel_types": ["The fuel types field is required."]
                    }
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repository = FuelRepositoryImpl(dio: dio);
      const invalidPayload = FuelBusinessDetailsModel(
        branchId: 'branch_fuel_999',
        businessName: '',
        ownerName: '',
        serviceRadius: '',
        workingDays: '',
        workingHours: [],
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final response = await repository.saveFuelDetails(invalidPayload);

      expect(response.success, isFalse);
      expect(response.message, 'Validation failed');
      expect(response.errors?['fuel_types'], isNotNull);
    });
  });

  group('Branch Isolation & Multi-Branch State Tests', () {
    test('Different branches maintain isolated Fuel details in Riverpod state',
        () {
      final container = ProviderContainer();
      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      final branch1Details = notifier
          .getDetails('fuel', 'Fuel Delivery', branchId: 'branch_1')
          .copyWith(
            businessName: 'Main City Fuel Hub',
            availableFuelTypes: ['Petrol', 'Diesel'],
            reorderFuelAvailable: true,
          );
      notifier.updateDetails('fuel', branch1Details, branchId: 'branch_1');

      final branch2Details = notifier
          .getDetails('fuel', 'Fuel Delivery', branchId: 'branch_2')
          .copyWith(
            businessName: 'Highway Sub-Station Fuel',
            availableFuelTypes: ['Diesel', 'CNG'],
            reorderFuelAvailable: false,
          );
      notifier.updateDetails('fuel', branch2Details, branchId: 'branch_2');

      final state = container.read(perServiceBusinessDetailsProvider);

      expect(state['branch_1:fuel']?.businessName, 'Main City Fuel Hub');
      expect(state['branch_1:fuel']?.availableFuelTypes, ['Petrol', 'Diesel']);
      expect(state['branch_1:fuel']?.reorderFuelAvailable, isTrue);

      expect(state['branch_2:fuel']?.businessName, 'Highway Sub-Station Fuel');
      expect(state['branch_2:fuel']?.availableFuelTypes, ['Diesel', 'CNG']);
      expect(state['branch_2:fuel']?.reorderFuelAvailable, isFalse);
    });
  });
}
