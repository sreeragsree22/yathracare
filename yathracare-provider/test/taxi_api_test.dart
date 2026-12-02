import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/taxi_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/taxi_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Taxi Business Details Model & Serialization Tests', () {
    test(
        'TaxiBusinessDetailsModel.fromJson parses exact verified backend response',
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
          "business_name": "tghh Taxi Services",
          "owner_name": "John Davis",
          "email": "example123@gmail.com",
          "working_days": "Mon-Sun",
          "working_hours": "06:00 AM - 10:00 PM",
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
          "vehicle_types": ["Sedan", "SUV"],
          "taxi_fleet_cars": ["Toyota Innova", "Maruti Suzuki Dzire"]
        }
      };

      final parsedResponse = TaxiDetailsResponse.fromJson(backendResponse);

      expect(parsedResponse.success, isTrue);
      expect(parsedResponse.message, 'Business details saved successfully');
      expect(parsedResponse.data, isNotNull);

      final model = parsedResponse.data!;
      expect(model.id, 2);
      expect(model.providerId, 30);
      expect(model.branchId, 'branch_1792744686_333');
      expect(model.businessName, 'tghh Taxi Services');
      expect(model.ownerName, 'John Davis');
      expect(model.email, 'example123@gmail.com');
      expect(model.workingDays, 'Mon-Sun');
      expect(model.workingHours, '06:00 AM - 10:00 PM');
      expect(model.contactNumber, '7559811652');
      expect(model.whatsappNumber, '7559811652');
      expect(model.vehicleTypes, ['Sedan', 'SUV']);
      expect(model.taxiFleetCars, ['Toyota Innova', 'Maruti Suzuki Dzire']);
      expect(model.branch?.name, 'Main Branch');
      expect(model.locations?.length, 1);
    });

    test('toJson produces exact POST payload expected by server', () {
      const model = TaxiBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'tghh Taxi Services',
        ownerName: 'John Davis',
        serviceRadius: '20 km',
        vehicleTypes: ['Sedan', 'SUV'],
        taxiFleetCars: ['Toyota Innova', 'Maruti Suzuki Dzire'],
        about: 'Taxi service offering comfortable and reliable transportation.',
        yearsOfExperience: 5,
        customersServed: 1200,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json['branch_id'], 'branch_1792744686_333');
      expect(json['business_name'], 'tghh Taxi Services');
      expect(json['owner_name'], 'John Davis');
      expect(json['service_radius'], '20 km');
      expect(json['vehicle_types'], ['Sedan', 'SUV']);
      expect(json['taxi_fleet_cars'], ['Toyota Innova', 'Maruti Suzuki Dzire']);
      expect(json['about'],
          'Taxi service offering comfortable and reliable transportation.');
      expect(json['years_of_experience'], 5);
      expect(json['customers_served'], 1200);
      expect(json['payment_methods'], ['Cash', 'UPI', 'Cards']);
      expect(json['working_days'], 'Mon-Sun');
      expect(json['working_hours'], '06:00 AM - 10:00 PM');
      expect(json['contact_number'], '7559811652');
      expect(json['whatsapp_number'], '7559811652');
      expect(json['email'], 'example123@gmail.com');
    });

    test(
        'toServiceBusinessDetailsModel and fromServiceBusinessDetails map correctly',
        () {
      const taxiModel = TaxiBusinessDetailsModel(
        branchId: 'branch_taxi_1',
        businessName: 'Express Cabs',
        ownerName: 'Robert King',
        serviceRadius: '25 km',
        vehicleTypes: ['Sedan', 'SUV', 'Hatchback'],
        taxiFleetCars: ['Toyota Etios', 'Hyundai Creta'],
        about: 'Premium round the clock cab service',
        yearsOfExperience: 6,
        customersServed: 2500,
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sun',
        workingHours: '24 Hours',
        contactNumber: '9888877777',
        whatsappNumber: '9888877777',
        email: 'expresscabs@test.com',
      );

      final serviceDetails = taxiModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.taxiService,
        categoryTitle: 'Taxi Service',
      );

      expect(serviceDetails.categoryId, ServiceIdentifiers.taxiService);
      expect(serviceDetails.businessName, 'Express Cabs');
      expect(
          serviceDetails.availableVehicleTypes, ['Sedan', 'SUV', 'Hatchback']);
      expect(serviceDetails.taxiVehicles.length, 2);
      expect(serviceDetails.taxiVehicles[0].modelName, 'Toyota Etios');
      expect(serviceDetails.taxiVehicles[1].modelName, 'Hyundai Creta');
      expect(serviceDetails.yearsOfExperience, 6);
      expect(serviceDetails.customersServed, 2500);

      // Map back to TaxiBusinessDetailsModel
      final recreated = TaxiBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_taxi_1',
        details: serviceDetails,
      );

      expect(recreated.branchId, 'branch_taxi_1');
      expect(recreated.businessName, 'Express Cabs');
      expect(recreated.taxiFleetCars, ['Toyota Etios', 'Hyundai Creta']);
      expect(recreated.vehicleTypes, ['Sedan', 'SUV', 'Hatchback']);
      expect(recreated.yearsOfExperience, 6);
      expect(recreated.customersServed, 2500);
      expect(recreated.workingHours, '24 Hours');
    });
  });

  group('Taxi Repository Dio Mock Integration Tests', () {
    test('saveTaxiDetails successfully posts to /taxi-service/business-details',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.taxiBusinessDetails);
            expect(options.method, 'POST');
            final data = options.data as Map<String, dynamic>;
            expect(data['branch_id'], 'branch_1792744686_333');
            expect(data['business_name'], 'tghh Taxi Services');
            expect(data['working_hours'], '06:00 AM - 10:00 PM');
            expect(data['vehicle_types'], ['Sedan', 'SUV']);
            expect(data['taxi_fleet_cars'],
                ['Toyota Innova', 'Maruti Suzuki Dzire']);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Business details saved successfully",
                  "data": {
                    "id": 2,
                    "branch_id": "branch_1792744686_333",
                    "business_name": "tghh Taxi Services",
                    "vehicle_types": ["Sedan", "SUV"],
                    "taxi_fleet_cars": ["Toyota Innova", "Maruti Suzuki Dzire"]
                  }
                },
              ),
            );
          },
        ),
      );

      final repository = TaxiRepositoryImpl(dio: dio);

      const requestPayload = TaxiBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'tghh Taxi Services',
        ownerName: 'John Davis',
        serviceRadius: '20 km',
        vehicleTypes: ['Sedan', 'SUV'],
        taxiFleetCars: ['Toyota Innova', 'Maruti Suzuki Dzire'],
        about: 'Taxi service offering comfortable and reliable transportation.',
        yearsOfExperience: 5,
        customersServed: 1200,
        paymentMethods: ['Cash', 'UPI', 'Cards'],
        workingDays: 'Mon-Sun',
        workingHours: '06:00 AM - 10:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final response = await repository.saveTaxiDetails(requestPayload);

      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data?.id, 2);
      expect(response.data?.branchId, 'branch_1792744686_333');
    });

    test('saveTaxiDetails captures 422 validation failure correctly', () async {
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
                      "taxi_fleet_cars": [
                        "The taxi fleet cars field is required."
                      ]
                    }
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repository = TaxiRepositoryImpl(dio: dio);
      const invalidPayload = TaxiBusinessDetailsModel(
        branchId: 'branch_taxi_test',
        businessName: '',
        ownerName: '',
        serviceRadius: '',
        workingDays: '',
        workingHours: '',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final response = await repository.saveTaxiDetails(invalidPayload);

      expect(response.success, isFalse);
      expect(response.message, 'Validation failed');
      expect(response.errors?['taxi_fleet_cars'], isNotNull);
    });
  });

  group('Branch Isolation & Multi-Branch State Tests for Taxi', () {
    test('Different branches maintain isolated Taxi details in Riverpod state',
        () {
      final container = ProviderContainer();
      final notifier =
          container.read(perServiceBusinessDetailsProvider.notifier);

      final branch1Details = notifier
          .getDetails('taxi_service', 'Taxi Service', branchId: 'branch_1')
          .copyWith(
        businessName: 'City Center Taxi Fleet',
        availableVehicleTypes: ['Sedan', 'SUV'],
      );
      notifier.updateDetails('taxi_service', branch1Details,
          branchId: 'branch_1');

      final branch2Details = notifier
          .getDetails('taxi_service', 'Taxi Service', branchId: 'branch_2')
          .copyWith(
        businessName: 'Airport Cab Network',
        availableVehicleTypes: ['Premium', 'Luxury'],
      );
      notifier.updateDetails('taxi_service', branch2Details,
          branchId: 'branch_2');

      final state = container.read(perServiceBusinessDetailsProvider);

      expect(state['branch_1:taxi_service']?.businessName,
          'City Center Taxi Fleet');
      expect(state['branch_1:taxi_service']?.availableVehicleTypes,
          ['Sedan', 'SUV']);

      expect(
          state['branch_2:taxi_service']?.businessName, 'Airport Cab Network');
      expect(state['branch_2:taxi_service']?.availableVehicleTypes,
          ['Premium', 'Luxury']);
    });
  });
}
