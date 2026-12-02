import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/vehicle_scrap_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/vehicle_scrap_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Vehicle Scrap Business Details Model & Serialization Tests', () {
    test(
        'VehicleScrapBusinessDetailsModel.toJson produces exact requested body without branch_id when empty',
        () {
      const model = VehicleScrapBusinessDetailsModel(
        businessName: 'ABC Vehicle Scrap Motors',
        ownerName: 'John Davis',
        locations: [
          VehicleScrapLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        governmentRegisteredFacility: true,
        licenseVerified: true,
        expertStaffTechnicians: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json, {
        'business_name': 'ABC Vehicle Scrap Motors',
        'owner_name': 'John Davis',
        'locations': [
          {
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
          }
        ],
        'service_radius': '10km',
        'government_registered_facility': true,
        'license_verified': true,
        'expert_staff_technicians': true,
        'live_support_24x7': true,
        'no_hidden_charges_guarantee': true,
        'payment_methods': ['Cash', 'UPI'],
        'working_days': 'Mon-Sun',
        'working_hours': '09:00 AM-09:00 PM',
        'contact_number': '7559811652',
        'whatsapp_number': '7559811652',
        'email': 'example123@gmail.com',
      });
    });

    test(
        'VehicleScrapBusinessDetailsModel.toJson includes dynamic branch_id when provided',
        () {
      const model = VehicleScrapBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Vehicle Scrap Motors',
        ownerName: 'John Davis',
        locations: [
          VehicleScrapLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        governmentRegisteredFacility: true,
        licenseVerified: true,
        expertStaffTechnicians: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
        paymentMethods: ['Cash', 'UPI'],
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
        'Boolean options correctly reflect user choices and are not always true',
        () {
      const model = VehicleScrapBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Vehicle Scrap Motors',
        ownerName: 'John Davis',
        governmentRegisteredFacility: false,
        licenseVerified: false,
        expertStaffTechnicians: false,
        liveSupport24x7: false,
        noHiddenChargesGuarantee: false,
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();
      expect(json['government_registered_facility'], isFalse);
      expect(json['license_verified'], isFalse);
      expect(json['expert_staff_technicians'], isFalse);
      expect(json['live_support_24x7'], isFalse);
      expect(json['no_hidden_charges_guarantee'], isFalse);
    });

    test(
        'VehicleScrapBusinessDetailsModel.fromJson parses exact verified backend response and matches branch_id',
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
            'enabled_service_category_ids': ['vehicle_scrap'],
            'is_document_verified': false,
            'status': 'ACTIVE',
            'created_at': '2026-10-23T08:38:06.000000Z',
            'updated_at': '2026-10-26T10:08:31.000000Z'
          },
          'business_name': 'ABC Vehicle Scrap Motors',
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
              'id': 'branch_other_001',
              'name': 'Other Branch',
              'address': '456 Other Street, Thrissur',
              'landmark': 'Near Round',
              'latitude': 10.5276,
              'longitude': 76.2144,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sat',
              'working_hours': '08:00 AM-08:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['vehicle_scrap'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-20T08:00:00.000000Z',
              'updated_at': '2026-10-20T08:00:00.000000Z'
            },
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
              'enabled_service_category_ids': ['vehicle_scrap'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T10:08:31.000000Z'
            }
          ],
          'branches': [
            {
              'id': 'branch_other_001',
              'name': 'Other Branch',
              'address': '456 Other Street, Thrissur',
              'landmark': 'Near Round',
              'latitude': 10.5276,
              'longitude': 76.2144,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sat',
              'working_hours': '08:00 AM-08:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['vehicle_scrap'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-20T08:00:00.000000Z',
              'updated_at': '2026-10-20T08:00:00.000000Z'
            },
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
              'enabled_service_category_ids': ['vehicle_scrap'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T10:08:31.000000Z'
            }
          ],
          'service_radius': '10km',
          'payment_methods': ['Cash', 'UPI'],
          'government_registered_facility': true,
          'license_verified': true,
          'expert_staff_technicians': true,
          'live_support_24x7': true,
          'no_hidden_charges_guarantee': true
        }
      };

      final parsed = VehicleScrapDetailsResponse.fromJson(backendResponse);
      expect(parsed.success, isTrue);
      expect(parsed.message, 'Business details saved successfully');
      expect(parsed.data, isNotNull);

      final data = parsed.data!;
      expect(data.id, 2);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792744686_333');
      expect(data.businessName, 'ABC Vehicle Scrap Motors');
      expect(data.ownerName, 'John Davis');
      expect(data.email, 'example123@gmail.com');
      expect(data.workingDays, 'Mon-Sun');
      expect(data.workingHours, '09:00 AM-09:00 PM');
      expect(data.contactNumber, '7559811652');
      expect(data.whatsappNumber, '7559811652');
      expect(data.serviceRadius, '10km');
      expect(data.paymentMethods, ['Cash', 'UPI']);
      expect(data.governmentRegisteredFacility, isTrue);
      expect(data.licenseVerified, isTrue);
      expect(data.expertStaffTechnicians, isTrue);
      expect(data.liveSupport24x7, isTrue);
      expect(data.noHiddenChargesGuarantee, isTrue);

      // Requirement 6: Matched branch should NOT be assumed index 0 (which is other branch),
      // it should match 'branch_1792744686_333'.
      final serviceModel = data.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.vehicleScrap,
        categoryTitle: 'Vehicle Scrap',
      );
      expect(serviceModel.address, '123, MG Road, Kochi, Kerala - 682016');
      expect(serviceModel.landmark, 'Near Metro Pillar 320');
      expect(serviceModel.isRegistered, isTrue);
      expect(serviceModel.isLicensed, isTrue);
      expect(serviceModel.hasExpertStaff, isTrue);
      expect(serviceModel.has24x7LiveSupport, isTrue);
      expect(serviceModel.noHiddenCharges, isTrue);
      expect(serviceModel.paymentMethods, ['Cash', 'UPI']);
    });
  });

  group('VehicleScrapRepository API Contract Tests', () {
    late Dio dio;
    late VehicleScrapRepository repository;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://api.yathracare.com/api'));
      repository = VehicleScrapRepositoryImpl(dio: dio);
    });

    test(
        'saveVehicleScrapDetails performs POST to correct endpoint with payload',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, ApiEndpoints.vehicleScrapBusinessDetails);
          expect(options.data['branch_id'], 'branch_1792744686_333');
          expect(options.data['business_name'], 'ABC Vehicle Scrap Motors');
          expect(options.data['government_registered_facility'], isTrue);
          expect(options.data['license_verified'], isTrue);
          expect(options.data['expert_staff_technicians'], isTrue);
          expect(options.data['live_support_24x7'], isTrue);
          expect(options.data['no_hidden_charges_guarantee'], isTrue);
          expect(options.data['payment_methods'], ['Cash', 'UPI']);

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Business details saved successfully',
              'data': options.data,
            },
          ));
        },
      ));

      const payload = VehicleScrapBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Vehicle Scrap Motors',
        ownerName: 'John Davis',
        locations: [
          VehicleScrapLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        governmentRegisteredFacility: true,
        licenseVerified: true,
        expertStaffTechnicians: true,
        liveSupport24x7: true,
        noHiddenChargesGuarantee: true,
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final res = await repository.saveVehicleScrapDetails(payload);
      expect(res.success, isTrue);
      expect(res.message, 'Business details saved successfully');
      expect(res.data?.branchId, 'branch_1792744686_333');
    });

    test('getVehicleScrapDetails performs GET with branch_id query parameter',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, ApiEndpoints.vehicleScrapBusinessDetails);
          expect(options.queryParameters['branch_id'], 'branch_1792744686_333');

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Loaded successfully',
              'data': {
                'branch_id': 'branch_1792744686_333',
                'business_name': 'ABC Vehicle Scrap Motors',
                'government_registered_facility': true,
              },
            },
          ));
        },
      ));

      final res =
          await repository.getVehicleScrapDetails('branch_1792744686_333');
      expect(res.success, isTrue);
      expect(res.data?.businessName, 'ABC Vehicle Scrap Motors');
      expect(res.data?.governmentRegisteredFacility, isTrue);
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

      const payload = VehicleScrapBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: '',
        ownerName: '',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final res = await repository.saveVehicleScrapDetails(payload);
      expect(res.success, isFalse);
      expect(res.message, 'The business_name field is required.');
    });
  });

  group('Vehicle Scrap Submission Dispatch in BusinessDetailsScreen', () {
    testWidgets(
        'Selecting Vehicle Scrap and clicking Continue calls vehicleScrapRepositoryProvider with dynamic branch and form values',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyScrap = _SpyVehicleScrapRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.vehicleScrap}),
          vehicleScrapRepositoryProvider.overrideWithValue(spyScrap),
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
        enabledServiceCategoryIds: {ServiceIdentifiers.vehicleScrap},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);
      container.read(activeBranchTabProvider.notifier).state =
          'branch_1792744686_333';
      container.read(activeServiceTabProvider.notifier).state =
          ServiceIdentifiers.vehicleScrap;

      // Populate Vehicle Scrap details in Provider
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.vehicleScrap, 'Vehicle Scrap',
          branchId: 'branch_1792744686_333');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.vehicleScrap,
        current.copyWith(
          businessName: 'ABC Vehicle Scrap Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi, Kerala - 682016',
          landmark: 'Near Metro Pillar 320',
          serviceArea: '10km',
          about: 'Automotive scrap and recycling services',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM-09:00 PM',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          email: 'example123@gmail.com',
          paymentMethods: ['Cash', 'UPI'],
          isRegistered: true,
          isLicensed: true,
          hasExpertStaff: true,
          has24x7LiveSupport: true,
          noHiddenCharges: true,
          supportedVehicleTypes: ['Four Wheeler / Car'],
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

      // Verify saveVehicleScrapDetails was invoked with dynamically bound values
      expect(spyScrap.saveCount, equals(1));
      final payload = spyScrap.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('ABC Vehicle Scrap Motors'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.workingHours, equals('09:00 AM-09:00 PM'));
      expect(payload.workingDays, equals('Mon-Sun'));
      expect(payload.contactNumber, equals('7559811652'));
      expect(payload.whatsappNumber, equals('7559811652'));
      expect(payload.email, equals('example123@gmail.com'));
      expect(payload.governmentRegisteredFacility, isTrue);
      expect(payload.licenseVerified, isTrue);
      expect(payload.expertStaffTechnicians, isTrue);
      expect(payload.liveSupport24x7, isTrue);
      expect(payload.noHiddenChargesGuarantee, isTrue);
      expect(payload.paymentMethods, containsAll(['Cash', 'UPI']));
      expect(payload.locations, isNotEmpty);
      expect(payload.locations.first.address,
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.locations.first.landmark, equals('Near Metro Pillar 320'));

      // Successfully navigated to servicesPhotos
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Failed Vehicle Scrap submission preserves form values and displays API error message',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyScrap = _SpyVehicleScrapRepository();
      spyScrap.shouldSucceed = false;

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.vehicleScrap}),
          vehicleScrapRepositoryProvider.overrideWithValue(spyScrap),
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
              enabledServiceCategoryIds: {ServiceIdentifiers.vehicleScrap},
              createdAt: DateTime.now().toIso8601String(),
            ),
          );

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.vehicleScrap, 'Vehicle Scrap',
          branchId: 'branch_1');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.vehicleScrap,
        current.copyWith(
          businessName: 'Unsaved Scrap Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          paymentMethods: ['Cash'],
          isRegistered: false,
          isLicensed: true,
          supportedVehicleTypes: ['Four Wheeler / Car'],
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
      expect(find.text('Server submission failed for Vehicle Scrap'),
          findsOneWidget);

      // Verify we stayed on BusinessDetailsScreen and didn't navigate
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Verify form values remain preserved in provider state and input fields
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.vehicleScrap}'];
      expect(stateDetails?.businessName, 'Unsaved Scrap Motors');
    });

    testWidgets(
        'Reopening form fetches and populates saved Vehicle Scrap details from server',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyScrap = _SpyVehicleScrapRepository();
      spyScrap.savedDetailsToReturn = const VehicleScrapBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Previously Saved Scrap Center',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        paymentMethods: ['Cash', 'UPI'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM-09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'saved@example.com',
        governmentRegisteredFacility: true,
        licenseVerified: true,
        expertStaffTechnicians: true,
        liveSupport24x7: false,
        noHiddenChargesGuarantee: true,
        locations: [
          VehicleScrapLocationItem(
            address: 'Saved Location Address',
            landmark: 'Near Metro',
          )
        ],
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.vehicleScrap}),
          vehicleScrapRepositoryProvider.overrideWithValue(spyScrap),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.vehicleScrap},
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

      // Verify that getVehicleScrapDetails was called
      expect(spyScrap.getCount, equals(1));

      // Verify that provider state was populated with the loaded details
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.vehicleScrap}'];
      expect(stateDetails, isNotNull);
      expect(
          stateDetails!.businessName, equals('Previously Saved Scrap Center'));
      expect(stateDetails.ownerName, equals('John Davis'));
      expect(stateDetails.workingHours, equals('09:00 AM-09:00 PM'));
      expect(stateDetails.email, equals('saved@example.com'));
      expect(stateDetails.isRegistered, isTrue);
      expect(stateDetails.isLicensed, isTrue);
      expect(stateDetails.hasExpertStaff, isTrue);
      expect(stateDetails.has24x7LiveSupport, isFalse);
      expect(stateDetails.noHiddenCharges, isTrue);
      expect(stateDetails.paymentMethods, containsAll(['Cash', 'UPI']));
    });
  });
}

class _SpyVehicleScrapRepository implements VehicleScrapRepository {
  int saveCount = 0;
  int getCount = 0;
  VehicleScrapBusinessDetailsModel? lastSavedPayload;
  VehicleScrapBusinessDetailsModel? savedDetailsToReturn;
  bool shouldSucceed = true;

  @override
  Future<VehicleScrapDetailsResponse> saveVehicleScrapDetails(
      VehicleScrapBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const VehicleScrapDetailsResponse(
        success: false,
        message: 'Server submission failed for Vehicle Scrap',
      );
    }
    return VehicleScrapDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<VehicleScrapDetailsResponse> getVehicleScrapDetails(
      String branchId) async {
    getCount++;
    if (savedDetailsToReturn != null) {
      return VehicleScrapDetailsResponse(
        success: true,
        message: 'Details loaded successfully',
        data: savedDetailsToReturn,
      );
    }
    return const VehicleScrapDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}
