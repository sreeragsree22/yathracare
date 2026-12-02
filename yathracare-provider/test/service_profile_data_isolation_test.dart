import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const primaryBranch = BranchModel(
    id: 'branch_1',
    name: 'Main Kochi Branch',
    address: '123 MG Road, Kochi',
    isPrimary: true,
    enabledServiceCategoryIds: {
      ServiceIdentifiers.serviceStation,
      ServiceIdentifiers.workshop,
    },
  );

  final mockServerDocs = [
    const OnboardingDocumentModel(
      id: 1,
      branchId: null,
      title: 'Aadhaar Card',
      documentType: 'aadhar',
      filePath: 'documents/aadhar.pdf',
      fileUrl: 'https://relaxplzz.com/yatracare/storage/documents/aadhar.pdf',
      status: 'VERIFIED',
    ),
    const OnboardingDocumentModel(
      id: 2,
      branchId: null,
      title: 'Driving License',
      documentType: 'driving_license',
      filePath: 'documents/license.pdf',
      fileUrl: 'https://relaxplzz.com/yatracare/storage/documents/license.pdf',
      status: 'VERIFIED',
    ),
    // Unrelated driver/mechanic documents in provider account
    const OnboardingDocumentModel(
      id: 3,
      branchId: null,
      title: 'Experience Certificate',
      documentType: 'experience_certificate',
      filePath: 'documents/exp.pdf',
      fileUrl: 'https://relaxplzz.com/yatracare/storage/documents/exp.pdf',
      status: 'VERIFIED',
    ),
    const OnboardingDocumentModel(
      id: 4,
      branchId: null,
      title: 'Technical Certificate',
      documentType: 'technical_certificate',
      filePath: 'documents/tech.pdf',
      fileUrl: 'https://relaxplzz.com/yatracare/storage/documents/tech.pdf',
      status: 'VERIFIED',
    ),
    const OnboardingDocumentModel(
      id: 5,
      branchId: null,
      title: 'Workshop Association Proof',
      documentType: 'workshop_proof',
      filePath: 'documents/workshop_proof.pdf',
      fileUrl: 'https://relaxplzz.com/yatracare/storage/documents/workshop_proof.pdf',
      status: 'VERIFIED',
    ),
  ];

  final mockServerPhotos = {
    'work_photos': {
      'branch_1:service_station': [
        'https://relaxplzz.com/yatracare/storage/provider_photos/work/station_work_1.jpg',
        'https://relaxplzz.com/yatracare/storage/provider_photos/work/station_work_2.jpg',
      ],
      // Unrelated service photos on same branch
      'branch_1:towing': [
        'https://relaxplzz.com/yatracare/storage/provider_photos/work/towing_work_1.jpg',
      ],
    },
    // Duplicate entries often returned by backend under all_work_photos
    'all_work_photos': {
      'branch_1:service_station': [
        'https://relaxplzz.com/yatracare/storage/provider_photos/work/station_work_1.jpg',
        'https://relaxplzz.com/yatracare/storage/provider_photos/work/station_work_2.jpg',
      ],
    },
  };

  group('Service Profile Data Isolation Tests', () {
    testWidgets('1. Document Verification strictly displays only Aadhaar & License for Service Station, excluding driver/mechanic certs', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.serviceStation},
          ),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: const [ServiceIdentifiers.serviceStation],
                  branches: const [primaryBranch],
                  documents: mockServerDocs,
                  rawPhotos: mockServerPhotos,
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([primaryBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              showSubmitForApproval: false,
              initialServiceCategory: ServiceIdentifiers.serviceStation,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Must display Service Station Document Verification card
      expect(find.textContaining('Document Verification'), findsWidgets);

      // Must display ONLY Aadhaar Card & Driving License
      expect(find.text('Aadhaar Card'), findsOneWidget);
      expect(find.text('Driving License'), findsOneWidget);

      // Must NOT display Driver/Mechanic certificates
      expect(find.text('Experience Certificate'), findsNothing);
      expect(find.text('Technical Certificate'), findsNothing);
      expect(find.text('Workshop Association Proof'), findsNothing);
    });

    testWidgets('2. Payment Methods row is NOT displayed for Service Station even if present in fallback/model', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.serviceStation},
          ),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              const OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: [ServiceIdentifiers.serviceStation],
                  branches: [primaryBranch],
                  businessDetails: {
                    'branch_1:service_station': OnboardingBusinessDetailModel(
                      key: 'branch_1:service_station',
                      branchId: 'branch_1',
                      categoryId: ServiceIdentifiers.serviceStation,
                      businessName: 'Express Service Station',
                      ownerName: 'John Doe',
                      contactNumber: '9876543210',
                      whatsappNumber: '9876543210',
                      email: 'john@example.com',
                      workingDays: 'Mon-Sat',
                      workingHours: '09:00 AM - 08:00 PM',
                      serviceData: {
                        'business_name': 'Express Service Station',
                        'owner_name': 'John Doe',
                        'working_days': 'Mon-Sat',
                        'working_hours': '09:00 AM - 08:00 PM',
                        // Injected payment methods from backend
                        'payment_methods': ['Cash', 'UPI', 'Cards'],
                      },
                    ),
                  },
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([primaryBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              showSubmitForApproval: false,
              initialServiceCategory: ServiceIdentifiers.serviceStation,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Service Station details are visible
      expect(find.text('Express Service Station'), findsWidgets);

      // Payment Methods row must NOT be rendered because Service Station does not support payment methods
      expect(find.text('Payment Methods'), findsNothing);
      expect(find.text('Cash, UPI, Cards'), findsNothing);
    });

    testWidgets('3. Uploaded photos are strictly scoped to Service Station and deduplicated to exactly two photos', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.serviceStation},
          ),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: const [ServiceIdentifiers.serviceStation],
                  branches: const [primaryBranch],
                  rawPhotos: mockServerPhotos,
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([primaryBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              showSubmitForApproval: false,
              initialServiceCategory: ServiceIdentifiers.serviceStation,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Uploaded photos header is present
      expect(find.text('Uploaded photos'), findsOneWidget);

      // Finds the 2 photos inside the photo list
      // In the widget tree, photos are wrapped in GestureDetector with _showPhotoPreviewDialog
      final photoItems = find.byWidgetPredicate(
        (widget) => widget is ClipRRect && widget.child is SizedBox && (widget.child as SizedBox).width == 76,
      );

      // Exactly two uploaded photos must be displayed (no towing photo, no duplicates from all_work_photos)
      expect(photoItems, findsNWidgets(2));
    });

    testWidgets('4. Switching between Workshop and Service Station preserves strict data isolation', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.serviceStation, ServiceIdentifiers.workshop},
          ),
          onboardingCompleteDetailsProvider.overrideWith(
            (ref) => Future.value(
              OnboardingCompleteDetailsResponse(
                success: true,
                message: 'OK',
                data: OnboardingCompleteData(
                  businessTypes: const [
                    ServiceIdentifiers.serviceStation,
                    ServiceIdentifiers.workshop,
                  ],
                  branches: const [primaryBranch],
                  businessDetails: {
                    'branch_1:service_station': const OnboardingBusinessDetailModel(
                      key: 'branch_1:service_station',
                      branchId: 'branch_1',
                      categoryId: ServiceIdentifiers.serviceStation,
                      businessName: 'Express Service Station',
                      ownerName: 'John Doe',
                      contactNumber: '9876543210',
                      whatsappNumber: '9876543210',
                      email: 'john@example.com',
                      workingDays: 'Mon-Sat',
                      workingHours: '09:00 AM - 08:00 PM',
                      serviceData: {
                        'business_name': 'Express Service Station',
                        'working_days': 'Mon-Sat',
                      },
                    ),
                    'branch_1:workshop': const OnboardingBusinessDetailModel(
                      key: 'branch_1:workshop',
                      branchId: 'branch_1',
                      categoryId: ServiceIdentifiers.workshop,
                      businessName: 'Super Fix Workshop',
                      ownerName: 'John Doe',
                      contactNumber: '9876543210',
                      whatsappNumber: '9876543210',
                      email: 'john@example.com',
                      workingDays: 'Mon-Sun',
                      workingHours: '09:00 AM - 08:00 PM',
                      serviceData: {
                        'business_name': 'Super Fix Workshop',
                        'working_days': 'Mon-Sun',
                        'payment_methods': ['Cash', 'UPI'],
                      },
                    ),
                  },
                  documents: mockServerDocs,
                  rawPhotos: mockServerPhotos,
                ),
              ),
            ),
          ),
        ],
      );

      container.read(branchesProvider.notifier).setBranches([primaryBranch]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              showSubmitForApproval: false,
              initialServiceCategory: ServiceIdentifiers.serviceStation,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // On Service Station:
      expect(find.text('Express Service Station'), findsWidgets);
      expect(find.text('Payment Methods'), findsNothing);
      expect(find.text('Aadhaar Card'), findsOneWidget);
      expect(find.text('Driving License'), findsOneWidget);
      expect(find.text('Technical Certificate'), findsNothing);

      // Switch to Workshop tab
      await tester.tap(find.text('Workshop').first);
      await tester.pumpAndSettle();

      // On Workshop:
      expect(find.text('Super Fix Workshop'), findsWidgets);
      // Workshop supports Payment Methods, so Payment Methods row IS displayed
      expect(find.text('Payment Methods'), findsOneWidget);
      expect(find.text('Cash, UPI'), findsOneWidget);
      // Workshop is a business service: also only Aadhaar & License, no technical certificate
      expect(find.text('Aadhaar Card'), findsOneWidget);
      expect(find.text('Driving License'), findsOneWidget);
      expect(find.text('Technical Certificate'), findsNothing);

      // Switch back to Service Station tab
      await tester.tap(find.text('Service Station').first);
      await tester.pumpAndSettle();

      // Payment Methods row disappears again
      expect(find.text('Express Service Station'), findsWidgets);
      expect(find.text('Payment Methods'), findsNothing);
    });
  });
}
