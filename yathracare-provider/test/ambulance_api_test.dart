import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/ambulance_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/ambulance_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Ambulance Business Details Model & Serialization Tests', () {
    test(
        'AmbulanceBusinessDetailsModel.toJson produces exact requested body without branch_id when empty',
        () {
      const model = AmbulanceBusinessDetailsModel(
        businessName: 'ABC Ambulance Motors',
        ownerName: 'John Davis',
        locations: [
          AmbulanceLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json, {
        'business_name': 'ABC Ambulance Motors',
        'owner_name': 'John Davis',
        'locations': [
          {
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
          }
        ],
        'service_radius': '10km',
        'working_days': 'Mon-Sun',
        'working_hours': '09:00 AM-09:00 PM',
        'contact_number': '7559811652',
        'whatsapp_number': '7559811652',
        'email': 'example123@gmail.com',
      });
    });

    test(
        'AmbulanceBusinessDetailsModel.toJson includes dynamic branch_id when provided',
        () {
      const model = AmbulanceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Ambulance Motors',
        ownerName: 'John Davis',
        locations: [
          AmbulanceLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();
      expect(json['branch_id'], 'branch_1792744686_333');
    });

    test(
        'AmbulanceBusinessDetailsModel.fromJson parses exact verified backend response and matches branch_id',
        () {
      final backendResponse = {
        'success': true,
        'message': 'Business details saved successfully',
        'data': {
          'id': 2,
          'provider_id': 30,
          'branch_id': 'branch_1792744686_333',
          'branch': {
            'id': 'branch_1792744686_333',
            'name': 'Main Branch',
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
            'latitude': 9.9312,
            'longitude': 76.2673,
            'contact_number': '7559811652',
            'whatsapp_number': '7559811652',
            'working_days': 'Mon-Sun',
            'working_hours': '09:00 AM-09:00 PM',
            'is_primary': false,
            'enabled_service_category_ids': ['ambulance'],
            'is_document_verified': false,
            'status': 'ACTIVE',
            'created_at': '2026-10-23T08:38:06.000000Z',
            'updated_at': '2026-10-26T11:05:44.000000Z'
          },
          'business_name': 'ABC Ambulance Motors',
          'owner_name': 'John Davis',
          'email': 'example123@gmail.com',
          'working_days': 'Mon-Sun',
          'working_hours': '09:00 AM-09:00 PM',
          'contact_numbers': ['7559811652'],
          'whatsapp_numbers': ['7559811652'],
          'contact_number': '7559811652',
          'whatsapp_number': '7559811652',
          'landmark': 'Near Metro Pillar 320',
          'address': '123, MG Road, Kochi, Kerala - 682016',
          'locations': [
            {
              'id': 'branch_1792744686_333',
              'name': 'Main Branch',
              'address': '123, MG Road, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Pillar 320',
              'latitude': 9.9312,
              'longitude': 76.2673,
              'contact_number': '7559811652',
              'whatsapp_number': '7559811652',
              'working_days': 'Mon-Sun',
              'working_hours': '09:00 AM-09:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['ambulance'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T11:05:44.000000Z'
            }
          ],
          'branches': [
            {
              'id': 'branch_1792744686_333',
              'name': 'Main Branch',
              'address': '123, MG Road, Kochi, Kerala - 682016',
              'landmark': 'Near Metro Pillar 320',
              'latitude': 9.9312,
              'longitude': 76.2673,
              'contact_number': '7559811652',
              'whatsapp_number': '7559811652',
              'working_days': 'Mon-Sun',
              'working_hours': '09:00 AM-09:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['ambulance'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T11:05:44.000000Z'
            }
          ],
          'service_radius': '10km',
        }
      };

      final response = AmbulanceDetailsResponse.fromJson(backendResponse);
      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 2);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792744686_333');
      expect(data.businessName, 'ABC Ambulance Motors');
      expect(data.ownerName, 'John Davis');
      expect(data.email, 'example123@gmail.com');
      expect(data.workingDays, 'Mon-Sun');
      expect(data.workingHours, '09:00 AM-09:00 PM');
      expect(data.contactNumber, '7559811652');
      expect(data.whatsappNumber, '7559811652');
      expect(data.serviceRadius, '10km');
      expect(data.locations.length, 1);
      expect(data.branches?.length, 1);
      expect(data.branches?.first.enabledServiceCategoryIds, ['ambulance']);

      // Convert to ServiceBusinessDetailsModel
      final uiModel = data.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.ambulance,
        categoryTitle: 'Ambulance',
      );
      expect(uiModel.businessName, 'ABC Ambulance Motors');
      expect(uiModel.ownerName, 'John Davis');
      expect(uiModel.address, '123, MG Road, Kochi, Kerala - 682016');
      expect(uiModel.landmark, 'Near Metro Pillar 320');
      expect(uiModel.workingHours, '09:00 AM-09:00 PM');
      expect(uiModel.serviceArea, '10km');
    });
  });

  group('AmbulanceRepository API Contract Tests', () {
    late Dio dio;
    late AmbulanceRepository repository;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://test-api.yathracare.com/api'));
      repository = AmbulanceRepositoryImpl(dio: dio);
    });

    test('saveAmbulanceDetails performs POST to correct endpoint with payload',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, ApiEndpoints.ambulanceBusinessDetails);
          expect(options.data['branch_id'], 'branch_1792744686_333');
          expect(options.data['business_name'], 'ABC Ambulance Motors');
          expect(options.data['owner_name'], 'John Davis');
          expect(options.data['service_radius'], '10km');

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Business details saved successfully',
              'data': {
                'id': 2,
                'branch_id': 'branch_1792744686_333',
                'business_name': 'ABC Ambulance Motors',
                'owner_name': 'John Davis',
                'service_radius': '10km',
                'locations': [
                  {
                    'address': '123, MG Road, Kochi, Kerala - 682016',
                    'landmark': 'Near Metro Pillar 320'
                  }
                ],
                'working_days': 'Mon-Sun',
                'working_hours': '09:00 AM-09:00 PM',
                'contact_number': '7559811652',
                'whatsapp_number': '7559811652',
                'email': 'example123@gmail.com',
              }
            },
          ));
        },
      ));

      const payload = AmbulanceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Ambulance Motors',
        ownerName: 'John Davis',
        locations: [
          AmbulanceLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          )
        ],
        serviceRadius: '10km',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final res = await repository.saveAmbulanceDetails(payload);
      expect(res.success, isTrue);
      expect(res.data?.businessName, 'ABC Ambulance Motors');
      expect(res.data?.branchId, 'branch_1792744686_333');
    });

    test('getAmbulanceDetails performs GET with branch_id query parameter',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, ApiEndpoints.ambulanceBusinessDetails);
          expect(options.queryParameters['branch_id'], 'branch_1792744686_333');

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Loaded successfully',
              'data': {
                'id': 2,
                'branch_id': 'branch_1792744686_333',
                'business_name': 'ABC Ambulance Motors',
                'owner_name': 'John Davis',
                'service_radius': '10km',
                'locations': [
                  {
                    'address': '123, MG Road, Kochi, Kerala - 682016',
                    'landmark': 'Near Metro Pillar 320'
                  }
                ],
                'working_days': 'Mon-Sun',
                'working_hours': '09:00 AM-09:00 PM',
                'contact_number': '7559811652',
                'whatsapp_number': '7559811652',
                'email': 'example123@gmail.com',
              }
            },
          ));
        },
      ));

      final res = await repository.getAmbulanceDetails('branch_1792744686_333');
      expect(res.success, isTrue);
      expect(res.data?.businessName, 'ABC Ambulance Motors');
    });

    test('Handles 422 error response gracefully with readable error message',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 422,
              data: {
                'success': false,
                'message': 'The business_name field is required.',
              },
            ),
            type: DioExceptionType.badResponse,
          ));
        },
      ));

      const payload = AmbulanceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: '',
        ownerName: '',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final res = await repository.saveAmbulanceDetails(payload);
      expect(res.success, isFalse);
      expect(res.message, 'The business_name field is required.');
    });
  });

  group('Ambulance Submission Dispatch in BusinessDetailsScreen', () {
    testWidgets(
        'Selecting Ambulance and clicking Continue calls ambulanceRepositoryProvider with dynamic branch and form values',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyAmbulance = _SpyAmbulanceRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.ambulance}),
          ambulanceRepositoryProvider.overrideWithValue(spyAmbulance),
        ],
      );
      addTearDown(container.dispose);

      // Configure branch with dynamically selected branch ID
      final branch1 = container.read(branchesProvider).first;
      final configuredBranch = branch1.copyWith(
        id: 'branch_1792744686_333',
        name: 'Main Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        landmark: 'Near Metro Pillar 320',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        enabledServiceCategoryIds: {ServiceIdentifiers.ambulance},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);
      container.read(activeBranchTabProvider.notifier).state =
          'branch_1792744686_333';
      container.read(activeServiceTabProvider.notifier).state =
          ServiceIdentifiers.ambulance;

      // Populate Ambulance details in Provider
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.ambulance, 'Ambulance',
          branchId: 'branch_1792744686_333');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.ambulance,
        current.copyWith(
          businessName: 'ABC Ambulance Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi, Kerala - 682016',
          landmark: 'Near Metro Pillar 320',
          serviceArea: '10km',
          about: 'Emergency ambulance response service',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM-09:00 PM',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          email: 'example123@gmail.com',
        ),
        branchId: 'branch_1792744686_333',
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

      // Verify saveAmbulanceDetails was invoked with dynamically bound values
      expect(spyAmbulance.saveCount, equals(1));
      final payload = spyAmbulance.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('ABC Ambulance Motors'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.workingDays, equals('Mon-Sun'));
      expect(payload.workingHours, equals('09:00 AM-09:00 PM'));
      expect(payload.contactNumber, equals('7559811652'));
      expect(payload.whatsappNumber, equals('7559811652'));
      expect(payload.email, equals('example123@gmail.com'));
      expect(payload.locations, isNotEmpty);
      expect(payload.locations.first.address,
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.locations.first.landmark, equals('Near Metro Pillar 320'));

      // Check navigation to services-photos screen
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Failed Ambulance submission preserves form values and displays API error message',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyAmbulance = _SpyAmbulanceRepository()..shouldSucceed = false;

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.ambulance}),
          ambulanceRepositoryProvider.overrideWithValue(spyAmbulance),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      final configuredBranch = branch1.copyWith(
        id: 'branch_1792744686_333',
        name: 'Main Branch',
        address: '123, MG Road, Kochi, Kerala - 682016',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        enabledServiceCategoryIds: {ServiceIdentifiers.ambulance},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.ambulance, 'Ambulance',
          branchId: 'branch_1792744686_333');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.ambulance,
        current.copyWith(
          businessName: 'Failing Ambulance Station',
          ownerName: 'Test Owner',
          address: '123, MG Road, Kochi, Kerala - 682016',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          email: 'test@ambulance.com',
        ),
        branchId: 'branch_1792744686_333',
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

      // Verify that error message was presented
      expect(
          find.text('Server submission failed for Ambulance'), findsOneWidget);

      // Verify that the user did not navigate away
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Form values are preserved
      final savedDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1792744686_333:${ServiceIdentifiers.ambulance}'];
      expect(savedDetails?.businessName, equals('Failing Ambulance Station'));
    });

    testWidgets(
        'Reopening form fetches and populates saved Ambulance details from server',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyAmbulance = _SpyAmbulanceRepository();
      spyAmbulance.savedDetailsToReturn = const AmbulanceBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Previously Saved Ambulance Hub',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'saved@example.com',
        locations: [
          AmbulanceLocationItem(
            address: 'Saved Location Address',
            landmark: 'Near Metro',
          )
        ],
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.ambulance}),
          ambulanceRepositoryProvider.overrideWithValue(spyAmbulance),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.ambulance},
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

      // Verify that getAmbulanceDetails was called
      expect(spyAmbulance.getCount, equals(1));

      // Verify that provider state was populated with the loaded details
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.ambulance}'];
      expect(stateDetails, isNotNull);
      expect(
          stateDetails!.businessName, equals('Previously Saved Ambulance Hub'));
      expect(stateDetails.ownerName, equals('John Davis'));
      expect(stateDetails.workingHours, equals('09:00 AM-09:00 PM'));
      expect(stateDetails.email, equals('saved@example.com'));
    });
  });
}

class _SpyAmbulanceRepository implements AmbulanceRepository {
  int saveCount = 0;
  int getCount = 0;
  AmbulanceBusinessDetailsModel? lastSavedPayload;
  AmbulanceBusinessDetailsModel? savedDetailsToReturn;
  bool shouldSucceed = true;

  @override
  Future<AmbulanceDetailsResponse> saveAmbulanceDetails(
      AmbulanceBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const AmbulanceDetailsResponse(
        success: false,
        message: 'Server submission failed for Ambulance',
      );
    }
    return AmbulanceDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<AmbulanceDetailsResponse> getAmbulanceDetails(String branchId) async {
    getCount++;
    if (savedDetailsToReturn != null) {
      return AmbulanceDetailsResponse(
        success: true,
        message: 'Details loaded successfully',
        data: savedDetailsToReturn,
      );
    }
    return const AmbulanceDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}
