import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class _TestBranchListNotifier extends BranchListNotifier {
  @override
  List<BranchModel> build() => const [
        BranchModel(
          id: 'branch_1792744686_333',
          name: 'Main Branch',
          address: '123 MG Road, Kochi',
          enabledServiceCategoryIds: {'workshop'},
          isPrimary: true,
        ),
      ];
}

void main() {
  group('ServicesPhotosRequestModel & FormData Encoding Tests', () {
    test(
        'Encodes branch_id, category_id and selected_services with indexed multipart keys',
        () async {
      const request = ServicesPhotosRequestModel(
        branchId: 'branch_1792744686_333',
        categoryId: 'workshop',
        selectedServices: [
          ServiceCatalogItemModel(
            id: '101',
            title: 'AC Repair',
            categoryId: 'workshop',
            isSelected: true,
          ),
          ServiceCatalogItemModel(
            id: '102',
            title: 'Engine Repair',
            categoryId: 'workshop',
            isSelected: true,
          ),
        ],
      );

      final formData = await request.toFormData();

      final fieldsMap = Map.fromEntries(
        formData.fields.map((e) => MapEntry(e.key, e.value)),
      );

      expect(fieldsMap['branch_id'], 'branch_1792744686_333');
      expect(fieldsMap['category_id'], 'workshop');
      expect(fieldsMap['selected_services[0][id]'], '101');
      expect(fieldsMap['selected_services[0][category_id]'], 'workshop');
      expect(fieldsMap['selected_services[1][id]'], '102');
      expect(fieldsMap['selected_services[1][category_id]'], 'workshop');
      expect(formData.files, isEmpty);
    });

    test(
        'Attaches branch-scoped main and work photos with {branch_id}:{slot} keys',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('photos_test');
      final mainFile = File('${tempDir.path}/front.jpg');
      await mainFile.writeAsBytes([1, 2, 3, 4]);

      final workFile = File('${tempDir.path}/repair.jpg');
      await workFile.writeAsBytes([5, 6, 7, 8]);

      final request = ServicesPhotosRequestModel(
        branchId: 'branch_1792744686_333',
        categoryId: 'workshop',
        selectedServices: const [
          ServiceCatalogItemModel(
            id: '101',
            title: 'AC Repair',
            categoryId: 'workshop',
            isSelected: true,
          ),
        ],
        mainPhotos: {
          'branch_1792744686_333:front': mainFile.path,
        },
        workPhotos: {
          'branch_1792744686_333:repair': workFile.path,
        },
      );

      final formData = await request.toFormData();

      expect(formData.files.length, 2);
      final fileKeys = formData.files.map((e) => e.key).toList();
      expect(fileKeys, contains('main_photos[branch_1792744686_333:front]'));
      expect(fileKeys, contains('work_photos[branch_1792744686_333:repair]'));

      await tempDir.delete(recursive: true);
    });

    test(
        'Omits placeholder images, empty paths, and URLs without fabricating fake files',
        () async {
      const request = ServicesPhotosRequestModel(
        branchId: 'branch_1792744686_333',
        categoryId: 'workshop',
        mainPhotos: {
          'branch_1792744686_333:front': 'Photo 1',
          'branch_1792744686_333:back': 'https://example.com/image.jpg',
          'branch_1792744686_333:side': '',
        },
        workPhotos: {
          'branch_1792744686_333:repair': ['Photo 1', 'Photo 2', ''],
        },
      );

      final formData = await request.toFormData();

      expect(formData.files, isEmpty);
    });

    test(
        'Isolates photos between branches: branch 2 photos are not added to branch 1 request',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('isolation_test');
      final b1File = File('${tempDir.path}/b1_front.jpg');
      await b1File.writeAsBytes([1, 1]);
      final b2File = File('${tempDir.path}/b2_front.jpg');
      await b2File.writeAsBytes([2, 2]);

      final requestBranch1 = ServicesPhotosRequestModel(
        branchId: 'branch_1',
        categoryId: 'workshop',
        mainPhotos: {
          'branch_1:front': b1File.path,
          'branch_2:front': b2File.path,
        },
      );

      final formData1 = await requestBranch1.toFormData();

      expect(formData1.files.length, 1);
      expect(formData1.files.first.key, 'main_photos[branch_1:front]');

      await tempDir.delete(recursive: true);
    });
  });

  group('ServicesPhotosResponse Parsing Tests', () {
    test(
        'Parses successful response with data, branch_id, services and photo URLs',
        () {
      final json = {
        'success': true,
        'message': 'Services and photos saved successfully',
        'data': {
          'provider_id': 30,
          'branch_id': 'branch_1792744686_333',
          'main_photos': {
            'branch_1792744686_333:front':
                'https://relaxplzz.com/yatracare/storage/photos/front.jpg'
          },
          'work_photos': {
            'branch_1792744686_333:repair':
                'https://relaxplzz.com/yatracare/storage/photos/repair.jpg'
          },
          'services': [
            {'id': 101, 'category_id': 'workshop'}
          ]
        }
      };

      final response = ServicesPhotosResponse.fromJson(json);

      expect(response.success, isTrue);
      expect(response.message, 'Services and photos saved successfully');
      expect(response.data, isNotNull);
      expect(response.data!.providerId, 30);
      expect(response.data!.branchId, 'branch_1792744686_333');
      expect(response.data!.mainPhotos['branch_1792744686_333:front'],
          'https://relaxplzz.com/yatracare/storage/photos/front.jpg');
      expect(response.data!.workPhotos['branch_1792744686_333:repair'],
          'https://relaxplzz.com/yatracare/storage/photos/repair.jpg');
      expect(response.data!.services.length, 1);
    });

    test('Parses validation error response safely', () {
      final json = {
        'success': false,
        'message': 'The given data was invalid.',
        'errors': {
          'category_id': ['The category id field is required.'],
        }
      };

      final response = ServicesPhotosResponse.fromJson(json);

      expect(response.success, isFalse);
      expect(response.message, 'The given data was invalid.');
      expect(response.errors, isNotNull);
      expect(response.errors!['category_id'],
          contains('The category id field is required.'));
    });
  });

  group('OnboardingRepository submitServicesAndPhotos HTTP Tests', () {
    late Dio testDio;

    setUp(() {
      testDio =
          Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
    });

    test(
        'Dispatches POST /onboarding/services-photos with valid FormData and receives success',
        () async {
      String? capturedPath;
      dynamic capturedData;

      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedPath = options.path;
          capturedData = options.data;
          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Services and photos saved successfully',
              'data': {
                'provider_id': 30,
                'branch_id': 'branch_1792744686_333',
                'services': [
                  {'id': 101, 'category_id': 'workshop'}
                ],
              }
            },
          ));
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: testDio);
      final response = await repo.submitServicesAndPhotos(
        const ServicesPhotosRequestModel(
          branchId: 'branch_1792744686_333',
          categoryId: 'workshop',
          selectedServices: [
            ServiceCatalogItemModel(
              id: '101',
              title: 'AC Repair',
              categoryId: 'workshop',
              isSelected: true,
            ),
          ],
        ),
      );

      expect(capturedPath, ApiEndpoints.saveServicesAndPhotos);
      expect(capturedData, isA<FormData>());
      final formData = capturedData as FormData;
      final fields =
          Map.fromEntries(formData.fields.map((e) => MapEntry(e.key, e.value)));
      expect(fields['branch_id'], 'branch_1792744686_333');
      expect(fields['category_id'], 'workshop');
      expect(fields['selected_services[0][id]'], '101');

      expect(response.success, isTrue);
      expect(response.data?.branchId, 'branch_1792744686_333');
    });

    test('Handles 422 validation error properly without throwing', () async {
      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 422,
              data: {
                'success': false,
                'message': 'Validation failed',
                'errors': {
                  'category_id': ['Invalid category id'],
                }
              },
            ),
            type: DioExceptionType.badResponse,
          ));
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: testDio);
      final response = await repo.submitServicesAndPhotos(
        const ServicesPhotosRequestModel(
          branchId: 'branch_1792744686_333',
        ),
      );

      expect(response.success, isFalse);
      expect(response.message, 'Validation failed');
      expect(response.errors?['category_id'], contains('Invalid category id'));
    });

    test('Handles network connection error properly', () async {
      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            message: 'No internet',
          ));
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: testDio);
      final response = await repo.submitServicesAndPhotos(
        const ServicesPhotosRequestModel(
          branchId: 'branch_1792744686_333',
        ),
      );

      expect(response.success, isFalse);
      expect(response.message, contains('Network connection error'));
    });
  });

  group('ServicesPhotosScreen Widget Integration Tests', () {
    testWidgets(
        'Tapping Continue submits services-photos and navigates to staffAvailability',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
          branchesProvider.overrideWith(() => _TestBranchListNotifier()),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            routes: {
              '/': (context) => const ServicesPhotosScreen(),
              AppRouter.staffAvailability: (context) =>
                  const Scaffold(body: Text('Staff Availability Screen')),
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Continue button is present
      final continueButton = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueButton, findsOneWidget);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      // Confirms navigation succeeded
      expect(find.text('Staff Availability Screen'), findsOneWidget);
    });
  });
}
