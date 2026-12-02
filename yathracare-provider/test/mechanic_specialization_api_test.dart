import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/mechanic/data/mechanic_repository.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_specialization_model.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_specialization_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_upload_documents_screen.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';

void main() {
  group('1. Mechanic Specialization Model & Serialization Tests', () {
    final sampleResponseJson = {
      "success": true,
      "message": "Mechanic specialization updated successfully",
      "data": {
        "mechanic_id": 105,
        "specialization_data": {
          "primary_specializations": ["Car Mechanic", "Car AC Repair"],
          "vehicle_categories": ["Four Wheeler / Car", "Electric Vehicle (EV)"],
          "vehicle_types": ["SUV", "Sedan"],
          "years_of_experience": "5-10 Yrs",
          "availability": "Full Time",
          "jobs_completed": 500,
          "brands_experienced": ["Maruti Suzuki", "Hyundai"],
          "service_types": ["Workshop Service", "Doorstep Service"],
          "working_days": ["Mon", "Tue", "Wed", "Thur", "Fri"],
          "start_time": "09:00 AM",
          "end_time": "09:00 PM",
          "working_distance": "15 Km",
          "certifications": ["ASE Certified", "EV Certified"]
        }
      }
    };

    test('MechanicSpecializationResponse.fromJson parses documented response fields safely', () {
      final response = MechanicSpecializationResponse.fromJson(sampleResponseJson);
      expect(response.success, isTrue);
      expect(response.message, 'Mechanic specialization updated successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.mechanicId, 105);
      expect(data.specializationData, isNotNull);

      final spec = data.specializationData!;
      expect(spec.primarySpecializations, containsAll(['Car Mechanic', 'Car AC Repair']));
      expect(spec.vehicleCategories, containsAll(['Four Wheeler / Car', 'Electric Vehicle (EV)']));
      expect(spec.vehicleTypes, containsAll(['SUV', 'Sedan']));
      expect(spec.yearsOfExperience, '5-10 Yrs');
      expect(spec.availability, 'Full Time');
      expect(spec.jobsCompleted, 500);
      expect(spec.brandsExperienced, containsAll(['Maruti Suzuki', 'Hyundai']));
      expect(spec.serviceTypes, containsAll(['Workshop Service', 'Doorstep Service']));
      expect(spec.workingDays, containsAll(['Mon', 'Tue', 'Wed', 'Thur', 'Fri']));
      expect(spec.startTime, '09:00 AM');
      expect(spec.endTime, '09:00 PM');
      expect(spec.workingDistance, '15 Km');
      expect(spec.certifications, containsAll(['ASE Certified', 'EV Certified']));
    });

    test('MechanicSpecializationModel.toJson produces exact 13 keys at root level with proper types', () {
      const model = MechanicSpecializationModel(
        primarySpecializations: {'Car Mechanic', 'Oil Change'},
        vehicleCategories: {'Four Wheeler / Car', 'Commercial Vehicle'},
        vehicleTypes: {'SUV', 'Trucks'},
        yearsOfExperience: '3-5 Yrs',
        availability: 'Part Time',
        jobsCompleted: 350,
        brandsExperienced: {'Tata', 'Mahindra'},
        serviceTypes: {'Doorstep Service', 'Roadside Assistance'},
        workingDays: {'Mon', 'Wed', 'Fri'},
        startTime: '08:00 AM',
        endTime: '06:00 PM',
        workingDistance: '25 Km',
        certifications: {'Bosch Certified'},
      );

      final json = model.toJson();

      // Root level keys check - exactly 13 keys
      expect(json.keys.length, 13);
      expect(json.containsKey('primary_specializations'), isTrue);
      expect(json.containsKey('vehicle_categories'), isTrue);
      expect(json.containsKey('vehicle_types'), isTrue);
      expect(json.containsKey('years_of_experience'), isTrue);
      expect(json.containsKey('availability'), isTrue);
      expect(json.containsKey('jobs_completed'), isTrue);
      expect(json.containsKey('brands_experienced'), isTrue);
      expect(json.containsKey('service_types'), isTrue);
      expect(json.containsKey('working_days'), isTrue);
      expect(json.containsKey('start_time'), isTrue);
      expect(json.containsKey('end_time'), isTrue);
      expect(json.containsKey('working_distance'), isTrue);
      expect(json.containsKey('certifications'), isTrue);

      // Verify no outer wrapper
      expect(json.containsKey('specialization_data'), isFalse);
      expect(json.containsKey('profile'), isFalse);

      // Strict data types validation
      expect(json['primary_specializations'], isA<List<String>>());
      expect(json['vehicle_categories'], isA<List<String>>());
      expect(json['vehicle_types'], isA<List<String>>());
      expect(json['years_of_experience'], isA<String>());
      expect(json['availability'], isA<String>());
      expect(json['jobs_completed'], isA<int>()); // MUST be integer
      expect(json['brands_experienced'], isA<List<String>>());
      expect(json['service_types'], isA<List<String>>());
      expect(json['working_days'], isA<List<String>>());
      expect(json['start_time'], isA<String>());
      expect(json['end_time'], isA<String>());
      expect(json['working_distance'], isA<String>());
      expect(json['certifications'], isA<List<String>>());

      // Values check
      expect(json['jobs_completed'], 350);
      expect(json['years_of_experience'], '3-5 Yrs');
      expect(json['availability'], 'Part Time');
      expect(json['working_distance'], '25 Km');
    });
  });

  group('2. MechanicRepository Dio Integration Tests', () {
    test('saveMechanicSpecialization submits POST /mechanic/specialization and parses response', () async {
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
                  "message": "Mechanic specialization updated successfully",
                  "data": {
                    "mechanic_id": 105,
                    "specialization_data": options.data,
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = MechanicRepositoryImpl(dio: dio);
      const spec = MechanicSpecializationModel(
        primarySpecializations: {'Car Mechanic', 'Car AC Repair'},
        vehicleCategories: {'Four Wheeler / Car'},
        vehicleTypes: {'SUV', 'Sedan'},
        yearsOfExperience: '5-10 Yrs',
        availability: 'Full Time',
        jobsCompleted: 500,
        brandsExperienced: {'Maruti Suzuki', 'Hyundai'},
        serviceTypes: {'Workshop Service'},
        workingDays: {'Mon', 'Tue', 'Wed', 'Thur', 'Fri'},
        startTime: '09:00 AM',
        endTime: '09:00 PM',
        workingDistance: '15 Km',
        certifications: {'ASE Certified'},
      );

      final response = await repo.saveMechanicSpecialization(spec);

      expect(response.success, isTrue);
      expect(response.message, 'Mechanic specialization updated successfully');
      expect(response.data?.mechanicId, 105);
      expect(capturedPath, ApiEndpoints.mechanicSpecialization);
      expect(capturedPayload?['jobs_completed'], 500);
      expect(capturedPayload?['primary_specializations'], contains('Car Mechanic'));
      expect(capturedPayload?.containsKey('specialization_data'), isFalse);
    });

    test('saveMechanicSpecialization handles 422 validation errors gracefully', () async {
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
                      "primary_specializations": ["At least one primary specialization is required."],
                      "jobs_completed": ["The jobs completed field must be an integer."]
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = MechanicRepositoryImpl(dio: dio);
      const spec = MechanicSpecializationModel(
        primarySpecializations: {},
        jobsCompleted: 0,
      );

      final response = await repo.saveMechanicSpecialization(spec);

      expect(response.success, isFalse);
      expect(response.message, contains('The given data was invalid.'));
      expect(response.errors?['primary_specializations'], isNotNull);
      expect(response.errors?['jobs_completed'], isNotNull);
    });
  });

  group('3. Riverpod State Management & Duplicate Prevention Tests', () {
    test('MechanicSpecializationUpdateNotifier updates state and blocks concurrent requests', () async {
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
                  "message": "Specialization saved successfully",
                  "data": {
                    "mechanic_id": 105,
                    "specialization_data": options.data,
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

      final notifier = container.read(mechanicSpecializationUpdateProvider.notifier);
      const spec = MechanicSpecializationModel(
        jobsCompleted: 450,
      );

      // Start submission
      final future1 = notifier.submitSpecialization(spec);
      expect(container.read(mechanicSpecializationUpdateProvider).isLoading, isTrue);

      // Second concurrent submission attempt should fail immediately
      final future2 = notifier.submitSpecialization(spec);
      final res2 = await future2;
      expect(res2.success, isFalse);
      expect(res2.message, 'Submission already in progress.');

      final res1 = await future1;
      expect(res1.success, isTrue);
      expect(container.read(mechanicSpecializationUpdateProvider).isLoading, isFalse);

      // Verify specialization state updated
      final updatedSpec = container.read(mechanicSpecializationProvider);
      expect(updatedSpec.jobsCompleted, 450);
    });
  });

  group('4. MechanicSpecializationScreen Widget Integration Tests', () {
    testWidgets('Valid submission dispatches API and navigates to Document Upload screen', (tester) async {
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
                  "message": "Mechanic specialization updated successfully",
                  "data": {
                    "mechanic_id": 105,
                    "specialization_data": {
                      "primary_specializations": ["Car Mechanic", "Car AC Repair"],
                      "vehicle_categories": ["Four Wheeler / Car"],
                      "vehicle_types": ["SUV", "Sedan"],
                      "years_of_experience": "5-10 Yrs",
                      "availability": "Full Time",
                      "jobs_completed": 500,
                      "brands_experienced": ["Maruti Suzuki", "Hyundai"],
                      "service_types": ["Workshop Service"],
                      "working_days": ["Mon", "Tue", "Wed", "Thur", "Fri"],
                      "start_time": "09:00 AM",
                      "end_time": "09:00 PM",
                      "working_distance": "15 Km",
                      "certifications": ["ASE Certified"]
                    }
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
            initialRoute: AppRouter.mechanicSpecialization,
            onGenerateRoute: AppRouter.generateRoute,
            routes: {
              AppRouter.mechanicSpecialization: (_) => const MechanicSpecializationScreen(),
              AppRouter.mechanicUploadDocuments: (_) => const MechanicUploadDocumentsScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MechanicSpecializationScreen), findsOneWidget);

      final nextBtn = find.text('NEXT →');
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      // Successfully navigated to MechanicUploadDocumentsScreen
      expect(find.byType(MechanicUploadDocumentsScreen), findsOneWidget);
    });

    testWidgets('Shows validation error if jobs completed is cleared or zero', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MechanicSpecializationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find jobs completed text field and clear it
      final jobsFinder = find.widgetWithText(TextField, '500');
      expect(jobsFinder, findsOneWidget);
      await tester.ensureVisible(jobsFinder);
      await tester.enterText(jobsFinder, '0');

      final nextBtn = find.text('NEXT →');
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pump();

      expect(find.text('Please enter valid total jobs completed'), findsOneWidget);
    });
  });
}

