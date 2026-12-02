import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/utils/service_photo_helper.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('service_photos_test_');
  });

  tearDownAll(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('ServicePhotoHelper Validation & Processing Tests', () {
    test('Throws PhotoValidationException when file does not exist', () async {
      final nonExistent = File('${tempDir.path}/does_not_exist.jpg');
      expect(
        () => ServicePhotoHelper.validateAndProcessPhoto(nonExistent),
        throwsA(isA<PhotoValidationException>().having(
          (e) => e.message,
          'message',
          contains('does not exist'),
        )),
      );
    });

    test('Throws PhotoValidationException for unsupported file formats', () async {
      final textFile = File('${tempDir.path}/notes.txt');
      await textFile.writeAsString('test text');

      expect(
        () => ServicePhotoHelper.validateAndProcessPhoto(textFile),
        throwsA(isA<PhotoValidationException>().having(
          (e) => e.message,
          'message',
          contains('Unsupported image format'),
        )),
      );
    });

    test('Accepts valid small JPG image without unnecessary recompression', () async {
      final smallJpg = File('${tempDir.path}/small.jpg');
      // 500 KB file
      final bytes = List<int>.filled(500 * 1024, 0xFF);
      await smallJpg.writeAsBytes(bytes);

      final result = await ServicePhotoHelper.validateAndProcessPhoto(smallJpg);

      expect(result.file.path, smallJpg.path);
      expect(result.originalSizeBytes, 500 * 1024);
      expect(result.finalSizeBytes, 500 * 1024);
      expect(result.wasCompressed, isFalse);
      expect(result.extension, 'jpg');
    });

    test('Format bytes utility formats sizes correctly', () {
      expect(ServicePhotoHelper.formatBytes(0), '0 B');
      expect(ServicePhotoHelper.formatBytes(500), '500 B');
      expect(ServicePhotoHelper.formatBytes(1500), '1.5 KB');
      expect(ServicePhotoHelper.formatBytes(2 * 1024 * 1024), '2.0 MB');
    });
  });

  group('ServicesPhotosRequestModel with Real Files and ProcessedPhotoFile', () {
    test('Attaches ProcessedPhotoFile instances directly to FormData', () async {
      final sampleFile = File('${tempDir.path}/storefront.jpg');
      await sampleFile.writeAsBytes([1, 2, 3, 4, 5, 6]);

      final processed = ProcessedPhotoFile(
        file: sampleFile,
        originalPath: sampleFile.path,
        originalSizeBytes: 6,
        finalSizeBytes: 6,
        extension: 'jpg',
        wasCompressed: false,
      );

      final request = ServicesPhotosRequestModel(
        branchId: 'branch_1729609123_784',
        categoryId: 'workshop',
        mainPhotos: {
          'branch_1729609123_784:front': processed,
        },
      );

      final formData = await request.toFormData();

      expect(formData.files.length, 1);
      expect(formData.files.first.key, 'main_photos[branch_1729609123_784:front]');
      expect(formData.files.first.value.filename, 'storefront.jpg');
    });

    test('Attaches multiple work photos with indexed keys', () async {
      final work1 = File('${tempDir.path}/bay1.jpg');
      await work1.writeAsBytes([10, 20]);
      final work2 = File('${tempDir.path}/bay2.jpg');
      await work2.writeAsBytes([30, 40]);

      final request = ServicesPhotosRequestModel(
        branchId: 'branch_1729609123_784',
        categoryId: 'workshop',
        workPhotos: {
          'branch_1729609123_784:repair': [work1.path, work2.path],
        },
      );

      final formData = await request.toFormData();

      expect(formData.files.length, 2);
      final fileKeys = formData.files.map((e) => e.key).toList();
      expect(fileKeys, contains('work_photos[branch_1729609123_784:repair_0]'));
      expect(fileKeys, contains('work_photos[branch_1729609123_784:repair_1]'));
    });

    test('Never attaches dummy placeholder strings like "Photo 1" or remote URLs', () async {
      const request = ServicesPhotosRequestModel(
        branchId: 'branch_1729609123_784',
        categoryId: 'workshop',
        mainPhotos: {
          'branch_1729609123_784:front': 'Photo 1',
        },
        workPhotos: {
          'branch_1729609123_784:repair': [
            'Photo 1',
            'Photo 2',
            'https://relaxplzz.com/yatracare/storage/photos/existing.jpg',
            '',
          ],
        },
      );

      final formData = await request.toFormData();

      expect(formData.files, isEmpty);
    });
  });

  group('Photo Providers & State Management Lifecycle Tests', () {
    test('Initial workPhotosProvider state is empty (no fake Photo 1 or Photo 2)', () {
      final container = ProviderContainer();
      final initialWorkPhotos = container.read(workPhotosProvider);
      expect(initialWorkPhotos, isEmpty);

      final businessWorkPhotos = container.read(businessWorkPhotosProvider);
      expect(businessWorkPhotos, isEmpty);

      final businessMainPhotos = container.read(businessMainPhotosProvider);
      expect(businessMainPhotos, isEmpty);

      final businessMainPaths = container.read(businessMainPhotoPathsProvider);
      expect(businessMainPaths, isEmpty);

      final businessWorkPaths = container.read(businessWorkPhotoPathsProvider);
      expect(businessWorkPaths, isEmpty);
    });

    test('resetOnboardingServicesAndPhotos resets state to empty without dummy items', () {
      final container = ProviderContainer();
      container.read(workPhotosProvider.notifier).state = ['/path/to/img1.jpg'];
      container.read(businessMainPhotosProvider.notifier).state = {'branch_1:workshop': true};
      container.read(businessMainPhotoPathsProvider.notifier).state = {'branch_1:workshop': '/path/to/main.jpg'};

      // Trigger reset
      resetOnboardingServicesAndPhotos(container.asWidgetRef());

      expect(container.read(workPhotosProvider), isEmpty);
      expect(container.read(businessMainPhotosProvider), isEmpty);
      expect(container.read(businessMainPhotoPathsProvider), isEmpty);
      expect(container.read(businessWorkPhotosProvider), isEmpty);
      expect(container.read(businessWorkPhotoPathsProvider), isEmpty);
    });
  });

  group('OnboardingRepository submitServicesAndPhotos with Real Files', () {
    late Dio testDio;

    setUp(() {
      testDio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
    });

    test('Submits multipart main and work photos and parses server confirmed URLs', () async {
      final mainFile = File('${tempDir.path}/main_sub.jpg');
      await mainFile.writeAsBytes([1, 2, 3, 4]);

      final workFile = File('${tempDir.path}/work_sub.jpg');
      await workFile.writeAsBytes([5, 6, 7, 8]);

      testDio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, ApiEndpoints.saveServicesAndPhotos);
          expect(options.data, isA<FormData>());
          final formData = options.data as FormData;
          expect(formData.files.length, 2);

          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'success': true,
              'message': 'Services and photos saved successfully',
              'data': {
                'provider_id': 12,
                'branch_id': 'branch_1729609123_784',
                'main_photos': {
                  'branch_1729609123_784:front':
                      'https://relaxplzz.com/yatracare/storage/photos/server_front.jpg',
                },
                'work_photos': {
                  'branch_1729609123_784:repair':
                      'https://relaxplzz.com/yatracare/storage/photos/server_repair.jpg',
                },
                'services': [
                  {'id': 'w_ac', 'category_id': 'workshop'}
                ],
              },
            },
          ));
        },
      ));

      final repo = OnboardingRepositoryImpl(dio: testDio);
      final response = await repo.submitServicesAndPhotos(
        ServicesPhotosRequestModel(
          branchId: 'branch_1729609123_784',
          categoryId: 'workshop',
          selectedServices: const [
            ServiceCatalogItemModel(
              id: 'w_ac',
              title: 'AC Repair',
              categoryId: 'workshop',
              isSelected: true,
            ),
          ],
          mainPhotos: {
            'branch_1729609123_784:front': mainFile.path,
          },
          workPhotos: {
            'branch_1729609123_784:repair': workFile.path,
          },
        ),
      );

      expect(response.success, isTrue);
      expect(response.data?.branchId, 'branch_1729609123_784');
      expect(response.data?.mainPhotos['branch_1729609123_784:front'],
          'https://relaxplzz.com/yatracare/storage/photos/server_front.jpg');
      expect(response.data?.workPhotos['branch_1729609123_784:repair'],
          'https://relaxplzz.com/yatracare/storage/photos/server_repair.jpg');
    });
  });
}

extension on ProviderContainer {
  WidgetRef asWidgetRef() => _MockWidgetRef(this);
}

class _MockWidgetRef implements WidgetRef {
  final ProviderContainer _container;
  _MockWidgetRef(this._container);

  @override
  BuildContext get context => throw UnimplementedError();

  @override
  bool exists(ProviderBase<Object?> provider) => _container.exists(provider);

  @override
  void invalidate(ProviderOrFamily provider) => _container.invalidate(provider);

  @override
  void listen<T>(
    ProviderListenable<T> provider,
    void Function(T? previous, T next) listener, {
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    _container.listen(provider, listener, onError: onError);
  }

  @override
  ProviderSubscription<T> listenManual<T>(
    ProviderListenable<T> provider,
    void Function(T? previous, T next) listener, {
    void Function(Object error, StackTrace stackTrace)? onError,
    bool fireImmediately = false,
  }) {
    return _container.listen(provider, listener,
        onError: onError, fireImmediately: fireImmediately);
  }

  @override
  T read<T>(ProviderListenable<T> provider) => _container.read(provider);

  @override
  T refresh<T>(Refreshable<T> provider) => _container.refresh(provider);

  @override
  T watch<T>(ProviderListenable<T> provider) => _container.read(provider);
}
