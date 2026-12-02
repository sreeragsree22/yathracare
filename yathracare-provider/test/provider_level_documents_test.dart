import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Provider-Level Aadhaar & Driving License Documents Checklist', () {
    const seventeenServices = [
      'workshop',
      'fuel_station',
      'taxi_service',
      'doorstep_service',
      'towing_service',
      'service_station',
      'ev_charging',
      'used_cars',
      'car_wash',
      'flatbed_towing',
      'detailing',
      'tyre_repair',
      'accessories',
      'scrap_dealer',
      'insurance_agent',
      'pollution_check',
      'security_parking',
    ];

    test('All 17 services return strictly Aadhaar Card (required) & Driving License (optional) for owner docs', () {
      final container = ProviderContainer();
      final notifier = container.read(perServiceDocumentsProvider.notifier);

      for (final serviceId in seventeenServices) {
        final ownerDocs = notifier.getDocuments(serviceId, serviceId, branchId: null);

        expect(ownerDocs.length, 2, reason: 'Service $serviceId should only have 2 owner docs');

        final aadhar = ownerDocs.firstWhere((d) => d.id == 'aadhar');
        expect(aadhar.title, 'Aadhaar Card');
        expect(aadhar.isRequired, true, reason: 'Aadhaar must be required for $serviceId');
        expect(aadhar.branchId, isNull);

        final license = ownerDocs.firstWhere((d) => d.id == 'license');
        expect(license.title, 'Driving License');
        expect(license.isRequired, false, reason: 'Driving License must be optional for $serviceId');
        expect(license.branchId, isNull);

        // Verify other old docs are NOT in the owner checklist
        expect(ownerDocs.any((d) => d.id == 'experience'), isFalse);
        expect(ownerDocs.any((d) => d.id == 'technical'), isFalse);
        expect(ownerDocs.any((d) => d.id == 'workshop_proof'), isFalse);
      }
    });

    test('Driver and Mechanic categories preserve their specific checklist', () {
      final container = ProviderContainer();
      final notifier = container.read(perServiceDocumentsProvider.notifier);

      final driverDocs = notifier.getDocuments('driver', 'Driver', branchId: null);
      expect(driverDocs.length, greaterThanOrEqualTo(2));
      expect(driverDocs.any((d) => d.id == 'aadhar'), isTrue);
      expect(driverDocs.any((d) => d.id == 'license'), isTrue);

      final mechanicDocs = notifier.getDocuments('mechanic', 'Mechanic', branchId: null);
      expect(mechanicDocs.length, greaterThanOrEqualTo(2));
      expect(mechanicDocs.any((d) => d.id == 'aadhar'), isTrue);
    });
  });

  group('Owner Document Synchronization Across Services', () {
    test('Selecting an owner document syncs across all service categories', () {
      final container = ProviderContainer();
      container.read(selectedBusinessTypesProvider.notifier).state = {'workshop', 'accessories'};
      final notifier = container.read(perServiceDocumentsProvider.notifier);

      // Initialize documents for two services
      notifier.getDocuments('workshop', 'Workshop', branchId: null);
      notifier.getDocuments('accessories', 'Accessories', branchId: null);

      // Select Aadhaar file for 'workshop'
      final dummyFile = File('dummy_aadhaar.pdf');
      notifier.selectDocumentFile(
        catId: 'workshop',
        docId: 'aadhar',
        file: dummyFile,
        originalFileName: 'my_aadhaar.pdf',
        fileSizeBytes: 1024,
        branchId: null,
      );

      final state = container.read(perServiceDocumentsProvider);
      final workshopDocs = state['workshop'] ?? [];
      final accessoriesDocs = state['accessories'] ?? [];

      final workshopAadhar = workshopDocs.firstWhere((d) => d.id == 'aadhar');
      final accessoriesAadhar = accessoriesDocs.firstWhere((d) => d.id == 'aadhar');

      expect(workshopAadhar.fileName, 'my_aadhaar.pdf');
      expect(accessoriesAadhar.fileName, 'my_aadhaar.pdf');
      expect(workshopAadhar.uploadStatus, DocumentUploadStatus.selected);
      expect(accessoriesAadhar.uploadStatus, DocumentUploadStatus.selected);
    });
  });

  group('OnboardingDocumentModel Model Serialization', () {
    test('Parses file_url from json and includes file_url in toJson', () {
      final json = {
        'id': 101,
        'branch_id': null,
        'title': 'Aadhaar Card',
        'document_type': 'aadhar',
        'file_path': 'documents/aadhar_101.jpg',
        'file_url': 'https://storage.yathracare.com/documents/aadhar_101.jpg',
        'status': 'VERIFIED',
      };

      final model = OnboardingDocumentModel.fromJson(json);
      expect(model.id, 101);
      expect(model.branchId, isNull);
      expect(model.title, 'Aadhaar Card');
      expect(model.filePath, 'documents/aadhar_101.jpg');
      expect(model.fileUrl, 'https://storage.yathracare.com/documents/aadhar_101.jpg');
      expect(model.status, 'VERIFIED');

      final serialized = model.toJson();
      expect(serialized['file_url'], 'https://storage.yathracare.com/documents/aadhar_101.jpg');
      expect(serialized['branch_id'], isNull);
    });
  });

  group('Review & Profile Document Grouping Verification', () {
    test('Owner documents (branch_id: null) and Branch documents (branch_id != null) are strictly separated', () {
      final serverDocs = [
        const OnboardingDocumentModel(
          id: 1,
          branchId: null,
          title: 'Aadhaar Card',
          documentType: 'aadhar',
          filePath: 'documents/aadhar.pdf',
          fileUrl: 'https://example.com/aadhar.pdf',
          status: 'VERIFIED',
        ),
        const OnboardingDocumentModel(
          id: 2,
          branchId: 'branch_1',
          title: 'Trade License',
          documentType: 'branch_trade_license',
          filePath: 'documents/trade.pdf',
          fileUrl: 'https://example.com/trade.pdf',
          status: 'PENDING',
        ),
        const OnboardingDocumentModel(
          id: 3,
          branchId: 'branch_2',
          title: 'Pollution Clearance',
          documentType: 'branch_pollution',
          filePath: 'documents/poll.pdf',
          fileUrl: 'https://example.com/poll.pdf',
          status: 'VERIFIED',
        ),
      ];

      final ownerDocs = serverDocs.where((d) => d.branchId == null).toList();
      final branchDocs = serverDocs.where((d) => d.branchId != null).toList();

      expect(ownerDocs.length, 1);
      expect(ownerDocs.first.title, 'Aadhaar Card');

      expect(branchDocs.length, 2);
      expect(branchDocs.any((d) => d.title == 'Aadhaar Card'), isFalse,
          reason: 'Aadhaar Card must never be duplicated under branches');

      // Group branch docs by branchId
      final branch1Docs = branchDocs.where((d) => d.branchId == 'branch_1').toList();
      final branch2Docs = branchDocs.where((d) => d.branchId == 'branch_2').toList();

      expect(branch1Docs.length, 1);
      expect(branch1Docs.first.title, 'Trade License');

      expect(branch2Docs.length, 1);
      expect(branch2Docs.first.title, 'Pollution Clearance');
    });
  });
}
