import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/utils/document_file_helper.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('doc_upload_test_');
  });

  tearDownAll(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('DocumentFileHelper Unit Tests', () {
    test('Formats byte sizes accurately to human-readable strings', () {
      expect(DocumentFileHelper.formatBytes(0), '0 B');
      expect(DocumentFileHelper.formatBytes(500), '500 B');
      expect(DocumentFileHelper.formatBytes(1024), '1.0 KB');
      expect(DocumentFileHelper.formatBytes(1024 * 500), '500.0 KB');
      expect(DocumentFileHelper.formatBytes(1024 * 1024), '1.0 MB');
      expect(DocumentFileHelper.formatBytes(5 * 1024 * 1024), '5.0 MB');
    });

    test('Normalizes document IDs to API document type keys', () {
      expect(
          DocumentFileHelper.normalizeDocumentType('loc_1_trade_license'),
          'trade_license');
      expect(
          DocumentFileHelper.normalizeDocumentType('branch_888_lease_agreement'),
          'lease_agreement');
      expect(
          DocumentFileHelper.normalizeDocumentType('branch_888_fire_noc'),
          'fire_noc');
      expect(
          DocumentFileHelper.normalizeDocumentType('license'),
          'driving_license');
      expect(
          DocumentFileHelper.normalizeDocumentType('aadhar'),
          'aadhar');
      expect(
          DocumentFileHelper.normalizeDocumentType('technical'),
          'technical_certificate');
      expect(
          DocumentFileHelper.normalizeDocumentType('workshop_proof'),
          'workshop_association_proof');
    });

    test('Rejects unsupported file formats', () async {
      final invalidFile = File('${tempDir.path}/test_doc.exe')
        ..writeAsStringSync('binary content');

      expect(
        () => DocumentFileHelper.validateAndProcessFile(
            invalidFile, 'test_doc.exe'),
        throwsA(isA<DocumentValidationException>().having(
          (e) => e.message,
          'message',
          contains('Unsupported file format: .exe'),
        )),
      );
    });

    test('Rejects empty 0-byte files', () async {
      final emptyFile = File('${tempDir.path}/empty.pdf')..createSync();

      expect(
        () =>
            DocumentFileHelper.validateAndProcessFile(emptyFile, 'empty.pdf'),
        throwsA(isA<DocumentValidationException>().having(
          (e) => e.message,
          'message',
          contains('empty (0 bytes)'),
        )),
      );
    });

    test('Accepts valid PDF <= 5MB without recompression', () async {
      final validPdf = File('${tempDir.path}/valid_license.pdf')
        ..writeAsBytesSync(List.filled(100 * 1024, 0x25)); // 100 KB

      final processed = await DocumentFileHelper.validateAndProcessFile(
          validPdf, 'valid_license.pdf');

      expect(processed.extension, 'pdf');
      expect(processed.wasCompressed, isFalse);
      expect(processed.finalSizeBytes, 100 * 1024);
    });

    test('Rejects oversized PDF > 5MB with clear instructional error', () async {
      // Mocking 5MB + 1KB
      final oversizedPdf = File('${tempDir.path}/huge.pdf')
        ..writeAsBytesSync(List.filled((5 * 1024 * 1024) + 1024, 0x25));

      expect(
        () => DocumentFileHelper.validateAndProcessFile(
            oversizedPdf, 'huge.pdf'),
        throwsA(isA<DocumentValidationException>().having(
          (e) => e.message,
          'message',
          contains('exceeds the 5MB limit'),
        )),
      );
    });
  });

  group('DocumentUploadResponse Model Tests', () {
    test('Parses successful backend response with document items', () {
      final json = {
        "success": true,
        "message": "Documents submitted successfully",
        "data": [
          {
            "id": 8,
            "provider_id": 3,
            "branch_id": "branch_1729609123_784",
            "document_type": "trade_license",
            "title": "Trade License",
            "file_path": "provider_documents/license_aluva.pdf",
            "original_filename": "aluva_panchayat_permit.pdf",
            "status": "PENDING"
          }
        ]
      };

      final response = DocumentUploadResponse.fromJson(json);

      expect(response.success, isTrue);
      expect(response.message, 'Documents submitted successfully');
      expect(response.data.length, 1);

      final item = response.data.first;
      expect(item.id, 8);
      expect(item.providerId, 3);
      expect(item.branchId, 'branch_1729609123_784');
      expect(item.documentType, 'trade_license');
      expect(item.filePath, 'provider_documents/license_aluva.pdf');
      expect(item.originalFilename, 'aluva_panchayat_permit.pdf');
      expect(item.status, 'PENDING');
    });

    test('Parses backend response with empty data array safely', () {
      final json = {
        "success": true,
        "message": "Upload acknowledged",
        "data": []
      };

      final response = DocumentUploadResponse.fromJson(json);

      expect(response.success, isTrue);
      expect(response.data, isEmpty);
    });
  });

  group('OnboardingRepository.uploadDocument Tests', () {
    test('Accepts branch_1 when branchId is primary branch',
        () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      FormData? capturedFormData;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.data is FormData) {
              capturedFormData = options.data as FormData;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Documents submitted successfully',
                  'data': [
                    {
                      'id': 101,
                      'provider_id': 1,
                      'branch_id': 'branch_1',
                      'document_type': 'trade_license',
                      'file_path': 'provider_documents/test_trade.pdf',
                      'original_filename': 'test_trade.pdf',
                      'status': 'PENDING'
                    }
                  ],
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final dummyFile = File('${tempDir.path}/test_trade.pdf')
        ..writeAsStringSync('valid pdf content');

      final result = await repo.uploadDocument(
        documentType: 'trade_license',
        file: dummyFile,
        branchId: 'branch_1',
      );

      expect(result.success, isTrue);
      expect(capturedFormData?.fields.any((f) => f.key == 'branch_id' && f.value == 'branch_1'), isTrue);
    });

    test('Constructs FormData with multipart key documents[trade_license] and branch_id',
        () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      FormData? capturedFormData;
      String? capturedPath;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            if (options.data is FormData) {
              capturedFormData = options.data as FormData;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Documents submitted successfully",
                  "data": [
                    {
                      "id": 101,
                      "provider_id": 1,
                      "branch_id": "branch_1729609123_784",
                      "document_type": "trade_license",
                      "file_path": "provider_documents/permit.pdf",
                      "original_filename": "permit.pdf",
                      "status": "PENDING"
                    }
                  ]
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final testFile = File('${tempDir.path}/permit.pdf')
        ..writeAsStringSync('permit content');

      final result = await repo.uploadDocument(
        documentType: 'trade_license',
        file: testFile,
        branchId: 'branch_1729609123_784',
        categoryId: 'workshop',
      );

      expect(capturedPath, ApiEndpoints.uploadDocuments);
      expect(capturedFormData, isNotNull);

      final fields = Map.fromEntries(
        capturedFormData!.fields.map((f) => MapEntry(f.key, f.value)),
      );
      expect(fields['branch_id'], 'branch_1729609123_784');
      expect(fields['category_id'], 'workshop');

      final files = capturedFormData!.files;
      expect(files.length, 1);
      expect(files.first.key, 'documents[trade_license]');
      expect(files.first.value.filename, 'permit.pdf');

      expect(result.success, isTrue);
      expect(result.data.length, 1);
      expect(result.data.first.id, 101);
      expect(result.data.first.branchId, 'branch_1729609123_784');
    });

    test('Treats HTTP 200 with data: [] as unconfirmed save', () async {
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
                  "message": "Accepted",
                  "data": []
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final testFile = File('${tempDir.path}/aadhar.pdf')
        ..writeAsStringSync('aadhar content');

      final result = await repo.uploadDocument(
        documentType: 'aadhar',
        file: testFile,
      );

      expect(result.success, isFalse);
      expect(result.message,
          contains('no document confirmation record'));
    });

    test('Handles HTTP 413 Payload Too Large gracefully', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 413,
                  data: {
                    "message": "The uploaded file exceeds the allowed upload limit."
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final testFile = File('${tempDir.path}/large.jpg')
        ..writeAsStringSync('dummy bytes');

      final result = await repo.uploadDocument(
        documentType: 'trade_license',
        file: testFile,
      );

      expect(result.success, isFalse);
      expect(result.message, contains('exceeds the allowed upload limit'));
    });
  });

  group('PerServiceDocumentsNotifier Integration Tests', () {
    test('Uploads file, preserves branch association, and allows retry without re-picking',
        () async {
      final testFile = File('${tempDir.path}/my_license.pdf')
        ..writeAsStringSync('test license');

      bool shouldSucceed = false;

      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!shouldSucceed) {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: 500,
                    data: {"message": "Internal Server Error"},
                  ),
                  type: DioExceptionType.badResponse,
                ),
              );
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Documents submitted successfully",
                  "data": [
                    {
                      "id": 999,
                      "branch_id": "branch_1729609123_784",
                      "document_type": "trade_license",
                      "file_path": "docs/my_license.pdf",
                      "status": "PENDING"
                    }
                  ]
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            OnboardingRepositoryImpl(dio: dio),
          ),
          branchesProvider.overrideWith(() {
            final notifier = BranchListNotifier();
            return notifier;
          }),
        ],
      );

      // Provide a confirmed backend branch
      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1729609123_784',
          name: 'Main Branch Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ]);

      final notifier = container.read(perServiceDocumentsProvider.notifier);

      // 1. Initial attempt fails
      shouldSucceed = false;
      final failResponse = await notifier.uploadDocumentFile(
        catId: 'workshop',
        docId: 'branch_1729609123_784_trade_license',
        file: testFile,
        branchId: 'branch_1729609123_784',
      );

      expect(failResponse.success, isFalse);
      final docsAfterFail = notifier.getDocuments('workshop', 'Workshop',
          branchId: 'branch_1729609123_784');
      final failedDoc = docsAfterFail.firstWhere(
          (d) => d.id == 'branch_1729609123_784_trade_license');
      expect(failedDoc.uploadStatus, DocumentUploadStatus.failed);
      expect(failedDoc.isUploaded, isFalse);
      expect(failedDoc.localFilePath, testFile.path);

      // 2. Retry succeeds using preserved localFilePath without re-picking
      shouldSucceed = true;
      final retryResponse = await notifier.retryUpload(
        catId: 'workshop',
        docId: 'branch_1729609123_784_trade_license',
        branchId: 'branch_1729609123_784',
      );

      expect(retryResponse, isNotNull);
      expect(retryResponse!.success, isTrue);

      final docsAfterSuccess = notifier.getDocuments('workshop', 'Workshop',
          branchId: 'branch_1729609123_784');
      final successDoc = docsAfterSuccess.firstWhere(
          (d) => d.id == 'branch_1729609123_784_trade_license');
      expect(successDoc.uploadStatus, DocumentUploadStatus.uploaded);
      expect(successDoc.isUploaded, isTrue);
      expect(successDoc.remoteDocumentId, 999);
      expect(successDoc.branchId, 'branch_1729609123_784');

      // 3. Remove document resets state cleanly
      notifier.removeDocument('workshop', 'branch_1729609123_784_trade_license',
          branchId: 'branch_1729609123_784');
      final docsAfterRemove = notifier.getDocuments('workshop', 'Workshop',
          branchId: 'branch_1729609123_784');
      final removedDoc = docsAfterRemove.firstWhere(
          (d) => d.id == 'branch_1729609123_784_trade_license');
      expect(removedDoc.isUploaded, isFalse);
      expect(removedDoc.uploadStatus, DocumentUploadStatus.idle);
      expect(removedDoc.localFilePath, isNull);
    });
  });
}
