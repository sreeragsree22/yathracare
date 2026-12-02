import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/utils/document_file_helper.dart';
import 'package:yathracare_provider/features/mechanic/data/mechanic_repository.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_upload_documents_screen.dart';
import 'package:yathracare_provider/features/mechanic/providers/mechanic_providers.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('mechanic_docs_test_');
  });

  tearDownAll(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('1. Mechanic Document UI Fields & Specification Tests', () {
    test('Initial mechanic documents has exactly the 5 specified fields', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final docs = container.read(mechanicDocumentsProvider).documents;

      expect(docs.length, 5, reason: 'Must contain exactly 5 documents');
      expect(docs.map((d) => d.id).toList(), [
        'aadhar',
        'license',
        'experience',
        'technical',
        'workshop_proof',
      ]);

      final aadhar = docs.firstWhere((d) => d.id == 'aadhar');
      expect(aadhar.title, 'Aadhaar Card');
      expect(aadhar.isRequired, isTrue);

      final license = docs.firstWhere((d) => d.id == 'license');
      expect(license.title, 'Driving License');

      final experience = docs.firstWhere((d) => d.id == 'experience');
      expect(experience.title, 'Experience Certificate');
      expect(experience.isRequired, isFalse);

      final technical = docs.firstWhere((d) => d.id == 'technical');
      expect(technical.title, 'Technical Diploma / Certificate');
      expect(technical.isRequired, isFalse);

      final workshopProof = docs.firstWhere((d) => d.id == 'workshop_proof');
      expect(workshopProof.title, 'Workshop ID / Proof');
      expect(workshopProof.isRequired, isFalse);
    });

    test('File format and size validation: accepts <= 5MB PDF, JPG, PNG', () async {
      final samplePdf = File('${tempDir.path}/license.pdf')
        ..writeAsBytesSync(List.filled(250 * 1024, 0x25)); // 250 KB

      final processedPdf =
          await DocumentFileHelper.validateAndProcessFile(samplePdf, 'license.pdf');
      expect(processedPdf.extension, 'pdf');
      expect(processedPdf.finalSizeBytes, 250 * 1024);

      final sampleJpg = File('${tempDir.path}/aadhar.jpg')
        ..writeAsBytesSync(List.filled(400 * 1024, 0xFF)); // 400 KB

      final processedJpg =
          await DocumentFileHelper.validateAndProcessFile(sampleJpg, 'aadhar.jpg');
      expect(processedJpg.extension, 'jpg');
      expect(processedJpg.finalSizeBytes, 400 * 1024);
    });

    test('Rejects oversized PDF exceeding 5 MB limit', () async {
      final oversizedPdf = File('${tempDir.path}/large.pdf')
        ..writeAsBytesSync(List.filled(6 * 1024 * 1024, 0x25)); // 6 MB

      expect(
        () => DocumentFileHelper.validateAndProcessFile(oversizedPdf, 'large.pdf'),
        throwsA(isA<DocumentValidationException>().having(
          (e) => e.message,
          'message',
          contains('exceeds the 5MB limit'),
        )),
      );
    });
  });

  group('2. Driving License Conditional Validation (owns_vehicle) Tests', () {
    test('When owns_vehicle = true, Driving License is required and blocks submission if missing', () async {
      final dio = Dio();
      final container = ProviderContainer(
        overrides: [
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      // Ensure ownsVehicle is true
      container.read(mechanicPersonalInfoProvider.notifier).updateOwnsVehicle(true);

      // Select Aadhaar only
      final aadharFile = File('${tempDir.path}/aadhar_only.pdf')
        ..writeAsBytesSync(List.filled(10 * 1024, 0x25));
      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'aadhar',
            file: aadharFile,
            originalName: 'aadhar_only.pdf',
            sizeBytes: 10 * 1024,
          );

      final uploadNotifier = container.read(mechanicDocumentUploadProvider.notifier);
      final response = await uploadNotifier.uploadSelectedDocuments();

      expect(response.success, isFalse);
      expect(response.message, contains('Driving License'));
    });

    test('When owns_vehicle = false, Driving License is NOT required and submission proceeds with only Aadhaar', () async {
      final aadharFile = File('${tempDir.path}/aadhar_alone.pdf')
        ..writeAsBytesSync(List.filled(15 * 1024, 0x25));

      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      FormData? capturedFormData;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (options.data is FormData) {
              capturedFormData = options.data as FormData;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Documents uploaded successfully",
                  "data": [
                    {
                      "id": 1,
                      "document_type": "aadhar",
                      "title": "Aadhaar Card",
                      "status": "UPLOADED"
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
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      // Set ownsVehicle to false
      container.read(mechanicPersonalInfoProvider.notifier).updateOwnsVehicle(false);

      // Select Aadhaar only
      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'aadhar',
            file: aadharFile,
            originalName: 'aadhar_alone.pdf',
            sizeBytes: 15 * 1024,
          );

      final uploadNotifier = container.read(mechanicDocumentUploadProvider.notifier);
      final response = await uploadNotifier.uploadSelectedDocuments();

      expect(response.success, isTrue);
      expect(response.data.length, 1);
      expect(response.data[0].documentType, 'aadhar');

      expect(capturedFormData, isNotNull);
      final keys = capturedFormData!.files.map((f) => f.key).toList();
      expect(keys, contains('documents[aadhar]'));
      expect(keys.contains('documents[license]'), isFalse);
    });

    test('When owns_vehicle = false but Driving License is selected, it is included in request', () async {
      final aadharFile = File('${tempDir.path}/aadhar_opt.pdf')
        ..writeAsBytesSync(List.filled(15 * 1024, 0x25));
      final licenseFile = File('${tempDir.path}/license_opt.jpg')
        ..writeAsBytesSync(List.filled(20 * 1024, 0xFF));

      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      FormData? capturedFormData;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (options.data is FormData) {
              capturedFormData = options.data as FormData;
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Documents uploaded successfully",
                  "data": [
                    {"id": 1, "document_type": "aadhar", "title": "Aadhaar Card", "status": "UPLOADED"},
                    {"id": 2, "document_type": "license", "title": "Driving License", "status": "UPLOADED"}
                  ]
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      // Set ownsVehicle to false
      container.read(mechanicPersonalInfoProvider.notifier).updateOwnsVehicle(false);

      // Select both
      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'aadhar',
            file: aadharFile,
            originalName: 'aadhar_opt.pdf',
            sizeBytes: 15 * 1024,
          );
      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'license',
            file: licenseFile,
            originalName: 'license_opt.jpg',
            sizeBytes: 20 * 1024,
          );

      final uploadNotifier = container.read(mechanicDocumentUploadProvider.notifier);
      final response = await uploadNotifier.uploadSelectedDocuments();

      expect(response.success, isTrue);
      expect(capturedFormData, isNotNull);
      final keys = capturedFormData!.files.map((f) => f.key).toList();
      expect(keys, contains('documents[aadhar]'));
      expect(keys, contains('documents[license]'));
    });
  });

  group('3. Mechanic Documents API Multipart Request & Submission Tests', () {
    test('uploadMechanicDocuments dispatches POST /onboarding/documents with all 5 multipart keys when selected', () async {
      final aadharFile = File('${tempDir.path}/aadhar.pdf')
        ..writeAsBytesSync(List.filled(30 * 1024, 0x25));
      final licenseFile = File('${tempDir.path}/license.jpg')
        ..writeAsBytesSync(List.filled(40 * 1024, 0xFF));
      final experienceFile = File('${tempDir.path}/experience.png')
        ..writeAsBytesSync(List.filled(20 * 1024, 0x89));
      final technicalFile = File('${tempDir.path}/technical.pdf')
        ..writeAsBytesSync(List.filled(25 * 1024, 0x25));
      final workshopFile = File('${tempDir.path}/workshop_proof.jpg')
        ..writeAsBytesSync(List.filled(35 * 1024, 0xFF));

      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      FormData? capturedFormData;
      String? capturedPath;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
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
                  "message": "Documents uploaded successfully",
                  "data": [
                    {"id": 201, "document_type": "aadhar", "title": "Aadhaar Card", "status": "UPLOADED"},
                    {"id": 202, "document_type": "license", "title": "Driving License", "status": "UPLOADED"},
                    {"id": 203, "document_type": "experience", "title": "Experience Certificate", "status": "UPLOADED"},
                    {"id": 204, "document_type": "technical", "title": "Technical Diploma / Certificate", "status": "UPLOADED"},
                    {"id": 205, "document_type": "workshop_proof", "title": "Workshop ID / Proof", "status": "UPLOADED"}
                  ]
                },
              ),
            );
          },
        ),
      );

      final repository = MechanicRepositoryImpl(dio: dio);

      final filesToUpload = {
        'aadhar': aadharFile,
        'license': licenseFile,
        'experience': experienceFile,
        'technical': technicalFile,
        'workshop_proof': workshopFile,
      };

      final response = await repository.uploadMechanicDocuments(filesToUpload);

      expect(response.success, isTrue);
      expect(response.message, 'Documents uploaded successfully');
      expect(response.data.length, 5);
      expect(capturedPath, ApiEndpoints.uploadDocuments);
      expect(capturedFormData, isNotNull);

      final fileKeys = capturedFormData!.files.map((e) => e.key).toList();
      expect(fileKeys, contains('documents[aadhar]'));
      expect(fileKeys, contains('documents[license]'));
      expect(fileKeys, contains('documents[experience]'));
      expect(fileKeys, contains('documents[technical]'));
      expect(fileKeys, contains('documents[workshop_proof]'));
    });

    test('uploadSelectedDocuments prevents concurrent duplicate submissions', () async {
      final aadharFile = File('${tempDir.path}/aadhar_dup.pdf')
        ..writeAsBytesSync(List.filled(20 * 1024, 0x25));
      final licenseFile = File('${tempDir.path}/license_dup.jpg')
        ..writeAsBytesSync(List.filled(20 * 1024, 0xFF));

      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            await Future.delayed(const Duration(milliseconds: 100));
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "message": "Documents uploaded successfully",
                  "data": [
                    {"id": 1, "document_type": "aadhar", "title": "Aadhaar Card", "status": "UPLOADED"},
                    {"id": 2, "document_type": "license", "title": "Driving License", "status": "UPLOADED"}
                  ]
                },
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          mechanicRepositoryProvider.overrideWithValue(MechanicRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'aadhar',
            file: aadharFile,
            originalName: 'aadhar_dup.pdf',
            sizeBytes: 20 * 1024,
          );
      container.read(mechanicDocumentsProvider.notifier).selectDocumentFile(
            docId: 'license',
            file: licenseFile,
            originalName: 'license_dup.jpg',
            sizeBytes: 20 * 1024,
          );

      final notifier = container.read(mechanicDocumentUploadProvider.notifier);

      // First call starts upload
      final future1 = notifier.uploadSelectedDocuments();
      expect(container.read(mechanicDocumentUploadProvider).isLoading, isTrue);

      // Second concurrent call is blocked
      final future2 = notifier.uploadSelectedDocuments();
      final res2 = await future2;
      expect(res2.success, isFalse);
      expect(res2.message, contains('already in progress'));

      final res1 = await future1;
      expect(res1.success, isTrue);
    });
  });

  group('4. MechanicUploadDocumentsScreen Widget Integration Tests', () {
    testWidgets('Renders exactly 5 document cards, conditional required badge, and specs box', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Set ownsVehicle to true: Driving License must show required '*'
      container.read(mechanicPersonalInfoProvider.notifier).updateOwnsVehicle(true);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MechanicUploadDocumentsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top title and Stepper label
      expect(find.text('Upload Documents'), findsNWidgets(2));
      expect(
        find.text('Verify your identity and skills to receive service requests'),
        findsOneWidget,
      );

      // Check all 5 document cards
      expect(find.text('Aadhaar Card *', findRichText: true), findsOneWidget);
      expect(find.text('Driving License *', findRichText: true), findsOneWidget);
      expect(find.text('Experience Certificate (Optional)', findRichText: true), findsOneWidget);
      expect(find.text('Technical Diploma / Certificate (Optional)', findRichText: true), findsOneWidget);
      expect(find.text('Workshop ID / Proof (Optional)', findRichText: true), findsOneWidget);

      // Check Specification box
      expect(find.text('Maximum file size : 5 MB per document'), findsOneWidget);
      expect(find.text('JPG, JPEG, PNG, PDF Supported'), findsOneWidget);

      // Bottom buttons
      expect(find.text('BACK'), findsOneWidget);
      expect(find.text('CONTINUE →'), findsOneWidget);
    });

    testWidgets('When ownsVehicle is false, Driving License renders as (Optional)', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Set ownsVehicle to false
      container.read(mechanicPersonalInfoProvider.notifier).updateOwnsVehicle(false);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MechanicUploadDocumentsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Aadhaar is still mandatory
      expect(find.text('Aadhaar Card *', findRichText: true), findsOneWidget);
      // Driving License is now optional
      expect(find.text('Driving License (Optional)', findRichText: true), findsOneWidget);
    });
  });
}
