import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/parking_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/parking_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Parking Business Details Model & Serialization Tests', () {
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
          "enabled_service_category_ids": ["parking"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-23T08:38:06.000000Z",
          "updated_at": "2026-10-27T06:26:31.000000Z"
        },
        "business_name": "ABC Parking",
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
            "enabled_service_category_ids": ["parking"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T06:26:31.000000Z"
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
            "enabled_service_category_ids": ["parking"],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-27T06:26:31.000000Z"
          }
        ],
        "vehicles_supported": [
          "Two Wheeler / Bike",
          "Four Wheeler / Car",
          "Three Wheeler / Auto",
          "Commercial Vehicle",
          "Heavy Vehicle (Bus / Truck)",
          "Electric Vehicle (EV)"
        ],
        "total_parking_slots": 50
      }
    };

    test('ParkingDetailsResponse.fromJson parses complete response safely', () {
      final response = ParkingDetailsResponse.fromJson(sampleResponseJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, equals(2));
      expect(data.providerId, equals(30));
      expect(data.branchId, equals('branch_1792744686_333'));
      expect(data.businessName, equals('ABC Parking'));
      expect(data.ownerName, equals('John Davis'));
      expect(data.email, equals('example@gmail.com'));
      expect(data.workingDays, equals('mon'));
      expect(data.workingHours, equals('09:00 - 21:00'));
      expect(data.contactNumber, equals('+919876543210'));
      expect(data.whatsappNumber, equals('+919876543210'));
      expect(data.address, equals('123, MG Road, Kochi'));
      expect(data.landmark, equals('Near Metro'));
      expect(data.totalParkingSlots, equals(50));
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
        'ParkingBusinessDetailsModel.toJson matches the exact request body contract',
        () {
      const model = ParkingBusinessDetailsModel(
        businessName: 'ABC Parking',
        ownerName: 'John Davis',
        locations: [
          ParkingLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        vehiclesSupported: [
          'Two Wheeler / Bike',
          'Four Wheeler / Car',
          'Three Wheeler / Auto',
          'Commercial Vehicle',
          'Heavy Vehicle (Bus / Truck)',
          'Electric Vehicle (EV)',
        ],
        totalParkingSlots: 50,
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final json = model.toJson();

      expect(json['business_name'], equals('ABC Parking'));
      expect(json['owner_name'], equals('John Davis'));
      expect(json['total_parking_slots'], equals(50));
      expect(
          json['vehicles_supported'],
          equals([
            'Two Wheeler / Bike',
            'Four Wheeler / Car',
            'Three Wheeler / Auto',
            'Commercial Vehicle',
            'Heavy Vehicle (Bus / Truck)',
            'Electric Vehicle (EV)',
          ]));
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

      // Confirm no extraneous or unrequested fields
      expect(json.containsKey('branch_id'), isFalse);
      expect(json.containsKey('contact_numbers'), isFalse);
      expect(json.containsKey('whatsapp_numbers'), isFalse);
      expect(json.containsKey('service_radius'), isFalse);
      expect(json.containsKey('about'), isFalse);
      expect(json.containsKey('years_of_experience'), isFalse);
      expect(json.containsKey('brands_supported'), isFalse);
    });

    test('fromServiceBusinessDetails converts form data and branch accurately',
        () {
      const formDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.parking,
        categoryTitle: 'Parking Area',
        businessName: 'Metro Parking Hub',
        ownerName: 'Alex Turner',
        contactNumbers: ['+919876500000'],
        whatsappNumbers: ['+919876500000'],
        email: 'alex@example.com',
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        totalSlots: 60,
        supportedVehicleTypes: ['Four Wheeler / Car', 'Two Wheeler / Bike'],
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
      );

      const branch = BranchModel(
        id: 'branch_parking_123',
        name: 'Kochi Central Parking',
        address: 'MG Road, Ernakulam',
        landmark: 'Near Metro Station',
        contactNumber: '+919876500000',
        whatsappNumber: '+919876500000',
        isPrimary: true,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 - 21:00',
      );

      final model = ParkingBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_parking_123',
        details: formDetails,
        branch: branch,
      );

      expect(model.businessName, equals('Metro Parking Hub'));
      expect(model.ownerName, equals('Alex Turner'));
      expect(model.email, equals('alex@example.com'));
      expect(model.contactNumber, equals('+919876500000'));
      expect(model.whatsappNumber, equals('+919876500000'));
      expect(model.workingDays, equals('mon'));
      expect(model.workingHours, equals('09:00 - 21:00'));
      expect(model.totalParkingSlots, equals(60));
      expect(model.vehiclesSupported,
          equals(['Four Wheeler / Car', 'Two Wheeler / Bike']));

      expect(model.locations.length, equals(1));
      expect(model.locations.first.address, equals('MG Road, Ernakulam'));
      expect(model.locations.first.landmark, equals('Near Metro Station'));
      expect(model.locations.first.isPrimary, isTrue);
    });

    test('toServiceBusinessDetailsModel maps response data back accurately',
        () {
      final backendModel = ParkingBusinessDetailsModel.fromJson(
        sampleResponseJson['data'] as Map<String, dynamic>,
      );

      final mapped = backendModel.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.parking,
        categoryTitle: 'Parking Area',
      );

      expect(mapped.categoryId, equals(ServiceIdentifiers.parking));
      expect(mapped.businessName, equals('ABC Parking'));
      expect(mapped.ownerName, equals('John Davis'));
      expect(mapped.email, equals('example@gmail.com'));
      expect(mapped.contactNumber, equals('+919876543210'));
      expect(mapped.whatsappNumber, equals('+919876543210'));
      expect(mapped.workingDays, equals('mon'));
      expect(mapped.workingHours, equals('09:00 - 21:00'));
      expect(mapped.totalSlots, equals(50));
      expect(mapped.supportedVehicleTypes.length, equals(6));
    });
  });

  group('ParkingRepositoryImpl API and Error Handling Tests', () {
    test('saveParkingDetails sends POST request and parses success response',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, equals(ApiEndpoints.parkingBusinessDetails));
            expect(options.method, equals('POST'));

            final body = options.data as Map<String, dynamic>;
            expect(body['business_name'], equals('ABC Parking'));
            expect(body['total_parking_slots'], equals(50));
            expect(body['vehicles_supported'], isA<List>());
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
                    "business_name": "ABC Parking",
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
                    "vehicles_supported": ["Four Wheeler / Car"],
                    "total_parking_slots": 50
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = ParkingRepositoryImpl(dio: dio);

      const requestModel = ParkingBusinessDetailsModel(
        businessName: 'ABC Parking',
        ownerName: 'John Davis',
        locations: [
          ParkingLocationItem(
            address: '123, MG Road, Kochi',
            landmark: 'Near Metro',
            isPrimary: true,
          ),
        ],
        vehiclesSupported: ['Four Wheeler / Car'],
        totalParkingSlots: 50,
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '+919876543210',
        whatsappNumber: '+919876543210',
        email: 'example@gmail.com',
      );

      final response = await repo.saveParkingDetails(requestModel);

      expect(response.success, isTrue);
      expect(response.message, equals('Business details saved successfully'));
      expect(response.data?.id, equals(2));
      expect(response.data?.branchId, equals('branch_1792744686_333'));
      expect(response.data?.businessName, equals('ABC Parking'));
      expect(response.data?.totalParkingSlots, equals(50));
    });

    test('saveParkingDetails extracts backend 422 validation errors cleanly',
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
                      "total_parking_slots": [
                        "The total parking slots field must be an integer."
                      ],
                      "vehicles_supported": [
                        "The vehicles supported field is required."
                      ]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = ParkingRepositoryImpl(dio: dio);

      const requestModel = ParkingBusinessDetailsModel(
        businessName: '',
        ownerName: '',
        locations: [],
        vehiclesSupported: [],
        totalParkingSlots: 0,
        workingDays: 'mon',
        workingHours: '09:00 - 21:00',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final response = await repo.saveParkingDetails(requestModel);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['total_parking_slots'],
          contains('The total parking slots field must be an integer.'));
      expect(response.errors?['vehicles_supported'],
          contains('The vehicles supported field is required.'));
    });

    test('parkingRepositoryProvider builds ParkingRepository correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(parkingRepositoryProvider);
      expect(repo, isA<ParkingRepository>());
    });

    test('ParkingBusinessDetailsModel parses and serializes brands, amenities, available_slots, highlights', () {
      final json = {
        'id': 10,
        'provider_id': 32,
        'branch_id': 'branch_parking_999',
        'business_name': 'Grand Parking',
        'owner_name': 'Sarah Connor',
        'email': 'sarah@parking.com',
        'contact_number': '+919999999999',
        'whatsapp_number': '+919999999999',
        'working_days': 'Mon-Sat',
        'working_hours': '08:00 - 22:00',
        'total_parking_slots': 100,
        'available_slots': 45,
        'brands': ['Maruti Suzuki', 'Hyundai', 'Tata'],
        'amenities': ['CCTV', 'Covered Parking', 'EV Charging'],
        'station_highlights': ['24/7 Security', 'Valet Available'],
        'vehicles_supported': ['Four Wheeler / Car', 'Two Wheeler / Bike'],
      };

      final model = ParkingBusinessDetailsModel.fromJson(json);
      expect(model.id, equals(10));
      expect(model.branchId, equals('branch_parking_999'));
      expect(model.totalParkingSlots, equals(100));
      expect(model.availableSlots, equals(45));
      expect(model.brands, equals(['Maruti Suzuki', 'Hyundai', 'Tata']));
      expect(model.amenities, equals(['CCTV', 'Covered Parking', 'EV Charging']));
      expect(model.stationHighlights, equals(['24/7 Security', 'Valet Available']));

      final serialized = model.toJson();
      expect(serialized['branch_id'], equals('branch_parking_999'));
      expect(serialized['total_parking_slots'], equals(100));
      expect(serialized['available_slots'], equals(45));
      expect(serialized['brands'], equals(['Maruti Suzuki', 'Hyundai', 'Tata']));
      expect(serialized['amenities'], equals(['CCTV', 'Covered Parking', 'EV Charging']));
      expect(serialized['station_highlights'], equals(['24/7 Security', 'Valet Available']));

      final toService = model.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.parking,
        categoryTitle: 'Parking Area',
      );
      expect(toService.totalSlots, equals(100));
      expect(toService.availableSlots, equals(45));
      expect(toService.brands, equals(['Maruti Suzuki', 'Hyundai', 'Tata']));
      expect(toService.amenities, equals(['CCTV', 'Covered Parking', 'EV Charging']));
      expect(toService.stationHighlights, equals(['24/7 Security', 'Valet Available']));

      const branch = BranchModel(
        id: 'branch_parking_999',
        name: 'Grand Parking HQ',
        address: '100 Beach Road',
        landmark: 'Near Lighthouse',
      );
      final fromService = ParkingBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: 'branch_parking_999',
        details: toService,
        branch: branch,
      );
      expect(fromService.totalParkingSlots, equals(100));
      expect(fromService.availableSlots, equals(45));
      expect(fromService.brands, equals(['Maruti Suzuki', 'Hyundai', 'Tata']));
      expect(fromService.amenities, equals(['CCTV', 'Covered Parking', 'EV Charging']));
      expect(fromService.stationHighlights, equals(['24/7 Security', 'Valet Available']));
    });
  });
}
