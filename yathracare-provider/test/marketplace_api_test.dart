import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/marketplace_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/marketplace_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Market Place Business Details Model & Serialization Tests', () {
    test('MarketplaceBusinessDetailsModel.toJson produces exact requested body',
        () {
      const model = MarketplaceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Market Place Motors',
        ownerName: 'John Davis',
        locations: [
          MarketplaceLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        brandsSupported: [
          'Maruti Suzuki',
          'Hyundai',
          'Tata',
        ],
        popularVehicles: [
          MarketplacePopularVehicleModel(
            modelName: 'Swift',
            bodyType: 'Hatchback',
            fuelType: 'Petrol',
          ),
        ],
        availableVehicleTypes: [
          'Hatchback',
          'Sedan',
          'SUV',
          'Bike',
          'Caravan',
          'Luxury',
        ],
        whyChooseUs: [
          'Well maintained Vehicle',
          'Best Price Guarantee',
          '24/7 Support',
          'Fuel Option',
          'Verified Vehicles',
          'Easy Financing',
        ],
        vehicleHomeDeliveryAvailable: true,
        about: 'Vehicle marketplace services',
        languagesKnown: [
          'Malayalam',
          'English',
          'Hindi',
        ],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final json = model.toJson();

      expect(json, {
        'branch_id': 'branch_1792744686_333',
        'business_name': 'ABC Market Place Motors',
        'owner_name': 'John Davis',
        'locations': [
          {
            'address': '123, MG Road, Kochi, Kerala - 682016',
            'landmark': 'Near Metro Pillar 320',
          }
        ],
        'service_radius': '10km',
        'brands_supported': [
          'Maruti Suzuki',
          'Hyundai',
          'Tata',
        ],
        'popular_vehicles': [
          {
            'model_name': 'Swift',
            'body_type': 'Hatchback',
            'fuel_type': 'Petrol',
          }
        ],
        'available_vehicle_types': [
          'Hatchback',
          'Sedan',
          'SUV',
          'Bike',
          'Caravan',
          'Luxury',
        ],
        'why_choose_us': [
          'Well maintained Vehicle',
          'Best Price Guarantee',
          '24/7 Support',
          'Fuel Option',
          'Verified Vehicles',
          'Easy Financing',
        ],
        'vehicle_home_delivery_available': true,
        'about': 'Vehicle marketplace services',
        'languages_known': [
          'Malayalam',
          'English',
          'Hindi',
        ],
        'working_days': 'Mon-Sun',
        'working_hours': '09:00 AM - 09:00 PM',
        'contact_number': '7559811652',
        'whatsapp_number': '7559811652',
        'email': 'example123@gmail.com',
      });
    });

    test(
        'MarketplaceBusinessDetailsModel.fromJson parses exact verified backend response and matches branch_id',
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
            'working_hours': '09:00 AM - 09:00 PM',
            'is_primary': false,
            'enabled_service_category_ids': ['market_place'],
            'is_document_verified': false,
            'status': 'ACTIVE',
            'created_at': '2026-10-23T08:38:06.000000Z',
            'updated_at': '2026-10-26T09:53:43.000000Z'
          },
          'business_name': 'ABC Market Place Motors',
          'owner_name': 'John Davis',
          'email': 'example123@gmail.com',
          'service_area': '10km',
          'working_days': 'Mon-Sun',
          'working_hours': '09:00 AM - 09:00 PM',
          'contact_numbers': ['7559811652'],
          'whatsapp_numbers': ['7559811652'],
          'contact_number': '7559811652',
          'whatsapp_number': '7559811652',
          'landmark': 'Near Metro Pillar 320',
          'address': '123, MG Road, Kochi, Kerala - 682016',
          'locations': [
            {
              'id': 'branch_9999999999_000',
              'name': 'Other Branch',
              'address': 'Other Street, Calicut',
              'landmark': 'Near Beach',
              'latitude': 11.2588,
              'longitude': 75.7804,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sat',
              'working_hours': '08:00 AM - 08:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['market_place'],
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
              'working_hours': '09:00 AM - 09:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['market_place'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T09:53:43.000000Z'
            }
          ],
          'branches': [
            {
              'id': 'branch_9999999999_000',
              'name': 'Other Branch',
              'address': 'Other Street, Calicut',
              'landmark': 'Near Beach',
              'latitude': 11.2588,
              'longitude': 75.7804,
              'contact_number': '9876543210',
              'whatsapp_number': '9876543211',
              'working_days': 'Mon-Sat',
              'working_hours': '08:00 AM - 08:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['market_place'],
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
              'working_hours': '09:00 AM - 09:00 PM',
              'is_primary': false,
              'enabled_service_category_ids': ['market_place'],
              'is_document_verified': false,
              'status': 'ACTIVE',
              'created_at': '2026-10-23T08:38:06.000000Z',
              'updated_at': '2026-10-26T09:53:43.000000Z'
            }
          ],
          'service_radius': '10km',
          'brands_supported': [
            'Maruti Suzuki',
            'Hyundai',
            'Tata',
          ],
          'about': 'Vehicle marketplace services',
          'languages_known': [
            'Malayalam',
            'English',
            'Hindi',
          ],
          'popular_vehicles': [
            {
              'model_name': 'Swift',
              'body_type': 'Hatchback',
              'fuel_type': 'Petrol',
            }
          ],
          'available_vehicle_types': [
            'Hatchback',
            'Sedan',
            'SUV',
            'Bike',
            'Caravan',
            'Luxury',
          ],
          'why_choose_us': [
            'Well maintained Vehicle',
            'Best Price Guarantee',
            '24/7 Support',
            'Fuel Option',
            'Verified Vehicles',
            'Easy Financing',
          ],
          'vehicle_home_delivery_available': true,
          'brands': [
            'Maruti Suzuki',
            'Hyundai',
            'Tata',
          ],
          'languages': [
            'Malayalam',
            'English',
            'Hindi',
          ],
        }
      };

      final parsed = MarketplaceDetailsResponse.fromJson(backendResponse);
      expect(parsed.success, isTrue);
      expect(parsed.message, 'Business details saved successfully');
      expect(parsed.data, isNotNull);

      final data = parsed.data!;
      expect(data.id, 2);
      expect(data.providerId, 30);
      expect(data.branchId, 'branch_1792744686_333');
      expect(data.businessName, 'ABC Market Place Motors');
      expect(data.ownerName, 'John Davis');
      expect(data.email, 'example123@gmail.com');
      expect(data.serviceRadius, '10km');
      expect(data.workingDays, 'Mon-Sun');
      expect(data.workingHours, '09:00 AM - 09:00 PM');
      expect(data.contactNumber, '7559811652');
      expect(data.whatsappNumber, '7559811652');
      expect(data.about, 'Vehicle marketplace services');
      expect(data.vehicleHomeDeliveryAvailable, isTrue);
      expect(data.brandsSupported, ['Maruti Suzuki', 'Hyundai', 'Tata']);
      expect(data.languagesKnown, ['Malayalam', 'English', 'Hindi']);
      expect(data.availableVehicleTypes, [
        'Hatchback',
        'Sedan',
        'SUV',
        'Bike',
        'Caravan',
        'Luxury',
      ]);
      expect(data.whyChooseUs, [
        'Well maintained Vehicle',
        'Best Price Guarantee',
        '24/7 Support',
        'Fuel Option',
        'Verified Vehicles',
        'Easy Financing',
      ]);
      expect(data.popularVehicles.length, 1);
      expect(data.popularVehicles.first.modelName, 'Swift');
      expect(data.popularVehicles.first.bodyType, 'Hatchback');
      expect(data.popularVehicles.first.fuelType, 'Petrol');

      // Requirement 8: Matched branch should NOT be assumed index 0 (which is other branch),
      // it should match 'branch_1792744686_333'.
      final serviceModel = data.toServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.marketplace,
        categoryTitle: 'Market Place',
      );
      expect(serviceModel.address, '123, MG Road, Kochi, Kerala - 682016');
      expect(serviceModel.landmark, 'Near Metro Pillar 320');
      expect(serviceModel.popularVehicles.length, 1);
      expect(serviceModel.popularVehicles.first.name, 'Swift');
      expect(serviceModel.popularVehicles.first.category, 'Hatchback');
      expect(serviceModel.popularVehicles.first.fuelType, 'Petrol');
      expect(serviceModel.deliveryAvailable, isTrue);
      expect(serviceModel.whyChoose, contains('Well maintained Vehicle'));
      expect(serviceModel.availableVehicleTypes, contains('Sedan'));
    });

    test('Handles fallback and alias fields safely without duplicates', () {
      final json = {
        'service_area': '15km',
        'brands': ['Tata', 'Hyundai', 'Tata'],
        'languages': ['English', 'Malayalam', 'English'],
        'contact_numbers': ['9876543210'],
        'whatsapp_numbers': ['9876543211'],
        'popular_vehicles': [
          {'name': 'Creta', 'type': 'SUV', 'fuel': 'Diesel'}
        ],
      };

      final model = MarketplaceBusinessDetailsModel.fromJson(json);
      expect(model.serviceRadius, '15km');
      expect(model.brandsSupported, ['Tata', 'Hyundai']);
      expect(model.languagesKnown, ['English', 'Malayalam']);
      expect(model.contactNumber, '9876543210');
      expect(model.whatsappNumber, '9876543211');
      expect(model.popularVehicles.first.modelName, 'Creta');
      expect(model.popularVehicles.first.bodyType, 'SUV');
      expect(model.popularVehicles.first.fuelType, 'Diesel');
    });
  });

  group('MarketplaceRepository API Contract Tests', () {
    late Dio dio;
    late MarketplaceRepository repository;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://api.yathracare.com/api'));
      repository = MarketplaceRepositoryImpl(dio: dio);
    });

    test(
        'saveMarketplaceDetails performs POST to correct endpoint with payload',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, ApiEndpoints.marketPlaceBusinessDetails);
          expect(options.data['branch_id'], 'branch_1792744686_333');
          expect(options.data['business_name'], 'ABC Market Place Motors');
          expect(options.data['popular_vehicles'], isA<List>());
          expect(options.data['vehicle_home_delivery_available'], isTrue);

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

      const payload = MarketplaceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: 'ABC Market Place Motors',
        ownerName: 'John Davis',
        locations: [
          MarketplaceLocationItem(
            address: '123, MG Road, Kochi, Kerala - 682016',
            landmark: 'Near Metro Pillar 320',
          ),
        ],
        serviceRadius: '10km',
        brandsSupported: ['Maruti Suzuki'],
        popularVehicles: [
          MarketplacePopularVehicleModel(
            modelName: 'Swift',
            bodyType: 'Hatchback',
            fuelType: 'Petrol',
          ),
        ],
        availableVehicleTypes: ['Hatchback'],
        whyChooseUs: ['Best Price Guarantee'],
        vehicleHomeDeliveryAvailable: true,
        about: 'Vehicle marketplace services',
        languagesKnown: ['Malayalam'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'example123@gmail.com',
      );

      final res = await repository.saveMarketplaceDetails(payload);
      expect(res.success, isTrue);
      expect(res.message, 'Business details saved successfully');
      expect(res.data?.branchId, 'branch_1792744686_333');
    });

    test('getMarketplaceDetails performs GET with branch_id query parameter',
        () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, ApiEndpoints.marketPlaceBusinessDetails);
          expect(options.queryParameters['branch_id'], 'branch_1792744686_333');

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Loaded successfully',
              'data': {
                'branch_id': 'branch_1792744686_333',
                'business_name': 'ABC Market Place Motors',
                'popular_vehicles': [
                  {
                    'model_name': 'Swift',
                    'body_type': 'Hatchback',
                    'fuel_type': 'Petrol'
                  }
                ],
              },
            },
          ));
        },
      ));

      final res =
          await repository.getMarketplaceDetails('branch_1792744686_333');
      expect(res.success, isTrue);
      expect(res.data?.businessName, 'ABC Market Place Motors');
      expect(res.data?.popularVehicles.first.modelName, 'Swift');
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

      const payload = MarketplaceBusinessDetailsModel(
        branchId: 'branch_1792744686_333',
        businessName: '',
        ownerName: '',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumber: '',
        whatsappNumber: '',
        email: '',
      );

      final res = await repository.saveMarketplaceDetails(payload);
      expect(res.success, isFalse);
      expect(res.message, 'The business_name field is required.');
    });
  });

  group('Market Place Submission Dispatch in BusinessDetailsScreen', () {
    testWidgets(
        'Selecting Market Place and clicking Continue calls marketplaceRepositoryProvider with dynamic branch and form values',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyMarketplace = _SpyMarketplaceRepository();

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.marketplace}),
          marketplaceRepositoryProvider.overrideWithValue(spyMarketplace),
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
        enabledServiceCategoryIds: {ServiceIdentifiers.marketplace},
        createdAt: DateTime.now().toIso8601String(),
      );
      container
          .read(branchesProvider.notifier)
          .replaceBranch(branch1.id, configuredBranch);
      container.read(activeBranchTabProvider.notifier).state =
          'branch_1792744686_333';
      container.read(activeServiceTabProvider.notifier).state =
          ServiceIdentifiers.marketplace;

      // Populate Market Place details in Provider
      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.marketplace, 'Market Place',
          branchId: 'branch_1792744686_333');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.marketplace,
        current.copyWith(
          businessName: 'ABC Market Place Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi, Kerala - 682016',
          landmark: 'Near Metro Pillar 320',
          serviceArea: '10km',
          about: 'Vehicle marketplace services',
          brands: ['Maruti Suzuki', 'Hyundai', 'Tata'],
          languages: ['Malayalam', 'English', 'Hindi'],
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 09:00 PM',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          email: 'example123@gmail.com',
          availableVehicleTypes: [
            'Hatchback',
            'Sedan',
            'SUV',
            'Bike',
            'Caravan',
            'Luxury',
          ],
          whyChoose: [
            'Well maintained Vehicle',
            'Best Price Guarantee',
            '24/7 Support',
            'Fuel Option',
            'Verified Vehicles',
            'Easy Financing',
          ],
          popularVehicles: [
            const MarketplacePopularVehicleItem(
              id: 'item_1',
              name: 'Swift',
              category: 'Hatchback',
              fuelType: 'Petrol',
              imagePath: 'assets/images/car1.png',
            ),
          ],
          deliveryAvailable: true,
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

      // Verify saveMarketplaceDetails was invoked with dynamically bound values
      expect(spyMarketplace.saveCount, equals(1));
      final payload = spyMarketplace.lastSavedPayload;
      expect(payload, isNotNull);
      expect(payload!.branchId, equals('branch_1792744686_333'));
      expect(payload.businessName, equals('ABC Market Place Motors'));
      expect(payload.ownerName, equals('John Davis'));
      expect(payload.serviceRadius, equals('10km'));
      expect(payload.workingHours, equals('09:00 AM - 09:00 PM'));
      expect(payload.workingDays, equals('Mon-Sun'));
      expect(payload.contactNumber, equals('7559811652'));
      expect(payload.whatsappNumber, equals('7559811652'));
      expect(payload.email, equals('example123@gmail.com'));
      expect(payload.brandsSupported,
          containsAll(['Maruti Suzuki', 'Hyundai', 'Tata']));
      expect(payload.languagesKnown,
          containsAll(['Malayalam', 'English', 'Hindi']));
      expect(
          payload.availableVehicleTypes,
          containsAll(
              ['Hatchback', 'Sedan', 'SUV', 'Bike', 'Caravan', 'Luxury']));
      expect(payload.whyChooseUs,
          containsAll(['Well maintained Vehicle', 'Best Price Guarantee']));
      expect(payload.vehicleHomeDeliveryAvailable, isTrue);
      expect(payload.popularVehicles.length, equals(1));
      expect(payload.popularVehicles.first.modelName, equals('Swift'));
      expect(payload.popularVehicles.first.bodyType, equals('Hatchback'));
      expect(payload.popularVehicles.first.fuelType, equals('Petrol'));
      expect(payload.about, equals('Vehicle marketplace services'));
      expect(payload.locations, isNotEmpty);
      expect(payload.locations.first.address,
          equals('123, MG Road, Kochi, Kerala - 682016'));
      expect(payload.locations.first.landmark, equals('Near Metro Pillar 320'));

      // Successfully navigated to servicesPhotos
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsOneWidget);
    });

    testWidgets(
        'Failed Market Place submission preserves form values and displays API error message',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyMarketplace = _SpyMarketplaceRepository();
      spyMarketplace.shouldSucceed = false;

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.marketplace}),
          marketplaceRepositoryProvider.overrideWithValue(spyMarketplace),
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
              enabledServiceCategoryIds: {ServiceIdentifiers.marketplace},
              createdAt: DateTime.now().toIso8601String(),
            ),
          );

      final detailsNotifier =
          container.read(perServiceBusinessDetailsProvider.notifier);
      final current = detailsNotifier.getDetails(
          ServiceIdentifiers.marketplace, 'Market Place',
          branchId: 'branch_1');
      detailsNotifier.updateDetails(
        ServiceIdentifiers.marketplace,
        current.copyWith(
          businessName: 'Unsaved Market Motors',
          ownerName: 'John Davis',
          address: '123, MG Road, Kochi',
          contactNumbers: ['7559811652'],
          whatsappNumbers: ['7559811652'],
          languages: ['Malayalam'],
          brands: ['Maruti Suzuki'],
          availableVehicleTypes: ['Hatchback'],
          whyChoose: ['Best Price Guarantee'],
          popularVehicles: [
            const MarketplacePopularVehicleItem(
              id: 'item_1',
              name: 'Swift',
              category: 'Hatchback',
              fuelType: 'Petrol',
              imagePath: 'assets/images/car1.png',
            ),
          ],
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
      expect(find.text('Server submission failed for Market Place'),
          findsOneWidget);

      // Verify we stayed on BusinessDetailsScreen and didn't navigate
      expect(find.text('SERVICES_PHOTOS_SCREEN'), findsNothing);

      // Verify form values remain preserved in provider state and input fields
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.marketplace}'];
      expect(stateDetails?.businessName, 'Unsaved Market Motors');
    });

    testWidgets(
        'Reopening form fetches and populates saved Market Place details from server',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final spyMarketplace = _SpyMarketplaceRepository();
      spyMarketplace.savedDetailsToReturn =
          const MarketplaceBusinessDetailsModel(
        branchId: 'branch_1',
        businessName: 'Previously Saved Market Place Motors',
        ownerName: 'John Davis',
        serviceRadius: '10km',
        about: 'Premium used cars marketplace',
        languagesKnown: ['English', 'Malayalam'],
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 09:00 PM',
        contactNumber: '7559811652',
        whatsappNumber: '7559811652',
        email: 'saved@example.com',
        brandsSupported: ['Maruti Suzuki', 'Hyundai'],
        popularVehicles: [
          MarketplacePopularVehicleModel(
            modelName: 'Baleno',
            bodyType: 'Hatchback',
            fuelType: 'Petrol',
          ),
        ],
        availableVehicleTypes: ['Hatchback', 'Sedan'],
        whyChooseUs: ['Best Price Guarantee'],
        vehicleHomeDeliveryAvailable: true,
        locations: [
          MarketplaceLocationItem(
            address: 'Saved Location Address',
            landmark: 'Near Metro',
          )
        ],
      );

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider
              .overrideWith((ref) => {ServiceIdentifiers.marketplace}),
          marketplaceRepositoryProvider.overrideWithValue(spyMarketplace),
        ],
      );
      addTearDown(container.dispose);

      final branch1 = container.read(branchesProvider).first;
      container.read(branchesProvider.notifier).updateBranch(
            branch1.copyWith(
              id: 'branch_1',
              name: 'Main Branch',
              address: '123, MG Road, Kochi',
              enabledServiceCategoryIds: {ServiceIdentifiers.marketplace},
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

      // Verify that getMarketplaceDetails was called
      expect(spyMarketplace.getCount, equals(1));

      // Verify that provider state was populated with the loaded details
      final stateDetails = container.read(perServiceBusinessDetailsProvider)[
          'branch_1:${ServiceIdentifiers.marketplace}'];
      expect(stateDetails, isNotNull);
      expect(stateDetails!.businessName,
          equals('Previously Saved Market Place Motors'));
      expect(stateDetails.ownerName, equals('John Davis'));
      expect(stateDetails.workingHours, equals('09:00 AM - 09:00 PM'));
      expect(stateDetails.email, equals('saved@example.com'));
      expect(stateDetails.about, equals('Premium used cars marketplace'));
      expect(stateDetails.brands, containsAll(['Maruti Suzuki', 'Hyundai']));
      expect(stateDetails.languages, containsAll(['English', 'Malayalam']));
      expect(stateDetails.availableVehicleTypes,
          containsAll(['Hatchback', 'Sedan']));
      expect(stateDetails.deliveryAvailable, isTrue);
      expect(stateDetails.popularVehicles.length, equals(1));
      expect(stateDetails.popularVehicles.first.name, equals('Baleno'));
      expect(stateDetails.popularVehicles.first.category, equals('Hatchback'));
      expect(stateDetails.popularVehicles.first.fuelType, equals('Petrol'));
    });
  });
}

class _SpyMarketplaceRepository implements MarketplaceRepository {
  int saveCount = 0;
  int getCount = 0;
  MarketplaceBusinessDetailsModel? lastSavedPayload;
  MarketplaceBusinessDetailsModel? savedDetailsToReturn;
  bool shouldSucceed = true;

  @override
  Future<MarketplaceDetailsResponse> saveMarketplaceDetails(
      MarketplaceBusinessDetailsModel details) async {
    saveCount++;
    lastSavedPayload = details;
    if (!shouldSucceed) {
      return const MarketplaceDetailsResponse(
        success: false,
        message: 'Server submission failed for Market Place',
      );
    }
    return MarketplaceDetailsResponse(
      success: true,
      message: 'Business details saved successfully',
      data: details,
    );
  }

  @override
  Future<MarketplaceDetailsResponse> getMarketplaceDetails(
      String branchId) async {
    getCount++;
    if (savedDetailsToReturn != null) {
      return MarketplaceDetailsResponse(
        success: true,
        message: 'Details loaded successfully',
        data: savedDetailsToReturn,
      );
    }
    return const MarketplaceDetailsResponse(
      success: false,
      message: 'No details found',
    );
  }
}
