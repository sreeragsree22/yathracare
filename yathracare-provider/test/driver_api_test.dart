import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/driver/data/driver_repository.dart';
import 'package:yathracare_provider/features/driver/data/models/driver_personal_info_model.dart';
import 'package:yathracare_provider/features/driver/providers/driver_providers.dart';

void main() {
  group('Driver Profile Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Profile updated successfully",
      "data": {
        "id": 2,
        "user_id": 50,
        "full_name": "Arun Kumar",
        "mobile_number": "9887534574",
        "email_address": "arunkumar@gmail.com",
        "gender": "Male",
        "address": "123, MG Road, Kochi, Kerala-682016",
        "id_number": "1234 5678 9012",
        "years_of_experience": "5-10 years",
        "availability": "Full time",
        "languages": ["English", "Malayalam", "Hindi"],
        "brands_experienced": ["Maruti Suzuki", "Hyundai", "Toyota"],
        "about_me":
            "Professional car driver with 5+ years of experience in driving all vehicle classes safely.",
        "profile_image_path": "uploads/drivers/profile_101.jpg",
        "is_online": false,
        "status": "DRAFT",
        "rejection_reason": null,
        "created_at": "2026-10-27T09:22:33.000000Z",
        "updated_at": "2026-10-27T09:22:33.000000Z",
        "deleted_at": null
      }
    };

    test('DriverProfileResponse.fromJson parses complete response safely', () {
      final response = DriverProfileResponse.fromJson(sampleResponseJson);
      expect(response.success, isTrue);
      expect(response.message, 'Profile updated successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 2);
      expect(data.userId, 50);
      expect(data.fullName, 'Arun Kumar');
      expect(data.mobileNumber, '9887534574');
      expect(data.emailAddress, 'arunkumar@gmail.com');
      expect(data.gender, 'Male');
      expect(data.address, '123, MG Road, Kochi, Kerala-682016');
      expect(data.idNumber, '1234 5678 9012');
      expect(data.yearsOfExperience, '5-10 years');
      expect(data.availability, 'Full time');
      expect(data.languages, ['English', 'Malayalam', 'Hindi']);
      expect(data.brandsExperienced, ['Maruti Suzuki', 'Hyundai', 'Toyota']);
      expect(data.aboutMe,
          'Professional car driver with 5+ years of experience in driving all vehicle classes safely.');
      expect(data.profileImagePath, 'uploads/drivers/profile_101.jpg');
      expect(data.isOnline, isFalse);
      expect(data.status, 'DRAFT');
      expect(data.rejectionReason, isNull);
      expect(data.createdAt, '2026-10-27T09:22:33.000000Z');
      expect(data.updatedAt, '2026-10-27T09:22:33.000000Z');
      expect(data.deletedAt, isNull);
    });

    test('DriverPersonalInfoModel.toJson matches exact request body contract',
        () {
      const model = DriverPersonalInfoModel(
        fullName: 'Arun Kumar',
        mobileNumber: '9887534574',
        emailAddress: 'arunkumar@gmail.com',
        age: '28',
        gender: 'Male',
        address: '123, MG Road, Kochi, Kerala-682016',
        latitude: 9.931233,
        longitude: 76.267303,
        idNumber: '1234 5678 9012',
        yearsOfExperience: '5-10 years',
        availability: 'Full time',
        languages: ['English', 'Malayalam', 'Hindi'],
        brandsExperienced: ['Maruti Suzuki', 'Hyundai', 'Toyota'],
        vehicleCategories: ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
        servicesOffered: [
          'Local Rides',
          'Outstation',
          'Airport Drop',
          'Cooperate Rides'
        ],
        safeAndTrusted: true,
        onTimeService: true,
        cleanAndHygiene: true,
        aboutMe:
            'Professional car driver with 5+ years of experience in driving all vehicle classes safely.',
        profileImagePath: 'uploads/drivers/profile_101.jpg',
      );

      final json = model.toJson();

      // Field names & types
      expect(json['full_name'], 'Arun Kumar');
      expect(json['mobile_number'], '9887534574');
      expect(json['email_address'], 'arunkumar@gmail.com');
      expect(json['age'], '28');
      expect(json['age'], isA<String>());
      expect(json['gender'], 'Male');
      expect(json['address'], '123, MG Road, Kochi, Kerala-682016');
      expect(json['latitude'], 9.931233);
      expect(json['latitude'], isA<num>());
      expect(json['longitude'], 76.267303);
      expect(json['longitude'], isA<num>());
      expect(json['id_number'], '1234 5678 9012');
      expect(json['years_of_experience'], '5-10 years');
      expect(json['availability'], 'Full time');
      expect(json['languages'], ['English', 'Malayalam', 'Hindi']);
      expect(
          json['brands_experienced'], ['Maruti Suzuki', 'Hyundai', 'Toyota']);
      expect(json['vehicle_categories'],
          ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars']);
      expect(json['services_offered'],
          ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides']);
      expect(json['safe_and_trusted'], isTrue);
      expect(json['on_time_service'], isTrue);
      expect(json['clean_and_hygiene'], isTrue);
      expect(json['about_me'],
          'Professional car driver with 5+ years of experience in driving all vehicle classes safely.');
      expect(json['profile_image_path'], 'uploads/drivers/profile_101.jpg');

      // Verify server-side IDs and unneeded fields are NOT included in request payload
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('user_id'), isFalse);
      expect(json.containsKey('is_online'), isFalse);
      expect(json.containsKey('status'), isFalse);
      expect(json.containsKey('rejection_reason'), isFalse);
      expect(json.containsKey('created_at'), isFalse);
      expect(json.containsKey('updated_at'), isFalse);
      expect(json.containsKey('deleted_at'), isFalse);
    });

    test(
        'DriverPersonalInfoModel.fromJson preserves local fields omitted by backend response using fallback',
        () {
      const localFormState = DriverPersonalInfoModel(
        fullName: 'Arun Kumar',
        mobileNumber: '9887534574',
        emailAddress: 'arunkumar@gmail.com',
        age: '28',
        gender: 'Male',
        address: '123, MG Road, Kochi, Kerala-682016',
        latitude: 9.931233,
        longitude: 76.267303,
        idNumber: '1234 5678 9012',
        yearsOfExperience: '5-10 years',
        availability: 'Full time',
        languages: ['English', 'Malayalam', 'Hindi'],
        brandsExperienced: ['Maruti Suzuki', 'Hyundai', 'Toyota'],
        vehicleCategories: ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
        servicesOffered: [
          'Local Rides',
          'Outstation',
          'Airport Drop',
          'Cooperate Rides'
        ],
        safeAndTrusted: true,
        onTimeService: true,
        cleanAndHygiene: true,
        aboutMe:
            'Professional car driver with 5+ years of experience in driving all vehicle classes safely.',
      );

      final response = DriverProfileResponse.fromJson(
        sampleResponseJson,
        fallback: localFormState,
      );

      final updated = response.data!;

      // Values from response
      expect(updated.id, 2);
      expect(updated.userId, 50);
      expect(updated.status, 'DRAFT');

      // Preserved values that were omitted by backend response
      expect(updated.age, '28');
      expect(updated.latitude, 9.931233);
      expect(updated.longitude, 76.267303);
      expect(updated.vehicleCategories,
          ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars']);
      expect(updated.servicesOffered,
          ['Local Rides', 'Outstation', 'Airport Drop', 'Cooperate Rides']);
      expect(updated.safeAndTrusted, isTrue);
      expect(updated.onTimeService, isTrue);
      expect(updated.cleanAndHygiene, isTrue);
    });

    test('toJson handles local asset path by falling back to server path', () {
      const model = DriverPersonalInfoModel(
        profileImagePath: 'assets/images/driver.png',
      );
      final json = model.toJson();
      expect(json['profile_image_path'], 'uploads/drivers/profile_101.jpg');
    });
  });

  group('DriverRepository Dio Integration Tests', () {
    late Dio dio;
    late DriverRepository repository;

    final sampleResponseJson = {
      "success": true,
      "message": "Profile updated successfully",
      "data": {
        "id": 2,
        "user_id": 50,
        "full_name": "Arun Kumar",
        "mobile_number": "9887534574",
        "email_address": "arunkumar@gmail.com",
        "gender": "Male",
        "address": "123, MG Road, Kochi, Kerala-682016",
        "id_number": "1234 5678 9012",
        "years_of_experience": "5-10 years",
        "availability": "Full time",
        "languages": ["English", "Malayalam", "Hindi"],
        "brands_experienced": ["Maruti Suzuki", "Hyundai", "Toyota"],
        "about_me":
            "Professional car driver with 5+ years of experience in driving all vehicle classes safely.",
        "profile_image_path": "uploads/drivers/profile_101.jpg",
        "is_online": false,
        "status": "DRAFT",
        "rejection_reason": null,
        "created_at": "2026-10-27T09:22:33.000000Z",
        "updated_at": "2026-10-27T09:22:33.000000Z",
        "deleted_at": null
      }
    };

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      repository = DriverRepositoryImpl(dio: dio);
    });

    test(
        'updateDriverPersonalInfo submits POST request and parses success response',
        () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.driverProfile);
            expect(options.method, 'POST');

            final body = options.data as Map<String, dynamic>;
            expect(body['full_name'], 'Arun Kumar');
            expect(body['mobile_number'], '9887534574');
            expect(body['email_address'], 'arunkumar@gmail.com');
            expect(body['age'], '28');
            expect(body['gender'], 'Male');
            expect(body['latitude'], 9.931233);
            expect(body['longitude'], 76.267303);
            expect(body['safe_and_trusted'], true);
            expect(body['on_time_service'], true);
            expect(body['clean_and_hygiene'], true);
            expect(
                body['profile_image_path'], 'uploads/drivers/profile_101.jpg');

            return handler.resolve(
              Response(
                requestOptions: options,
                data: sampleResponseJson,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      const model = DriverPersonalInfoModel(
        fullName: 'Arun Kumar',
        mobileNumber: '9887534574',
        emailAddress: 'arunkumar@gmail.com',
        age: '28',
        gender: 'Male',
        address: '123, MG Road, Kochi, Kerala-682016',
        latitude: 9.931233,
        longitude: 76.267303,
        idNumber: '1234 5678 9012',
        yearsOfExperience: '5-10 years',
        availability: 'Full time',
        languages: ['English', 'Malayalam', 'Hindi'],
        brandsExperienced: ['Maruti Suzuki', 'Hyundai', 'Toyota'],
        vehicleCategories: ['Hatchback', 'Sedan', 'SUV', 'Luxury Cars'],
        servicesOffered: [
          'Local Rides',
          'Outstation',
          'Airport Drop',
          'Cooperate Rides'
        ],
        safeAndTrusted: true,
        onTimeService: true,
        cleanAndHygiene: true,
        aboutMe:
            'Professional car driver with 5+ years of experience in driving all vehicle classes safely.',
        profileImagePath: 'uploads/drivers/profile_101.jpg',
      );

      final result = await repository.updateDriverPersonalInfo(model);

      expect(result.success, isTrue);
      expect(result.message, 'Profile updated successfully');
      expect(result.data, isNotNull);
      expect(result.data!.id, 2);
      expect(result.data!.userId, 50);
      expect(result.data!.status, 'DRAFT');
    });

    test('updateDriverPersonalInfo handles 422 validation errors gracefully',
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
                      "full_name": ["The full name field is required."],
                      "email_address": [
                        "The email address must be a valid email address."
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

      const model = DriverPersonalInfoModel(
        fullName: '',
        emailAddress: 'not-an-email',
      );

      final result = await repository.updateDriverPersonalInfo(model);

      expect(result.success, isFalse);
      expect(result.message, contains('The given data was invalid.'));
      expect(result.errors, isNotNull);
      expect(result.errors?['full_name'],
          contains('The full name field is required.'));
    });

    test('driverRepositoryProvider provides instance via Riverpod', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(driverRepositoryProvider);
      expect(repo, isA<DriverRepository>());
    });
  });

  group('Riverpod State Management & Duplicate Prevention Tests', () {
    test('DriverProfileUpdateNotifier updates state and prevents duplicates',
        () async {
      final dio =
          Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      final sampleResponse = {
        "success": true,
        "message": "Profile updated successfully",
        "data": {
          "id": 2,
          "user_id": 50,
          "full_name": "Arun Kumar Updated",
          "mobile_number": "9887534574",
          "email_address": "arunkumar@gmail.com",
          "gender": "Male",
          "address": "123, MG Road, Kochi, Kerala-682016",
          "id_number": "1234 5678 9012",
          "years_of_experience": "5-10 years",
          "availability": "Full time",
          "languages": ["English", "Malayalam"],
          "brands_experienced": ["Maruti Suzuki", "Hyundai"],
          "about_me": "Bio",
          "profile_image_path": "uploads/drivers/profile_101.jpg",
          "is_online": false,
          "status": "DRAFT",
          "created_at": "2026-10-27T09:22:33.000000Z",
          "updated_at": "2026-10-27T09:22:33.000000Z",
        }
      };

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await Future.delayed(const Duration(milliseconds: 50));
            return handler.resolve(
              Response(
                requestOptions: options,
                data: sampleResponse,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          driverRepositoryProvider
              .overrideWithValue(DriverRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      const testModel = DriverPersonalInfoModel(
        fullName: 'Arun Kumar Updated',
        age: '28',
      );

      final notifier = container.read(driverProfileUpdateProvider.notifier);

      // Trigger first submission
      final future1 = notifier.submitProfile(testModel);

      // Verify loading state
      expect(container.read(driverProfileUpdateProvider).isLoading, isTrue);

      // Attempt concurrent second submission
      final future2 = notifier.submitProfile(testModel);
      final response2 = await future2;
      expect(response2.success, isFalse);
      expect(response2.message, contains('already in progress'));

      // Wait for first submission to complete
      final response1 = await future1;
      expect(response1.success, isTrue);
      expect(container.read(driverProfileUpdateProvider).isLoading, isFalse);

      // Confirm driverPersonalInfoProvider was updated with id & userId while preserving age
      final updatedProfile = container.read(driverPersonalInfoProvider);
      expect(updatedProfile.id, 2);
      expect(updatedProfile.userId, 50);
      expect(updatedProfile.fullName, 'Arun Kumar Updated');
      expect(updatedProfile.age, '28');
    });
  });
}
