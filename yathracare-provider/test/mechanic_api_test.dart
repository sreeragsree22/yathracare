import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/mechanic/data/mechanic_repository.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_personal_info_model.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_personal_info_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_specialization_screen.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';

void main() {
  group('1. Mechanic Profile Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Mechanic profile updated successfully",
      "data": {
        "id": 105,
        "full_name": "Arun Kumar",
        "work_area_name": "Kochi, Kerala",
        "is_online": true,
        "status": "APPROVED",
      }
    };

    test('MechanicProfileResponse.fromJson parses documented response fields safely', () {
      final response = MechanicProfileResponse.fromJson(sampleResponseJson);
      expect(response.success, isTrue);
      expect(response.message, 'Mechanic profile updated successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 105);
      expect(data.fullName, 'Arun Kumar');
      expect(data.workAreaName, 'Kochi, Kerala');
      expect(data.isOnline, isTrue);
      expect(data.status, 'APPROVED');
    });

    test('MechanicPersonalInfoModel.toJson matches exact 15 API keys and data types', () {
      const model = MechanicPersonalInfoModel(
        fullName: 'Rajesh Mechanic',
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
        workAreaName: 'Ernakulam Central',
        emailAddress: 'rajesh@yathracare.com',
        gender: 'Male',
        address: '45, Broadway, Ernakulam, Kerala',
        latitude: 9.9816,
        longitude: 76.2999,
        idType: 'Aadhar Card',
        idNumber: '9876 5432 1098',
        languages: ['English', 'Malayalam', 'Tamil'],
        ownsVehicle: true,
        aboutMe: 'Experienced car mechanic with 7 years of hands-on garage experience.',
        profileImagePath: 'uploads/mechanics/rajesh.jpg',
      );

      final json = model.toJson();

      // Verify exact 15 keys
      expect(json.containsKey('full_name'), isTrue);
      expect(json.containsKey('contact_number'), isTrue);
      expect(json.containsKey('whatsapp_number'), isTrue);
      expect(json.containsKey('work_area_name'), isTrue);
      expect(json.containsKey('email_address'), isTrue);
      expect(json.containsKey('gender'), isTrue);
      expect(json.containsKey('address'), isTrue);
      expect(json.containsKey('latitude'), isTrue);
      expect(json.containsKey('longitude'), isTrue);
      expect(json.containsKey('id_type'), isTrue);
      expect(json.containsKey('id_number'), isTrue);
      expect(json.containsKey('languages'), isTrue);
      expect(json.containsKey('owns_vehicle'), isTrue);
      expect(json.containsKey('about_me'), isTrue);
      expect(json.containsKey('profile_image_path'), isTrue);

      // Verify correct data types
      expect(json['full_name'], isA<String>());
      expect(json['contact_number'], isA<String>());
      expect(json['whatsapp_number'], isA<String>());
      expect(json['work_area_name'], isA<String>());
      expect(json['email_address'], isA<String>());
      expect(json['gender'], isA<String>());
      expect(json['address'], isA<String>());
      expect(json['latitude'], isA<num>());
      expect(json['longitude'], isA<num>());
      expect(json['id_type'], isA<String>());
      expect(json['id_number'], isA<String>());
      expect(json['languages'], isA<List<String>>());
      expect(json['owns_vehicle'], isA<bool>());
      expect(json['about_me'], isA<String>());
      expect(json['profile_image_path'], isA<String>());

      // Values check
      expect(json['full_name'], 'Rajesh Mechanic');
      expect(json['contact_number'], '9876543210');
      expect(json['latitude'], 9.9816);
      expect(json['longitude'], 76.2999);
      expect(json['languages'], ['English', 'Malayalam', 'Tamil']);
      expect(json['owns_vehicle'], isTrue);
      expect(json['profile_image_path'], 'uploads/mechanics/rajesh.jpg');
    });

    test('toJson sanitizes local asset path and local file paths by falling back to server path', () {
      const assetModel = MechanicPersonalInfoModel(
        profileImagePath: 'assets/images/mechnanic.png',
      );
      expect(assetModel.toJson()['profile_image_path'], 'uploads/mechanics/profile_101.jpg');

      const localFileModel = MechanicPersonalInfoModel(
        profileImagePath: '/data/user/0/com.yathracare/cache/profile.jpg',
      );
      expect(localFileModel.toJson()['profile_image_path'], 'uploads/mechanics/profile_101.jpg');
    });
  });

  group('2. MechanicRepository Dio Integration Tests', () {
    test('updateMechanicPersonalInfo submits POST /mechanic/profile and parses response', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      Map<String, dynamic>? capturedPayload;
      String? capturedPath;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            if (options.data is Map<String, dynamic>) {
              capturedPayload = options.data as Map<String, dynamic>;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Mechanic profile updated successfully",
                  "data": {
                    "id": 101,
                    "full_name": "Arun Kumar",
                    "work_area_name": "Kochi, Kerala",
                    "is_online": true,
                    "status": "APPROVED"
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = MechanicRepositoryImpl(dio: dio);
      const info = MechanicPersonalInfoModel(
        fullName: 'Arun Kumar',
        contactNumber: '9887534574',
        workAreaName: 'Kochi, Kerala',
      );

      final response = await repo.updateMechanicPersonalInfo(info);

      expect(response.success, isTrue);
      expect(response.message, 'Mechanic profile updated successfully');
      expect(response.data?.id, 101);
      expect(response.data?.fullName, 'Arun Kumar');
      expect(capturedPath, ApiEndpoints.mechanicProfile);
      expect(capturedPayload?['full_name'], 'Arun Kumar');
      expect(capturedPayload?['contact_number'], '9887534574');
      expect(capturedPayload?['work_area_name'], 'Kochi, Kerala');
    });

    test('updateMechanicPersonalInfo handles 422 validation errors gracefully', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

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
                    "message": "The given data was invalid.",
                    "errors": {
                      "contact_number": ["The contact number field is required."],
                      "work_area_name": ["The work area name field is required."]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = MechanicRepositoryImpl(dio: dio);
      const info = MechanicPersonalInfoModel(
        fullName: 'Incomplete Mechanic',
        contactNumber: '',
        workAreaName: '',
      );

      final response = await repo.updateMechanicPersonalInfo(info);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['contact_number'], isNotNull);
    });
  });

  group('3. Riverpod State Management & Duplicate Prevention Tests', () {
    test('MechanicProfileUpdateNotifier updates state and prevents concurrent submissions', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await Future.delayed(const Duration(milliseconds: 100));
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Profile updated successfully",
                  "data": {
                    "id": 1,
                    "full_name": "Arun Kumar Updated",
                    "work_area_name": "Kochi",
                    "is_online": true,
                    "status": "APPROVED"
                  }
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(mechanicProfileUpdateProvider.notifier);
      const info = MechanicPersonalInfoModel(
        fullName: 'Arun Kumar Updated',
        contactNumber: '9887534574',
        workAreaName: 'Kochi',
      );

      // Start submission
      final future1 = notifier.submitProfile(info);
      expect(container.read(mechanicProfileUpdateProvider).isLoading, isTrue);

      // Second duplicate submission attempt should fail immediately
      final future2 = notifier.submitProfile(info);
      final res2 = await future2;
      expect(res2.success, isFalse);
      expect(res2.message, 'Submission already in progress.');

      final res1 = await future1;
      expect(res1.success, isTrue);
      expect(container.read(mechanicProfileUpdateProvider).isLoading, isFalse);

      // Verify that mechanicPersonalInfoProvider has updated with server profile data
      final updatedPersonal = container.read(mechanicPersonalInfoProvider);
      expect(updatedPersonal.fullName, 'Arun Kumar Updated');
      expect(updatedPersonal.workAreaName, 'Kochi');
      expect(updatedPersonal.status, 'APPROVED');
    });
  });

  group('4. MechanicPersonalInfoScreen Widget Integration Tests', () {
    testWidgets('Shows validation error if Full Name or Contact Number is empty', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MechanicPersonalInfoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Clear Full Name
      final nameFinder = find.widgetWithText(TextField, 'Enter your Full Name');
      await tester.ensureVisible(nameFinder);
      await tester.enterText(nameFinder, '');

      // Tap NEXT →
      final nextBtn = find.text('NEXT →');
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();

      expect(find.text('Please enter your full name'), findsOneWidget);
    });

    testWidgets('Valid submission dispatches API and navigates to Specialization screen', (tester) async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Mechanic profile updated successfully",
                  "data": {
                    "id": 99,
                    "full_name": "Arun Kumar",
                    "work_area_name": "Kochi, Kerala",
                    "is_online": true,
                    "status": "APPROVED"
                  }
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.mechanicPersonalInfo,
            onGenerateRoute: AppRouter.generateRoute,
            routes: {
              AppRouter.mechanicPersonalInfo: (_) => const MechanicPersonalInfoScreen(),
              AppRouter.mechanicSpecialization: (_) => const MechanicSpecializationScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure form has valid values (default initialized)
      expect(find.byType(MechanicPersonalInfoScreen), findsOneWidget);

      final nextBtn = find.text('NEXT →');
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      // Navigates to MechanicSpecializationScreen
      expect(find.byType(MechanicSpecializationScreen), findsOneWidget);
    });
  });
}
