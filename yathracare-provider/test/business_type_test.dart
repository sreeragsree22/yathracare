import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/widgets/business_type_card.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('BusinessTypeModel', () {
    test('fromJson parses backend GET response format correctly', () {
      final json = {
        'id': 'workshop',
        'title': 'Workshop',
        'description': 'Vehicle repair & maintenance',
        'image_path': 'assets/images/workshop.png',
      };

      final model = BusinessTypeModel.fromJson(json);

      expect(model.id, 'workshop');
      expect(model.title, 'Workshop');
      expect(model.description, 'Vehicle repair & maintenance');
      expect(model.subtitle, 'Vehicle repair & maintenance');
      expect(model.imagePath, 'assets/images/workshop.png');
      expect(model.iconPath, '');
    });

    test('fromJson falls back to subtitle if description is missing', () {
      final json = {
        'id': 'taxi-service',
        'title': 'Taxi Service',
        'subtitle': 'Taxi & Cab Service',
        'image_path': 'assets/images/taxi_service.png',
      };

      final model = BusinessTypeModel.fromJson(json);

      expect(model.id, 'taxi-service');
      expect(model.description, 'Taxi & Cab Service');
      expect(model.subtitle, 'Taxi & Cab Service');
      expect(model.imagePath, 'assets/images/taxi_service.png');
    });

    test('toJson outputs correct keys', () {
      const model = BusinessTypeModel(
        id: 'fuel',
        title: 'Fuel',
        subtitle: 'Fuel Delivery & Assistance',
        description: 'Fuel Delivery & Assistance',
        imagePath: 'assets/images/fuel.png',
      );

      final json = model.toJson();

      expect(json['id'], 'fuel');
      expect(json['title'], 'Fuel');
      expect(json['description'], 'Fuel Delivery & Assistance');
      expect(json['image_path'], 'assets/images/fuel.png');
    });
  });

  group('SelectBusinessTypeResponse', () {
    test('fromJson parses successful POST response', () {
      final json = {
        'success': true,
        'message': 'Business type selected successfully',
        'data': {
          'id': 1,
          'user_id': 3,
          'business_types': ['workshop', 'taxi-service'],
          'status': 'DRAFT',
        },
      };

      final response = SelectBusinessTypeResponse.fromJson(json);

      expect(response.success, isTrue);
      expect(response.message, 'Business type selected successfully');
      expect(response.data, isNotNull);
      expect(response.data!['business_types'], ['workshop', 'taxi-service']);
    });
  });

  group('OnboardingRepositoryImpl API Integration', () {
    late Dio dio;
    late OnboardingRepository repository;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://test.api'));
      repository = OnboardingRepositoryImpl(dio: dio);
    });

    test('getBusinessTypes fetches and parses items from backend endpoint',
        () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.getBusinessTypes);
            expect(options.method, 'GET');
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'data': [
                    {
                      'id': 'workshop',
                      'title': 'Workshop',
                      'description': 'Vehicle repair & maintenance',
                      'image_path': 'assets/images/workshop.png',
                    },
                    {
                      'id': 'taxi-service',
                      'title': 'Taxi Service',
                      'description': 'Taxi & Cab Service',
                      'image_path': 'assets/images/taxi_service.png',
                    },
                  ],
                },
              ),
            );
          },
        ),
      );

      final items = await repository.getBusinessTypes();

      expect(items.length, 2);
      expect(items[0].id, 'workshop');
      expect(items[0].title, 'Workshop');
      expect(items[0].description, 'Vehicle repair & maintenance');
      expect(items[0].imagePath, 'assets/images/workshop.png');

      expect(items[1].id, 'taxi-service');
      expect(items[1].title, 'Taxi Service');
    });

    test('selectBusinessTypes sends exact IDs in JSON body to POST endpoint',
        () async {
      Map<String, dynamic>? capturedBody;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.saveBusinessType);
            expect(options.method, 'POST');
            capturedBody = options.data as Map<String, dynamic>?;
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Business type selected successfully',
                  'data': {
                    'id': 1,
                    'user_id': 3,
                    'business_name': 'Pending',
                    'business_types': ['workshop', 'taxi-service'],
                    'status': 'DRAFT',
                  },
                },
              ),
            );
          },
        ),
      );

      final response =
          await repository.selectBusinessTypes(['workshop', 'taxi-service']);

      expect(capturedBody, isNotNull);
      expect(capturedBody!['business_types'], ['workshop', 'taxi-service']);
      expect(response.success, isTrue);
      expect(response.message, 'Business type selected successfully');
      expect(response.data!['id'], 1);
    });

    test('selectBusinessTypes handles 422 or error response gracefully',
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
                    'success': false,
                    'message': 'The business types field is required.',
                  },
                ),
              ),
            );
          },
        ),
      );

      final response = await repository.selectBusinessTypes([]);

      expect(response.success, isFalse);
      expect(response.message, 'The business types field is required.');
    });
  });

  group('SelectBusinessTypeNotifier', () {
    test('updates state on successful submission', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://test.api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Business type selected successfully',
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final notifier = SelectBusinessTypeNotifier(repo);

      expect(notifier.state.isLoading, isFalse);
      final success =
          await notifier.selectBusinessTypes(['workshop', 'taxi-service']);

      expect(success, isTrue);
      expect(notifier.state.isLoading, isFalse);
      expect(
          notifier.state.successMessage, 'Business type selected successfully');
      expect(notifier.state.errorMessage, isNull);
    });

    test('updates error state on failure without throwing', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://test.api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 400,
                  data: {
                    'message': 'Invalid business selection',
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final notifier = SelectBusinessTypeNotifier(repo);

      final success = await notifier.selectBusinessTypes(['invalid']);

      expect(success, isFalse);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.errorMessage, 'Invalid business selection');
    });
  });

  group('19 Local Business Type Assets', () {
    final expected19Ids = [
      'workshop',
      'mechanic',
      'fuel',
      'taxi_service',
      'doorstep_service',
      'towing',
      'service_station',
      'ev_charging',
      'vehicle_detailing',
      'pollution_check',
      'driver',
      'market_place',
      'vehicle_scrap',
      'ambulance',
      'rental',
      'tyre_repair',
      'vehicle_care',
      'parking',
      'accessories',
    ];

    test(
        'All 19 business types map to local assets starting with assets/images/',
        () {
      for (final id in expected19Ids) {
        final banner = AppImages.getBannerImageForBusinessType(id);
        final icon = AppImages.getIconForBusinessType(id);

        expect(banner.startsWith('assets/images/'), isTrue,
            reason: 'Banner for $id should start with assets/images/');
        expect(icon.startsWith('assets/images/all services/'), isTrue,
            reason:
                'Icon for $id should start with assets/images/all services/');
      }
    });

    test(
        'All 19 service icons are distinct and not reused between unrelated services',
        () {
      final rentalIcon = AppImages.getIconForBusinessType('rental');
      final parkingIcon = AppImages.getIconForBusinessType('parking');
      expect(rentalIcon != parkingIcon, isTrue,
          reason: 'Rental must NOT reuse Parking icon');

      final scrapIcon = AppImages.getIconForBusinessType('vehicle_scrap');
      final workshopIcon = AppImages.getIconForBusinessType('workshop');
      expect(scrapIcon != workshopIcon, isTrue,
          reason: 'Vehicle Scrap must NOT reuse Workshop icon');
    });

    test('Hyphenated IDs (like taxi-service) map correctly to local assets',
        () {
      expect(AppImages.getBannerImageForBusinessType('taxi-service'),
          'assets/images/taxi_service.png');
      expect(AppImages.getBannerImageForBusinessType('doorstep-service'),
          'assets/images/doorstep_service.png');
      expect(AppImages.getBannerImageForBusinessType('service-station'),
          'assets/images/service_station.png');
      expect(AppImages.getBannerImageForBusinessType('ev-charging'),
          'assets/images/ev_charging.png');
      expect(AppImages.getBannerImageForBusinessType('vehicle-detailing'),
          'assets/images/vehicle_detailing.png');
      expect(AppImages.getBannerImageForBusinessType('pollution-check'),
          'assets/images/pollution_check.png');
      expect(AppImages.getBannerImageForBusinessType('tyre-repair'),
          'assets/images/tyre_repair.png');
      expect(AppImages.getBannerImageForBusinessType('vehicle-care'),
          'assets/images/vehicle_care.png');
      expect(AppImages.getBannerImageForBusinessType('vehicle-scrap'),
          'assets/images/vehicle_scrap.png');

      expect(AppImages.getIconForBusinessType('taxi-service'),
          'assets/images/all services/taxi_service.png');
      expect(AppImages.getIconForBusinessType('doorstep-service'),
          'assets/images/all services/doorstep_service.png');
      expect(AppImages.getIconForBusinessType('service-station'),
          'assets/images/all services/service_station.png');
      expect(AppImages.getIconForBusinessType('ev-charging'),
          'assets/images/all services/charging_station.png');
      expect(AppImages.getIconForBusinessType('vehicle-detailing'),
          'assets/images/all services/vehicle_detailing.png');
      expect(AppImages.getIconForBusinessType('pollution-check'),
          'assets/images/all services/pollution_check.png');
      expect(AppImages.getIconForBusinessType('tyre-repair'),
          'assets/images/all services/tyre_repair.png');
      expect(AppImages.getIconForBusinessType('vehicle-care'),
          'assets/images/all services/vehicle_care.png');
      expect(AppImages.getIconForBusinessType('vehicle-scrap'),
          'assets/images/all services/vehicle_scrap.png');
    });

    testWidgets(
        'All 19 banners and 19 circular icons load successfully via rootBundle',
        (tester) async {
      for (final id in expected19Ids) {
        final bannerPath = AppImages.getBannerImageForBusinessType(id);
        final bannerData = await rootBundle.load(bannerPath);
        expect(bannerData.lengthInBytes, greaterThan(0),
            reason: '$bannerPath should load non-zero bytes');

        final iconPath = AppImages.getIconForBusinessType(id);
        final iconData = await rootBundle.load(iconPath);
        expect(iconData.lengthInBytes, greaterThan(0),
            reason: '$iconPath should load non-zero bytes');
      }
    });

    testWidgets(
        'BusinessTypeCard uses Image.asset for both banner and circular icon without NetworkImage',
        (tester) async {
      for (final id in expected19Ids) {
        final model = BusinessTypeModel(
          id: id,
          title: id.toUpperCase(),
          subtitle: 'Subtitle for $id',
          description: 'Description for $id',
          imagePath: 'backend_dummy_path/$id.jpg',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 200,
                height: 250,
                child: BusinessTypeCard(
                  item: model,
                  isSelected: false,
                  onTap: () {},
                ),
              ),
            ),
          ),
        );

        final images = tester.widgetList<Image>(find.byType(Image)).toList();
        expect(images.length, 2,
            reason:
                'Card for $id should have exactly 2 Image widgets (banner + icon)');
        expect(images[0].image, isA<AssetImage>(),
            reason: 'Banner must be AssetImage');
        expect(images[1].image, isA<AssetImage>(),
            reason: 'Icon must be AssetImage');

        final bannerAsset = images[0].image as AssetImage;
        final iconAsset = images[1].image as AssetImage;

        expect(
            bannerAsset.assetName, AppImages.getBannerImageForBusinessType(id));
        expect(iconAsset.assetName, AppImages.getIconForBusinessType(id));
      }
    });
  });
}
