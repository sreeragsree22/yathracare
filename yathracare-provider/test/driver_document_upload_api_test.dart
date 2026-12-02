import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/core/utils/document_file_helper.dart';
import 'package:yathracare_provider/features/driver/data/driver_repository.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_personal_info_screen.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_upload_documents_screen.dart';
import 'package:yathracare_provider/features/driver/providers/driver_providers.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_personal_info_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/business_type_screen.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('driver_docs_test_');
  });

  tearDownAll(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('1. Driver & Mechanic Back Navigation to Business Type Page Tests', () {
    testWidgets('Clicking BACK from Driver Personal Info screen shows Business Type screen', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.businessType,
            onGenerateRoute: AppRouter.generateRoute,
            routes: {
              AppRouter.businessType: (_) => const BusinessTypeScreen(),
              AppRouter.driverPersonalInfo: (_) => const DriverPersonalInfoScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to driverPersonalInfo
      AppRouter.navigatorKey.currentState!.pushNamed(AppRouter.driverPersonalInfo);
      await tester.pumpAndSettle();

      expect(find.byType(DriverPersonalInfoScreen), findsOneWidget);

      // Tap BACK button in bottom navigation row
      final backBtn = find.text('BACK');
      expect(backBtn, findsOneWidget);
      await tester.ensureVisible(backBtn);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Expect BusinessTypeScreen to be shown
      expect(find.byType(BusinessTypeScreen), findsOneWidget);
    });

    testWidgets('Clicking BACK from Mechanic Personal Info screen shows Business Type screen', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.businessType,
            onGenerateRoute: AppRouter.generateRoute,
            routes: {
              AppRouter.businessType: (_) => const BusinessTypeScreen(),
              AppRouter.mechanicPersonalInfo: (_) => const MechanicPersonalInfoScreen(),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to mechanicPersonalInfo
      AppRouter.navigatorKey.currentState!.pushNamed(AppRouter.mechanicPersonalInfo);
      await tester.pumpAndSettle();

      expect(find.byType(MechanicPersonalInfoScreen), findsOneWidget);

      // Tap BACK button in bottom navigation row
      final backBtn = find.text('BACK');
      expect(backBtn, findsOneWidget);
      await tester.ensureVisible(backBtn);
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      // Expect BusinessTypeScreen to be shown
      expect(find.byType(BusinessTypeScreen), findsOneWidget);
    });
  });

  group('2. Driver Document UI Fields & Specification Tests', () {
    test('Initial driver documents has exactly the 4 required fields and NO workshop_proof', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final docs = container.read(driverDocumentsProvider).documents;

      expect(docs.length, 4, reason: 'Must contain exactly 4 documents');
      expect(docs.map((d) => d.id).toList(), ['aadhar', 'license', 'experience', 'technical']);

      // Ensure workshop_proof is NOT present anywhere
      expect(docs.any((d) => d.id == 'workshop_proof'), isFalse);
      expect(docs.any((d) => d.title.toLowerCase().contains('workshop')), isFalse);

      // Verify required vs optional flags
      final aadhar = docs.firstWhere((d) => d.id == 'aadhar');
      expect(aadhar.isRequired, isTrue);

      final license = docs.firstWhere((d) => d.id == 'license');
      expect(license.isRequired, isTrue);

      final experience = docs.firstWhere((d) => d.id == 'experience');
      expect(experience.isRequired, isFalse);

      final technical = docs.firstWhere((d) => d.id == 'technical');
      expect(technical.isRequired, isFalse);
    });

    test('File format and size validation: accepts <= 5MB PDF, JPG, PNG', () async {
      final samplePdf = File('${tempDir.path}/license.pdf')
        ..writeAsBytesSync(List.filled(200 * 1024, 0x25)); // 200 KB

      final processedPdf = await DocumentFileHelper.validateAndProcessFile(samplePdf, 'license.pdf');
      expect(processedPdf.extension, 'pdf');
      expect(processedPdf.finalSizeBytes, 200 * 1024);

      final sampleJpg = File('${tempDir.path}/aadhar.jpg')
        ..writeAsBytesSync(List.filled(500 * 1024, 0xFF)); // 500 KB

      final processedJpg = await DocumentFileHelper.validateAndProcessFile(sampleJpg, 'aadhar.jpg');
      expect(processedJpg.extension, 'jpg');
      expect(processedJpg.finalSizeBytes, 500 * 1024);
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

  group('3. Driver Documents API Multipart Request & Submission Tests', () {
    test('uploadDriverDocuments dispatches POST /onboarding/documents with exact multipart keys', () async {
      final aadharFile = File('${tempDir.path}/aadhar.pdf')
        ..writeAsBytesSync(List.filled(50 * 1024, 0x25));
      final licenseFile = File('${tempDir.path}/driving_license.jpg')
        ..writeAsBytesSync(List.filled(60 * 1024, 0xFF));
      final experienceFile = File('${tempDir.path}/experience.png')
        ..writeAsBytesSync(List.filled(30 * 1024, 0x89));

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
                    {
                      "id": 101,
                      "document_type": "aadhar",
                      "title": "Aadhaar Card",
                      "status": "UPLOADED"
                    },
                    {
                      "id": 102,
                      "document_type": "license",
                      "title": "Driving License",
                      "status": "UPLOADED"
                    },
                    {
                      "id": 103,
                      "document_type": "experience",
                      "title": "Experience Certificate",
                      "status": "UPLOADED"
                    }
                  ]
                },
              ),
            );
          },
        ),
      );

      final repository = DriverRepositoryImpl(dio: dio);

      final filesToUpload = {
        'aadhar': aadharFile,
        'license': licenseFile,
        'experience': experienceFile,
      };

      final response = await repository.uploadDriverDocuments(filesToUpload);

      expect(response.success, isTrue);
      expect(response.message, 'Documents uploaded successfully');
      expect(response.data.length, 3);
      expect(response.data[0].id, 101);
      expect(response.data[0].documentType, 'aadhar');
      expect(response.data[0].status, 'UPLOADED');

      expect(capturedPath, ApiEndpoints.uploadDocuments);
      expect(capturedFormData, isNotNull);

      final fileKeys = capturedFormData!.files.map((e) => e.key).toList();
      expect(fileKeys, contains('documents[aadhar]'));
      expect(fileKeys, contains('documents[license]'));
      expect(fileKeys, contains('documents[experience]'));
      // Optional technical document was not selected and must not be present
      expect(fileKeys.contains('documents[technical]'), isFalse);
    });

    test('uploadSelectedDocuments validates mandatory documents and prevents submission if missing', () async {
      final dio = Dio();
      final container = ProviderContainer(
        overrides: [
          driverRepositoryProvider.overrideWithValue(DriverRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      final uploadNotifier = container.read(driverDocumentUploadProvider.notifier);

      // Initially no documents selected
      final response = await uploadNotifier.uploadSelectedDocuments();
      expect(response.success, isFalse);
      expect(response.message, contains('Aadhaar Card and Driving License'));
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
            // Delay to keep upload in progress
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
          driverRepositoryProvider.overrideWithValue(DriverRepositoryImpl(dio: dio)),
        ],
      );
      addTearDown(container.dispose);

      // Select mandatory docs
      container.read(driverDocumentsProvider.notifier).selectDocumentFile(
            docId: 'aadhar',
            file: aadharFile,
            originalName: 'aadhar.pdf',
            sizeBytes: 20 * 1024,
          );
      container.read(driverDocumentsProvider.notifier).selectDocumentFile(
            docId: 'license',
            file: licenseFile,
            originalName: 'license.jpg',
            sizeBytes: 20 * 1024,
          );

      final uploadNotifier = container.read(driverDocumentUploadProvider.notifier);

      // First submission starts
      final future1 = uploadNotifier.uploadSelectedDocuments();
      expect(container.read(driverDocumentUploadProvider).isLoading, isTrue);

      // Second submission while first is in progress
      final future2 = uploadNotifier.uploadSelectedDocuments();
      final response2 = await future2;
      expect(response2.success, isFalse);
      expect(response2.message, contains('already in progress'));

      // Wait for first to complete
      final response1 = await future1;
      expect(response1.success, isTrue);
      expect(container.read(driverDocumentUploadProvider).isLoading, isFalse);

      // Ensure documents are marked uploaded in driverDocumentsProvider
      final updatedDocs = container.read(driverDocumentsProvider).documents;
      expect(updatedDocs.firstWhere((d) => d.id == 'aadhar').isUploaded, isTrue);
      expect(updatedDocs.firstWhere((d) => d.id == 'license').isUploaded, isTrue);
    });
  });

  group('4. DriverUploadDocumentsScreen Widget Integration Tests', () {
    testWidgets('Renders exactly 4 document cards with title, required badge, and specification box', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DriverUploadDocumentsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Upload Documents'), findsAtLeastNWidgets(1));
      expect(find.text('Aadhaar Card *', findRichText: true), findsOneWidget);
      expect(find.text('Driving License *', findRichText: true), findsOneWidget);
      expect(find.text('Experience Certificate (Optional)', findRichText: true), findsOneWidget);
      expect(find.text('Technical Certificate (Optional)', findRichText: true), findsOneWidget);

      // Ensure NO workshop proof is in widget tree
      expect(find.text('Workshop Association Proof'), findsNothing);

      // Bottom buttons
      expect(find.text('BACK'), findsOneWidget);
      expect(find.text('CONTINUE →'), findsOneWidget);
    });
  });
}
