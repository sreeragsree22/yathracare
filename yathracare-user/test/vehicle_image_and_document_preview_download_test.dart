import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/core/widgets/vehicle_image_widget.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';
import 'package:yathra_care/features/dashboard/data/repositories/vehicle_document_repository.dart';
import 'package:yathra_care/features/dashboard/presentation/widgets/vehicle_document_card_widget.dart';
import 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String fakePath;
  FakePathProviderPlatform(this.fakePath);

  @override
  Future<String?> getApplicationDocumentsPath() async => fakePath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('yathra_test_');
    PathProviderPlatform.instance = FakePathProviderPlatform(tempDir.path);
  });

  tearDownAll(() {
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('1. Confirmed Vehicle List API Data Integrity (ID: 7)', () {
    test('UserVehicleModel parses confirmed vehicle 7 response with image_url & vehicle_image', () {
      final json = {
        'id': 7,
        'user_id': 1,
        'vehicle_type': 'car',
        'brand': 'Maruti Suzuki',
        'model': 'Swift Dzire',
        'variant': 'VXI',
        'fuel_type': 'Petrol',
        'registration_number': 'KL-07-CD-5678',
        'year': 2024,
        'color': 'White',
        'image_url': 'https://relaxplzz.com/yatracare/public/storage/user_vehicles/NV3Zlv5bNP515xfH1a5Zq3oxqkShxdKfuAqpJ4i0.png',
        'vehicle_image': 'https://relaxplzz.com/yatracare/public/storage/user_vehicles/NV3Zlv5bNP515xfH1a5Zq3oxqkShxdKfuAqpJ4i0.png',
        'is_active': 1,
      };

      final vehicle = UserVehicleModel.fromJson(json);

      expect(vehicle.id, equals('7'));
      expect(vehicle.vehicleType, equals('car'));
      expect(vehicle.brand, equals('Maruti Suzuki'));
      expect(vehicle.model, equals('Swift Dzire'));
      expect(vehicle.variant, equals('VXI'));
      expect(vehicle.fuelType, equals('Petrol'));
      expect(vehicle.registrationNumber, equals('KL-07-CD-5678'));
      expect(vehicle.year, equals(2024));
      expect(vehicle.color, equals('White'));
      expect(vehicle.imageUrl, equals('https://relaxplzz.com/yatracare/public/storage/user_vehicles/NV3Zlv5bNP515xfH1a5Zq3oxqkShxdKfuAqpJ4i0.png'));
      expect(vehicle.vehicleImage, equals('https://relaxplzz.com/yatracare/public/storage/user_vehicles/NV3Zlv5bNP515xfH1a5Zq3oxqkShxdKfuAqpJ4i0.png'));
      expect(vehicle.isActive, isTrue);
      expect(vehicle.effectiveImageUrl, equals('https://relaxplzz.com/yatracare/public/storage/user_vehicles/NV3Zlv5bNP515xfH1a5Zq3oxqkShxdKfuAqpJ4i0.png'));
      expect(vehicle.displayName, equals('Swift Dzire'));
      expect(vehicle.specsSummary, equals('Petrol • VXI • 2024 • White'));
    });
  });

  group('2. Confirmed Vehicle Document API Data Integrity (ID: 3, Vehicle: 7)', () {
    test('VehicleDocumentModel parses confirmed document 3 with file_url and preview_url', () {
      final json = {
        'id': 3,
        'vehicle_id': 7,
        'document_type': 'rc_book',
        'title': 'RC Book',
        'document_number': 'hhv',
        'issuer': null,
        'file_url': 'https://relaxplzz.com/yatracare/public/storage/user_documents/VzGOLQNvUHUoJJKtTh9Pcj8D9IL7pwxHuUgua1fN.jpg',
        'preview_url': 'https://relaxplzz.com/yatracare/public/storage/user_documents/VzGOLQNvUHUoJJKtTh9Pcj8D9IL7pwxHuUgua1fN.jpg',
        'status': 'approved',
      };

      final doc = VehicleDocumentModel.fromJson(json);

      expect(doc.id, equals('3'));
      expect(doc.vehicleId, equals('7'));
      expect(doc.documentType, equals('rc_book'));
      expect(doc.displayName, equals('RC Book'));
      expect(doc.documentNumber, equals('hhv'));
      expect(doc.isUploaded, isTrue);
      expect(doc.hasFile, isTrue);
      expect(doc.isImage, isTrue);
      expect(doc.isPdf, isFalse);
      expect(doc.fileExtension, equals('jpg'));
      expect(doc.effectiveFileUrl, equals('https://relaxplzz.com/yatracare/public/storage/user_documents/VzGOLQNvUHUoJJKtTh9Pcj8D9IL7pwxHuUgua1fN.jpg'));
      expect(doc.effectivePreviewUrl, equals('https://relaxplzz.com/yatracare/public/storage/user_documents/VzGOLQNvUHUoJJKtTh9Pcj8D9IL7pwxHuUgua1fN.jpg'));
      expect(doc.displayMaskedNumber, equals('hhv'));
    });

    test('VehicleDocumentModel parses PDF document correctly', () {
      final json = {
        'id': 10,
        'vehicle_id': 7,
        'document_type': 'insurance',
        'title': 'Insurance Policy',
        'document_number': 'POL12345678',
        'file_url': 'https://relaxplzz.com/yatracare/storage/docs/policy.pdf',
        'status': 'uploaded',
      };

      final doc = VehicleDocumentModel.fromJson(json);

      expect(doc.isUploaded, isTrue);
      expect(doc.isPdf, isTrue);
      expect(doc.isImage, isFalse);
      expect(doc.fileExtension, equals('pdf'));
      expect(doc.displayMaskedNumber, equals('•••• •••• 5678'));
    });
  });

  group('3. Vehicle Document Repository Real Download & Error Handling Tests', () {
    test('downloadDocumentFile downloads bytes and writes to local disk', () async {
      final dio = Dio();
      final sampleBytes = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);

      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<List<int>>(
              requestOptions: options,
              statusCode: 200,
              data: sampleBytes,
            ),
          );
        },
      ));

      final repo = VehicleDocumentRepository(dioClient: DioClient.withDio(dio));

      final file = await repo.downloadDocumentFile(
        fileUrl: 'https://relaxplzz.com/yatracare/public/storage/user_documents/sample.jpg',
        targetFileName: 'rc_book_3.jpg',
      );

      expect(file.existsSync(), isTrue);
      expect(file.readAsBytesSync(), equals(sampleBytes));
      expect(file.path.endsWith('rc_book_3.jpg'), isTrue);
    });

    test('downloadDocumentFile handles HTTP 404 with descriptive exception', () async {
      final dio = Dio();

      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: 404,
                data: '404 Not Found',
              ),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ));

      final repo = VehicleDocumentRepository(dioClient: DioClient.withDio(dio));

      expect(
        () async => await repo.downloadDocumentFile(
          fileUrl: 'https://relaxplzz.com/yatracare/public/storage/user_documents/missing.jpg',
          targetFileName: 'missing.jpg',
        ),
        throwsA(predicate((e) =>
            e is Exception && e.toString().contains('404'))),
      );
    });
  });

  group('4. VehicleDocumentCardWidget Interaction Tests', () {
    testWidgets('VehicleDocumentCardWidget renders document and triggers onTapPreview when tapped', (tester) async {
      final doc = VehicleDocumentModel(
        id: '3',
        vehicleId: '7',
        documentType: 'rc_book',
        displayName: 'RC Book',
        documentNumber: 'hhv',
        fileUrl: 'https://relaxplzz.com/yatracare/public/storage/user_documents/rc.jpg',
        status: DocumentStatus.uploaded,
      );

      bool previewTapped = false;
      bool downloadTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VehicleDocumentCardWidget(
              document: doc,
              onTapPreview: () => previewTapped = true,
              onTapDownload: () => downloadTapped = true,
              onTapUpload: () {},
              onTapDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('RC Book'), findsOneWidget);
      expect(find.text('Uploaded'), findsOneWidget);
      expect(find.text('hhv'), findsOneWidget);

      // Tapping the card should trigger onTapPreview
      await tester.tap(find.text('RC Book'));
      await tester.pump();

      expect(previewTapped, isTrue);
      expect(downloadTapped, isFalse);
    });
  });

  group('5. VehicleImageWidget Rendering & Placeholder Tests', () {
    testWidgets('VehicleImageWidget shows placeholder with car icon when imageUrl is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VehicleImageWidget(
              networkImageUrl: null,
              width: 100.0,
              height: 70.0,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.directions_car_outlined), findsOneWidget);
    });
  });
}
