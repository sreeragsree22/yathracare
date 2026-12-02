import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/pollution_check_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/pollution_check_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Pollution Check Business Details Model & Serialization Tests', () {
    test(
        'PollutionCheckBusinessDetailsModel.toJson produces exact requested body',
        () {
      const model = PollutionCheckBusinessDetailsModel(
        branchId: 'branch_1792823930_793',
        businessName: 'ABC Pollution Check Motors',
        ownerName: 'John Davis',
        locations: [
          PollutionCheckLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        about: 'Pollution testing and certification services',
        yearsOfExperience: 5,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-08:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json, {
        'branch_id': 'branch_1792823930_793',
        'business_name': 'ABC Pollution Check Motors',
        'owner_name': 'John Davis',
        'locations': [
          {
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
          }
        ],
        'service_radius': '10km',
        'about': 'Pollution testing and certification services',
        'years_of_experience': 5,
        'languages_known': ['Malayalam', 'English', 'Hindi'],
        'working_days': 'Mon-Sun',
        'working_hours': '09:00 AM-08:00 PM',
        'contact_number': '7559811652',
        'whatsapp_number': '7559811652',
        'email': 'example123@gmail.com',
      });
    });

    test(
        'PollutionCheckBusinessDetailsModel.fromJson parses exact verified backend response and matches branch_id',
        () {
      final backendResponse = {
        'success': true,
        'message': 'Business details saved successfully',
        'data': {
          'id': 3,
          'provider_id': 30,
          'branch_id': 'branch_1792823930_793',
          'branch': {
            'id': 'branch_1792823930_793',
            'name': 'Main Branch',
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
            'latitude': 9.9312,
            'longitude': 76.2673,
            'contact_number': '7559811652',
            'whatsapp_number': '7559811652',
            'working_days': 'Mon-Sun',
            'working_hours': '09:00 AM-08:00 PM',
            'is_primary': false,
            'enabled_service_category_ids': ['pollution_check'],
            'is_document_verified': false,
            'status': 'ACTIVE',
            'created_at': '2026-10-24T06:38:50.000000Z',
            'updated_at': '2026-10-26T09:08:34.000000Z'
          },
          'business_name': 'ABC Pollution Check Motors',
          'owner_name': 'John Davis',
          'email': 'example123@gmail.com',
          'service_area': '10km',
          'working_days': 'Mon-Sun',
          'working_hours': '09:00 AM-08:00 PM',
          'contact_numbers': ['7559811652'],
          'whatsapp_numbers': ['7559811652'],
          'contact_number': '7559811652',
          'whatsapp_number': '7559811652',
          'locations': [
            {
              'id': 'branch_1793003284_191',
              'name': 'Main Branch',
              'address': 'MG Road, Ernakulam, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Station',
              'latitude': null,
              'longitude': null,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sun',
              'working_hours': '24 Hours',
              'is_primary': true,
              'enabled_service_category_ids': ['ev_charging'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-26T08:28:04.000000Z',
              'updated_at': '2026-10-26T08:34:31.000000Z'
            }
          ],
          'branches': [
            {
              'id': 'branch_1793003284_191',
              'name': 'EV Station Branch',
              'address': 'MG Road, Ernakulam, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Station',
              'latitude': null,
              'longitude': null,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sun',
              'working_hours': '24 Hours',
              'is_primary': true,
              'enabled_service_category_ids': ['ev_charging'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-26T08:28:04.000000Z',
              'updated_at': '2026-10-26T08:34:31.000000Z'
            },
            {
              'id': 'branch_1792823930_793',
              'name': 'Main Branch',
              'address': '123, MG Road, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Pillar 320',
              'latitude': 9.9312,
              'longitude': 76.2673,
              'contact_number': '7559811652',
              'whatsapp_number': '7559811652',
              'working_days': 'Mon-Sun',
              'working_hours': '09:00 AM-08:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['pollution_check'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-24T06:38:50.000000Z',
              'updated_at': '2026-10-26T09:08:34.000000Z'
            }
          ],
          'service_radius': '10km',
          'about': 'Pollution testing and certification services',
          'years_of_experience': 5,
          'languages_known': ['Malayalam', 'English', 'Hindi'],
          'languages': ['Malayalam', 'English', 'Hindi']
        }
      };

      final response = PollutionCheckDetailsResponse.fromJson(backendResponse);

      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 3);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792823930_793');
      expect(data.businessName, 'ABC Pollution Check Motors');
      expect(data.ownerName, 'John Davis');
      expect(data.email, 'example123@gmail.com');
      expect(data.serviceRadius, '10km');
      expect(data.workingDays, 'Mon-Sun');
      expect(data.workingHours, '09:00 AM-08:00 PM');
      expect(data.contactNumber, '7559811652');
      expect(data.whatsappNumber, '7559811652');
      expect(data.yearsOfExperience, 5);
      expect(data.languagesKnown, ['Malayalam', 'English', 'Hindi']);
      expect(data.about, 'Pollution testing and certification services');

      // Requirement 5 Verification: Confirm toServiceBusinessDetailsModel uses branch_id to match the correct branch
      // (not the first branch in branches which is EV Charging)
      final serviceModel = data.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.pollutionCheck,
        categoryTitle: 'Pollution Check',
      );

      expect(serviceModel.categoryId, ServiceIdentifiers.pollutionCheck);
      expect(serviceModel.businessName, 'ABC Pollution Check Motors');
      expect(serviceModel.ownerName, 'John Davis');
      expect(serviceModel.address, '123, MG Road, Kochi, Kerala - 682016');
      expect(serviceModel.landmark, 'Near Metro Pillar 320');
      expect(serviceModel.workingHours, '09:00 AM-08:00 PM');
      expect(serviceModel.workingDays, 'Mon-Sun');
      expect(serviceModel.contactNumbers, ['7559811652']);
      expect(serviceModel.whatsappNumbers, ['7559811652']);
      expect(serviceModel.yearsOfExperience, 5);
      expect(serviceModel.languages, ['Malayalam', 'English', 'Hindi']);
      expect(serviceModel.isManuallyEdited, isTrue);
    });

    test(
        'PollutionCheckBusinessDetailsModel handles fallback equivalent fields and deduplicates languages',
        () {
      final json = {
        'branch_id': 'b1',
        'business_name': 'Pollution Lab',
        'owner_name': 'Owner',
        'service_area': '12km',
        'contact_numbers': ['9999999999'],
        'whatsapp_numbers': ['8888888888'],
        'languages': ['English', 'Malayalam', 'English'],
        'years_of_experience': '4',
        'working_days': 'Mon-Fri',
        'working_hours': '09:00 AM - 06:00 PM',
        'email': 'lab@test.com',
      };

      final model = PollutionCheckBusinessDetailsModel.fromJson(json);
      expect(model.serviceRadius, '12km');
      expect(model.contactNumber, '9999999999');
      expect(model.whatsappNumber, '8888888888');
      expect(model.languagesKnown, ['English', 'Malayalam']); // deduplicated
      expect(model.yearsOfExperience, 4);
    });
  });

  group('PollutionCheckRepository Network Contract Tests', () {
    late Dio testDio;
    late PollutionCheckRepository repo;

    setUp(() {
      testDio =
          Dio(BaseOptions(baseUrl: 'https://test.api.yathracare.com/api'));
      repo = PollutionCheckRepositoryImpl(dio: testDio);
    });

    test('savePollutionCheckDetails successfully posts to configured endpoint',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.pollutionCheckBusinessDetails);
            expect(options.method, 'POST');
            final data = options.data as Map<String, dynamic>;
            expect(data['branch_id'], 'branch_1792823930_793');
            expect(data['business_name'], 'ABC Pollution Check Motors');
            expect(data['owner_name'], 'John Davis');
            expect(data['locations'], isA<List>());
            expect(data['working_hours'], '09:00 AM-08:00 PM');
            expect(data['years_of_experience'], 5);
            expect(data['languages_known'], ['Malayalam', 'English', 'Hindi']);

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Business details saved successfully',
                  'data': {
                    'branch_id': 'branch_1792823930_793',
                    'business_name': 'ABC Pollution Check Motors',
                    'owner_name': 'John Davis',
                    'locations': [
                      {
                        'address': '123 MG Road',
                        'landmark': 'Pillar 320',
                      }
                    ],
                    'service_radius': '10km',
                    'about': 'Pollution testing services',
                    'years_of_experience': 5,
                    'languages_known': ['Malayalam', 'English', 'Hindi'],
                    'working_days': 'Mon-Sun',
                    'working_hours': '09:00 AM-08:00 PM',
                    'contact_number': '7559811652',
                    'whatsapp_number': '7559811652',
                    'email': 'example123@gmail.com',
                  },
                },
              ),
            );
          },
        ),
      );

      const payload = PollutionCheckBusinessDetailsModel(
        branchId: 'branch_1792823930_793',
        businessName: 'ABC Pollution Check Motors',
        ownerName: 'John Davis',
        locations: [
          PollutionCheckLocationItem(
            address: '123 MG Road',
            landmark: 'Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        about: 'Pollution testing services',
        yearsOfExperience: 5,
        languagesKnown: ['Malayalam', 'English', 'Hindi'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-08:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final result = await repo.savePollutionCheckDetails(payload);
      expect(result.success, isTrue);
      expect(result.message, 'Business details saved successfully');
      expect(result.data?.businessName, 'ABC Pollution Check Motors');
    });

    test(
        'getPollutionCheckDetails passes branch_id query param and parses response',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.pollutionCheckBusinessDetails);
            expect(options.method, 'GET');
            expect(
                options.queryParameters['branch_id'], 'branch_1792823930_793');

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Details loaded',
                  'data': {
                    'branch_id': 'branch_1792823930_793',
                    'business_name': 'Saved Pollution Hub',
                    'owner_name': 'John',
                    'locations': [],
                    'service_radius': '10km',
                    'about': 'About lab',
                    'years_of_experience': 5,
                    'languages_known': ['English'],
                    'working_days': 'Mon-Sun',
                    'working_hours': '09:00 AM-08:00 PM',
                    'contact_number': '7559811652',
                    'whatsapp_number': '7559811652',
                    'email': 'example123@gmail.com',
                  },
                },
              ),
            );
          },
        ),
      );

      final result =
          await repo.getPollutionCheckDetails('branch_1792823930_793');
      expect(result.success, isTrue);
      expect(result.data?.businessName, 'Saved Pollution Hub');
      expect(result.data?.branchId, 'branch_1792823930_793');
    });

    test('getPollutionCheckDetails handles 404 gracefully', () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 404,
                  data: {'message': 'Not Found'},
                ),
              ),
            );
          },
        ),
      );

      final result = await repo.getPollutionCheckDetails('non_existent_branch');
      expect(result.success, isFalse);
      expect(result.message, 'No saved details found for this branch');
    });

    test('savePollutionCheckDetails handles 422 server validation error',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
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

      const payload = PollutionCheckBusinessDetailsModel(
        branchId: 'b1',
        businessName: '',
        ownerName: 'John',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-08:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'test@test.com',
      );

      final result = await repo.savePollutionCheckDetails(payload);
      expect(result.success, isFalse);
      expect(result.message, 'The business name field is required.');
      expect(result.errors?['business_name'], isNotNull);
    });
  });

  group('Pollution Check Submission Dispatch in BusinessDetailsScreen', () {
    testWidgets(
        'Selecting Pollution Check and clicking Continue calls pollutionCheckRepositoryProvider with dynamic branch and form values',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyPollutionCheck = _SpyPollutionCheckRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.pollutionCheck}),
          pollutionCheckRepositoryProvider.overrideWithValue(spyPollutionCheck),
        ],
      );
      addTearDown(container.dispose);

      // Configure branch with dynamically selected branch ID
      final branch1 = container.read(branchesProvider).first;
      final configuredBranch = branch1.copyWith(
        id: 'branch_1792823930_793',
        name: 'Main Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Pillar 320',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        enabledServiceCategoryIds: {ServiceIdentifiers.pollutionCheck},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);
      container.read(activeBranchTabProvider.notifier).state =
          'branch_1792823930_793';
      container.read(activeServiceTabProvider.notifier).state =
          ServiceIdentifiers.pollutionCheck;

      // Populate Pollution Check details in Provider
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.pollutionCheck, 'Pollution Check',
          branchId: 'branch_1792823930_793');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.pollutionCheck,
        current.copyWith(
          businessName: 'ABC Pollution Check Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi, Kerala - 682016',
          landmark: 'Near Metro Pillar 320',
          serviceArea: '10km',
          about: 'Pollution testing and certification services',
          yearsOfExperience: 5,
          languages: ['Malayalam', 'English', 'Hindi'],
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM-08:00 PM',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          email: 'example123@gmail.com',
        ),
        branchId: 'branch_1792823930_793',
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const BusinessDetailsScreen(),
            routes: {
              AppRouter.servicesPhotos: (context) => const Scaffold(
                    body: Text('SERVICES_PHOTOS_SCREEN'),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap CONTINUE button
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify savePollutionCheckDetails was invoked with dynamically bound values
      expect(spyPollutionCheck.saveCount, equals(1));
      final payload = spyPollutionCheck.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals('branch_1792823930_793'));
      expect(payload.businessName, equals('ABC Pollution Check Motors'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.workingHours, equals('09:00 AM-08:00 PM'));
      expect(payload.workingDays, equals('Mon-Sun'));
      expect(payload.contactNumber, equals('7559811652'));
      expect(payload.whatsappNumber, equals('7559811652'));
      expect(payload.email, equals('example123@gmail.com'));
      expect(payload.yearsOfExperience, equals(5));
      expect(payload.languagesKnown,
          containsAll(['Malayalam', 'English', 'Hindi']));
      expect(payload.about,
          equals('Pollution testing and certification services'));
      expect(payload.locations, isNotEmpty);
      expect(payload.locations.first.address,
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.locations.first.landmark, equals('Near Metro Pillar 320'));

      // Successfully navigated to servicesPhotos
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Failed submission preserves form values and displays API error message',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyPollutionCheck = _SpyPollutionCheckRepository();
      spyPollutionCheck.shouldSucceed = false;

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.pollutionCheck}),
          pollutionCheckRepositoryProvider.overrideWithValue(spyPollutionCheck),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi, Kerala - 682016',
              landmark: 'Near Metro Pillar 320',
              contactNumber: '7559811652',
              whatsappNumber: '7559811652',
              enabledServiceCategoryIds: {ServiceIdentifiers.pollutionCheck},
            ),
          );

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.pollutionCheck, 'Pollution Check',
          branchId: 'branch_1');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.pollutionCheck,
        current.copyWith(
          businessName: 'Unsaved Pollution Lab',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          yearsOfExperience: 3,
          languages: ['Malayalam'],
        ),
        branchId: 'branch_1',
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const BusinessDetailsScreen(),
            routes: {
              AppRouter.servicesPhotos: (context) => const Scaffold(
                    body: Text('SERVICES_PHOTOS_SCREEN'),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Verify SnackBar with error is shown
      expect(find.text('Server submission failed for Pollution Check'),
          findsOneWidget);

      // Verify we stayed on BusinessDetailsScreen and didn't navigate
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Verify form values remain preserved in provider state and input fields
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.pollutionCheck}'];
      expect(stateDetails?.businessName, 'Unsaved Pollution Lab');
    });

    testWidgets(
        'Reopening form fetches and populates saved Pollution Check details from server',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyPollutionCheck = _SpyPollutionCheckRepository();
      spyPollutionCheck.savedDetailsToReturn =
          const PollutionCheckBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Previously Saved Pollution Center',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        about: 'Testing & emission certification',
        yearsOfExperience: 5,
        languagesKnown: ['English', 'Malayalam'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-08:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'saved@example.com',
        locations: [
          PollutionCheckLocationItem(
            address: 'Saved Location Address',
            landmark: 'Near Metro',
          )
        ],
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.pollutionCheck}),
          pollutionCheckRepositoryProvider.overrideWithValue(spyPollutionCheck),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.pollutionCheck},
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: const BusinessDetailsScreen(),
            routes: {
              AppRouter.servicesPhotos: (context) => const Scaffold(
                    body: Text('SERVICES_PHOTOS_SCREEN'),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify that getPollutionCheckDetails was called
      expect(spyPollutionCheck.getCount, equals(1));

      // Verify that provider state was populated with the loaded details
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.pollutionCheck}'];
      expect(stateDetails, isNotNull);
      expect(stateDetails!.businessName,
          equals('Previously Saved Pollution Center'));
      expect(stateDetails.ownerName, equals('John Davis'));
      expect(stateDetails.workingHours, equals('09:00 AM-08:00 PM'));
      expect(stateDetails.email, equals('saved@example.com'));
      expect(stateDetails.about, equals('Testing & emission certification'));
      expect(stateDetails.yearsOfExperience, equals(5));
      expect(stateDetails.languages, containsAll(['English', 'Malayalam']));
    });
  });
}

class _SpyPollutionCheckRepository implements PollutionCheckRepository {
  int saveCount = 0;
  int getCount = 0;
  PollutionCheckBusinessDetailsModel? lastSavedPayload;
  PollutionCheckBusinessDetailsModel? savedDetailsToReturn;
  bool shouldSucceed = true;

  @override
  Future<PollutionCheckDetailsResponse> savePollutionCheckDetails(
      PollutionCheckBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const PollutionCheckDetailsResponse(
        success: false,
        message: 'Server submission failed for Pollution Check',
      );
    }
    return PollutionCheckDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<PollutionCheckDetailsResponse> getPollutionCheckDetails(
      String branchId) async {
    getCount++;
    if (savedDetailsToReturn != null) {
      return PollutionCheckDetailsResponse(
        success: true,
        message: 'Details loaded successfully',
        data: savedDetailsToReturn,
      );
    }
    return const PollutionCheckDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}
