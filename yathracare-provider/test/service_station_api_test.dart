import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_station_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/service_station_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Service Station Business Details Model & Serialization Tests', () {
    test(
        'ServiceStationBusinessDetailsModel.toJson produces exact requested body',
        () {
      const model = ServiceStationBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Metro Auto Service Hub',
        ownerName: 'Arun Kumar',
        locations: [
          ServiceStationLocationItem(
            address: '45, Marine Drive, Ernakulam, Kochi, Kerala - 682031',
            landmark: 'Opposite High Court Junction',
          ),
        ],
        serviceRadius: '15km',
        vehiclesSupported: [
          'Two Wheeler / Bike',
          'Four Wheeler / Car',
          'Electric Vehicle (EV)',
        ],
        brandsSupported: [
          'Maruti Suzuki',
          'Hyundai',
          'Tata',
          'Honda',
        ],
        about:
            'Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.',
        workingDays: 'Mon-Sat',
        workingHours: '08:30 AM - 07:30 PM',
        contactNumber: '9876543210',
        whatsappNumber: '9876543211',
        email: 'metroautoservice@example.com',
      );

      final json = model.toJson();

      expect(json['branch_id'], 'branch_1792744686_333');
      expect(json['business_name'], 'Metro Auto Service Hub');
      expect(json['owner_name'], 'Arun Kumar');
      expect(json['service_radius'], '15km');
      expect(json['vehicles_supported'], [
        'Two Wheeler / Bike',
        'Four Wheeler / Car',
        'Electric Vehicle (EV)',
      ]);
      expect(json['brands_supported'], [
        'Maruti Suzuki',
        'Hyundai',
        'Tata',
        'Honda',
      ]);
      expect(json['about'],
          'Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.');
      expect(json['working_days'], 'Mon-Sat');
      expect(json['working_hours'], '08:30 AM - 07:30 PM');
      expect(json['contact_number'], '9876543210');
      expect(json['whatsapp_number'], '9876543211');
      expect(json['email'], 'metroautoservice@example.com');

      // Verify locations is an array of objects with address and landmark
      expect(json['locations'], isA<List>());
      final locationsList = json['locations'] as List;
      expect(locationsList.length, 1);
      expect(locationsList[0], {
        'address': '45, Marine Drive, Ernakulam, Kochi, Kerala - 682031',
        'landmark': 'Opposite High Court Junction',
      });
    });

    test(
        'ServiceStationBusinessDetailsModel.fromJson parses exact verified backend response',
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
            "contact_number": "9876543210",
            "whatsapp_number": "9876543211",
            "working_days": "Mon-Sun",
            "working_hours": "08:30 AM - 07:30 PM",
            "is_primary": false,
            "enabled_service_category_ids": [
              "taxi_service",
              "workshop",
              "fuel",
              "doorstep_service",
              "towing",
              "service_station",
              "ev_charging",
              "pollution_check"
            ],
            "is_document_verified": false,
            "status": "ACTIVE",
            "created_at": "2026-10-23T08:38:06.000000Z",
            "updated_at": "2026-10-26T07:31:59.000000Z"
          },
          "business_name": "Metro Auto Service Hub",
          "owner_name": "Arun Kumar",
          "email": "metroautoservice@example.com",
          "service_area": "15km",
          "working_days": "Mon-Sat",
          "working_hours": "08:30 AM - 07:30 PM",
          "contact_numbers": ["9876543210"],
          "whatsapp_numbers": ["9876543211"],
          "contact_number": "9876543210",
          "whatsapp_number": "9876543211",
          "locations": [
            {
              "id": "branch_1792993865_730",
              "name": "Main Branch",
              "address":
                  "45, Marine Drive, Ernakulam, Kochi, Kerala - 682031",
              "landmark": "Opposite High Court Junction",
              "latitude": null,
              "longitude": null,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "08:30 AM - 07:30 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["service_station"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-26T05:51:05.000000Z",
              "updated_at": "2026-10-26T07:31:59.000000Z"
            }
          ],
          "branches": [
            {
              "id": "branch_1792993865_730",
              "name": "Main Branch",
              "address":
                  "45, Marine Drive, Ernakulam, Kochi, Kerala - 682031",
              "landmark": "Opposite High Court Junction",
              "latitude": null,
              "longitude": null,
              "contact_number": "7559811652",
              "whatsapp_number": "7559811652",
              "working_days": "Mon-Sun",
              "working_hours": "08:30 AM - 07:30 PM",
              "is_primary": true,
              "enabled_service_category_ids": ["service_station"],
              "is_document_verified": false,
              "status": "ACTIVE",
              "created_at": "2026-10-26T05:51:05.000000Z",
              "updated_at": "2026-10-26T07:31:59.000000Z"
            }
          ],
          "service_radius": "15km",
          "vehicles_supported": [
            "Two Wheeler / Bike",
            "Four Wheeler / Car",
            "Electric Vehicle (EV)"
          ],
          "brands_supported": [
            "Maruti Suzuki",
            "Hyundai",
            "Tata",
            "Honda"
          ],
          "about":
              "Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.",
          "vehicles_serviced": [
            "Two Wheeler / Bike",
            "Four Wheeler / Car",
            "Electric Vehicle (EV)"
          ],
          "brands": [
            "Maruti Suzuki",
            "Hyundai",
            "Tata",
            "Honda"
          ]
        }
      };

      final response =
          ServiceStationDetailsResponse.fromJson(backendResponse);

      expect(response.success, isTrue);
      expect(response.message, 'Business details saved successfully');
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 2);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792744686_333');
      expect(data.businessName, 'Metro Auto Service Hub');
      expect(data.ownerName, 'Arun Kumar');
      expect(data.email, 'metroautoservice@example.com');
      expect(data.serviceRadius, '15km');
      expect(data.workingDays, 'Mon-Sat');
      expect(data.workingHours, '08:30 AM - 07:30 PM');
      expect(data.contactNumber, '9876543210');
      expect(data.whatsappNumber, '9876543211');
      expect(data.vehiclesSupported, [
        'Two Wheeler / Bike',
        'Four Wheeler / Car',
        'Electric Vehicle (EV)',
      ]);
      expect(data.brandsSupported, [
        'Maruti Suzuki',
        'Hyundai',
        'Tata',
        'Honda',
      ]);
      expect(data.about,
          'Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.');
      expect(data.locations.length, 1);
      expect(data.locations[0].address,
          '45, Marine Drive, Ernakulam, Kochi, Kerala - 682031');
      expect(data.locations[0].landmark, 'Opposite High Court Junction');

      // Verify conversion to ServiceBusinessDetailsModel for presentation layer
      final serviceModel = data.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.serviceStation,
        categoryTitle: 'Service Station',
      );
      expect(serviceModel.categoryId, ServiceIdentifiers.serviceStation);
      expect(serviceModel.businessName, 'Metro Auto Service Hub');
      expect(serviceModel.ownerName, 'Arun Kumar');
      expect(serviceModel.address,
          '123, MG Road, Kochi, Kerala- 682016'); // from branch
      expect(serviceModel.workingHours, '08:30 AM - 07:30 PM');
      expect(serviceModel.workingDays, 'Mon-Sat');
      expect(serviceModel.contactNumbers, ['9876543210']);
      expect(serviceModel.whatsappNumbers, ['9876543211']);
      expect(serviceModel.brands, [
        'Maruti Suzuki',
        'Hyundai',
        'Tata',
        'Honda',
      ]);
      expect(serviceModel.supportedVehicleTypes, [
        'Two Wheeler / Bike',
        'Four Wheeler / Car',
        'Electric Vehicle (EV)',
      ]);
      expect(serviceModel.isManuallyEdited, isTrue);
    });
  });

  group('ServiceStationRepository Network Contract Tests', () {
    late Dio testDio;
    late ServiceStationRepository repo;

    setUp(() {
      testDio = Dio(BaseOptions(baseUrl: 'https://test.api.yathracare.com/api'));
      repo = ServiceStationRepositoryImpl(dio: testDio);
    });

    test('saveServiceStationDetails successfully posts to configured endpoint',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.serviceStationBusinessDetails);
            expect(options.method, 'POST');
            final data = options.data as Map<String, dynamic>;
            expect(data['branch_id'], 'branch_1792744686_333');
            expect(data['business_name'], 'Metro Auto Service Hub');
            expect(data['owner_name'], 'Arun Kumar');
            expect(data['locations'], isA<List>());
            expect(data['working_hours'], '08:30 AM - 07:30 PM');

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Business details saved successfully',
                  'data': {
                    'branch_id': 'branch_1792744686_333',
                    'business_name': 'Metro Auto Service Hub',
                    'owner_name': 'Arun Kumar',
                    'locations': [
                      {
                        'address': '45 Marine Drive',
                        'landmark': 'High Court',
                      }
                    ],
                    'service_radius': '15km',
                    'vehicles_supported': ['Two Wheeler / Bike'],
                    'brands_supported': ['Honda'],
                    'about': 'Station about',
                    'working_days': 'Mon-Sat',
                    'working_hours': '08:30 AM - 07:30 PM',
                    'contact_number': '9876543210',
                    'whatsapp_number': '9876543211',
                    'email': 'metro@test.com',
                  },
                },
              ),
            );
          },
        ),
      );

      const payload = ServiceStationBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'Metro Auto Service Hub',
        ownerName: 'Arun Kumar',
        locations: [
          ServiceStationLocationItem(
            address: '45 Marine Drive',
            landmark: 'High Court',
          ),
        ],
        serviceRadius: '15km',
        vehiclesSupported: ['Two Wheeler / Bike'],
        brandsSupported: ['Honda'],
        about: 'Station about',
        workingDays: 'Mon-Sat',
        workingHours: '08:30 AM - 07:30 PM',
        contactNumber: '9876543210',
        whatsappNumber: '9876543211',
        email: 'metro@test.com',
      );

      final result = await repo.saveServiceStationDetails(payload);
      expect(result.success, isTrue);
      expect(result.message, 'Business details saved successfully');
      expect(result.data?.businessName, 'Metro Auto Service Hub');
    });

    test('getServiceStationDetails passes branch_id query param and parses response',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.serviceStationBusinessDetails);
            expect(options.method, 'GET');
            expect(options.queryParameters['branch_id'],
                'branch_1792744686_333');

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Details loaded',
                  'data': {
                    'branch_id': 'branch_1792744686_333',
                    'business_name': 'Saved Hub',
                    'owner_name': 'Arun',
                    'locations': [],
                    'service_radius': '15km',
                    'vehicles_supported': ['Four Wheeler / Car'],
                    'brands_supported': ['Toyota'],
                    'about': 'About',
                    'working_days': 'Mon-Sat',
                    'working_hours': '08:30 AM - 07:30 PM',
                    'contact_number': '9876543210',
                    'whatsapp_number': '9876543211',
                    'email': 'metro@test.com',
                  },
                },
              ),
            );
          },
        ),
      );

      final result =
          await repo.getServiceStationDetails('branch_1792744686_333');
      expect(result.success, isTrue);
      expect(result.data?.businessName, 'Saved Hub');
      expect(result.data?.branchId, 'branch_1792744686_333');
    });

    test('getServiceStationDetails handles 404 gracefully', () async {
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

      final result = await repo.getServiceStationDetails('non_existent_branch');
      expect(result.success, isFalse);
      expect(result.message, 'No saved details found for this branch');
    });

    test('saveServiceStationDetails handles 422 server validation error',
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

      const payload = ServiceStationBusinessDetailsModel(
        branchId: 'b1',
        businessName: '',
        ownerName: 'Arun',
        workingDays: 'Mon-Sat',
        workingHours: '08:30 AM - 07:30 PM',
        contactNumber: '9876543210',
        whatsappNumber: '9876543211',
        email: 'test@test.com',
      );

      final result = await repo.saveServiceStationDetails(payload);
      expect(result.success, isFalse);
      expect(result.message, 'The business name field is required.');
      expect(result.errors?['business_name'], isNotNull);
    });
  });

  group('Service Station Submission Dispatch in BusinessDetailsScreen', () {
    testWidgets(
        'Selecting Service Station and clicking Continue calls serviceStationRepositoryProvider',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyServiceStation = _SpyServiceStationRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.serviceStation}),
          serviceStationRepositoryProvider
              .overrideWithValue(spyServiceStation),
        ],
      );
      addTearDown(container.dispose);

      // Setup branch
      final branch1 = container.read(branchesProvider).first;
      final configuredBranch = branch1.copyWith(
        id: 'branch_1792744686_333',
        name: 'Main Branch',
        address: '45, Marine Drive, Ernakulam, Kochi',
        landmark: 'Opposite High Court Junction',
        contactNumber: '9876543210',
        whatsappNumber: '9876543211',
        enabledServiceCategoryIds: {ServiceIdentifiers.serviceStation},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);
      container.read(activeBranchTabProvider.notifier).state =
          'branch_1792744686_333';
      container.read(activeServiceTabProvider.notifier).state =
          ServiceIdentifiers.serviceStation;

      // Populate Service Station details in Provider
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.serviceStation, 'Service Station',
          branchId: 'branch_1792744686_333');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.serviceStation,
        current.copyWith(
          businessName: 'Metro Auto Service Hub',
          ownerName: 'Arun Kumar',
          address: '45, Marine Drive, Ernakulam, Kochi',
          landmark: 'Opposite High Court Junction',
          serviceArea: '15km',
          workingDays: 'Mon-Sat',
          workingHours: '08:30 AM - 07:30 PM',
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543211'],
          email: 'metroautoservice@example.com',
          supportedVehicleTypes: [
            'Two Wheeler / Bike',
            'Four Wheeler / Car',
            'Electric Vehicle (EV)',
          ],
          brands: ['Maruti Suzuki', 'Hyundai', 'Tata', 'Honda'],
          about:
              'Multi-brand vehicle service station offering maintenance, diagnostics, and general vehicle repairs.',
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

      // Verify that saveServiceStationDetails was invoked with dynamically bound values
      expect(spyServiceStation.saveCount, equals(1));
      final payload = spyServiceStation.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('Metro Auto Service Hub'));
      expect(payload.ownerName, equals('Arun Kumar'));
      expect(payload.serviceRadius, equals('15km'));
      expect(payload.workingHours, equals('08:30 AM - 07:30 PM'));
      expect(payload.workingDays, equals('Mon-Sat'));
      expect(payload.contactNumber, equals('9876543210'));
      expect(payload.whatsappNumber, equals('9876543211'));
      expect(payload.email, equals('metroautoservice@example.com'));
      expect(payload.locations, isNotEmpty);
      expect(payload.vehiclesSupported, contains('Electric Vehicle (EV)'));
      expect(payload.brandsSupported, contains('Honda'));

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

      final spyServiceStation = _SpyServiceStationRepository();
      spyServiceStation.shouldSucceed = false;

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.serviceStation}),
          serviceStationRepositoryProvider
              .overrideWithValue(spyServiceStation),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '45, Marine Drive, Ernakulam, Kochi',
              landmark: 'Opposite High Court Junction',
              contactNumber: '9876543210',
              whatsappNumber: '9876543211',
              enabledServiceCategoryIds: {ServiceIdentifiers.serviceStation},
            ),
          );

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.serviceStation, 'Service Station',
          branchId: 'branch_1');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.serviceStation,
        current.copyWith(
          businessName: 'Unsaved Station',
          ownerName: 'Arun Kumar',
          address: '45, Marine Drive, Ernakulam, Kochi',
          landmark: 'Opposite High Court Junction',
          serviceArea: '15km',
          workingDays: 'Mon-Sat',
          workingHours: '08:30 AM - 07:30 PM',
          contactNumbers: ['9876543210'],
          whatsappNumbers: ['9876543211'],
          email: 'metroautoservice@example.com',
          supportedVehicleTypes: ['Two Wheeler / Bike'],
          brands: ['Honda'],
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
      expect(find.text('Server submission failed for Service Station'),
          findsOneWidget);

      // Verify we stayed on BusinessDetailsScreen and didn't navigate
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Verify form values remain preserved in provider state and input fields
      final stateDetails = container
          .read(perServiceBusinessDetailsProvider)['branch_1:${ServiceIdentifiers.serviceStation}'];
      expect(stateDetails?.businessName, 'Unsaved Station');
    });

    testWidgets(
        'Reopening form fetches and populates saved Service Station details from server',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyServiceStation = _SpyServiceStationRepository();
      spyServiceStation.savedDetailsToReturn =
          const ServiceStationBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Previously Saved Station',
        ownerName: 'Arun Kumar',
        serviceRadius: '25km',
        workingDays: 'Mon-Sat',
        workingHours: '08:00 AM - 08:00 PM',
        contactNumber: '9876543210',
        whatsappNumber: '9876543211',
        email: 'saved@example.com',
        vehiclesSupported: ['Electric Vehicle (EV)'],
        brandsSupported: ['Honda', 'Tata'],
        about: 'Previously saved station description.',
        locations: [
          ServiceStationLocationItem(
            address: 'Saved Location Address',
            landmark: 'Near Metro',
          )
        ],
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.serviceStation}),
          serviceStationRepositoryProvider
              .overrideWithValue(spyServiceStation),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.serviceStation},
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

      // Verify that getServiceStationDetails was called
      expect(spyServiceStation.getCount, equals(1));

      // Verify that provider state was populated with the loaded details
      final stateDetails = container
          .read(perServiceBusinessDetailsProvider)['branch_1:${ServiceIdentifiers.serviceStation}'];
      expect(stateDetails, isNotNull);
      expect(stateDetails!.businessName, equals('Previously Saved Station'));
      expect(stateDetails.ownerName, equals('Arun Kumar'));
      expect(stateDetails.workingHours, equals('08:00 AM - 08:00 PM'));
      expect(stateDetails.email, equals('saved@example.com'));
      expect(stateDetails.about, equals('Previously saved station description.'));
    });
  });
}

class _SpyServiceStationRepository implements ServiceStationRepository {
  int saveCount = 0;
  int getCount = 0;
  ServiceStationBusinessDetailsModel? lastSavedPayload;
  ServiceStationBusinessDetailsModel? savedDetailsToReturn;
  bool shouldSucceed = true;

  @override
  Future<ServiceStationDetailsResponse> saveServiceStationDetails(
      ServiceStationBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const ServiceStationDetailsResponse(
        success: false,
        message: 'Server submission failed for Service Station',
      );
    }
    return ServiceStationDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<ServiceStationDetailsResponse> getServiceStationDetails(
      String branchId) async {
    getCount++;
    if (savedDetailsToReturn != null) {
      return ServiceStationDetailsResponse(
        success: true,
        message: 'Details loaded successfully',
        data: savedDetailsToReturn,
      );
    }
    return const ServiceStationDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}
