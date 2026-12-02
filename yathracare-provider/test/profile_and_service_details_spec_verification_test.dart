import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/data/service_details_repository.dart';

void main() {
  group('ProviderProfileScreen Multi-Branch Services, Photos & Technical Staff Count Tests', () {
    testWidgets('Renders Services & Photos (Card A) and Technical Staff Count (Card B) matching mockups', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final branches = [
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          isPrimary: true,
          enabledServiceCategoryIds: {'vehicle_care'},
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Branch 2',
          isPrimary: false,
          enabledServiceCategoryIds: {'vehicle_care'},
        ),
      ];

      const providerInfo = OnboardingProviderModel(
        id: 32,
        businessName: 'ABC Motors tty',
        ownerName: 'John Davis',
        email: 'john@example.com',
        status: 'UNDER_REVIEW',
        workingDays: 'Mon-Sat',
        workingHours: '09:00 AM - 08:00 PM',
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
      );

      final container = ProviderContainer(
        overrides: [
          onboardingCompleteDetailsProvider.overrideWith((ref) async {
            return OnboardingCompleteDetailsResponse(
              success: true,
              message: 'Onboarding details retrieved successfully',
              data: OnboardingCompleteData(
                provider: providerInfo,
                businessTypes: const ['vehicle_care'],
                branches: branches,
                services: const [
                  {'branch_id': 'branch_1', 'category_id': 'vehicle_care', 'title': 'Full Body Wash'},
                  {'branch_id': 'branch_1', 'category_id': 'vehicle_care', 'title': 'Oil Change'},
                  {'branch_id': 'branch_1', 'category_id': 'vehicle_care', 'title': 'Ceramic Coating'},
                  {'branch_id': 'branch_1', 'category_id': 'vehicle_care', 'title': 'Paint Protection'},
                  {'branch_id': 'branch_2', 'category_id': 'vehicle_care', 'title': 'Full Body Wash'},
                  {'branch_id': 'branch_2', 'category_id': 'vehicle_care', 'title': 'Oil Change'},
                ],
                rawPhotos: const {
                  'main_photos': {
                    'branch_1:vehicle_care': 'https://example.com/b1_photo.jpg',
                    'branch_2:vehicle_care': 'https://example.com/b2_photo.jpg',
                  },
                  'work_photos': {
                    'branch_1:vehicle_care': [
                      'https://example.com/b1_work1.jpg',
                      'https://example.com/b1_work2.jpg',
                    ],
                    'branch_2:vehicle_care': [
                      'https://example.com/b2_work1.jpg',
                    ],
                  },
                },
                staffAvailability: const {
                  'vehicle_care': OnboardingStaffAvailabilityModel(
                    categoryId: 'vehicle_care',
                    categoryTitle: 'Vehicle Care',
                    primaryRole: 'Wash & Detailing Operators',
                    secondaryRole: 'Cleaning Specialists',
                    primaryCount: 2,
                    secondaryCount: 1,
                    is24x7Available: true,
                    branchStaffAllocation: {
                      'branch_1': 2,
                      'branch_2': 2,
                    },
                  ),
                },
              ),
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderProfileScreen(
              initialServiceCategory: 'vehicle_care',
              showSubmitForApproval: true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Card A: Services & Photos Header
      expect(find.text('Services & Photos'), findsOneWidget);

      // Verify Branch 1: Title is business name 'ABC Motors tty' and badge 'Branch 1'
      expect(find.text('ABC Motors tty'), findsWidgets);
      expect(find.text('Branch 1'), findsWidgets);

      // Verify Branch 2: Title is 'Branch 2' and badge 'Branch 2'
      expect(find.text('Branch 2'), findsWidgets);

      // Verify Services Offered
      expect(find.text('Services offered'), findsWidgets);
      expect(find.text('Full Body Wash'), findsWidgets);
      expect(find.text('Oil Change'), findsWidgets);
      expect(find.text('Ceramic Coating'), findsOneWidget);
      expect(find.text('Paint Protection'), findsOneWidget);

      // Verify Card B: Technical Staff Count Header
      expect(find.text('Technical Staff Count'), findsOneWidget);

      // Verify Vehicle Care staff roles match Mockup B
      expect(find.text('Wash & Detailing Operators'), findsWidgets);
      expect(find.text('Cleaning Specialists'), findsWidgets);
      expect(find.text('Not yet available per branch'), findsWidgets);

      // Verify Total allocated count
      expect(find.text('Total allocated'), findsWidgets);
      expect(find.text('2'), findsWidgets);
      expect(find.text('staff'), findsWidgets);

      // Verify 24/7 availability text
      expect(find.textContaining('24/7 availability:'), findsOneWidget);

      // Verify Captions
      expect(
        find.text("Illustrative layout only. The actual services and photos should come from each branch's API data."),
        findsOneWidget,
      );
      expect(
        find.text('Illustrative layout only. The role-wise values require branch-level allocation data.'),
        findsOneWidget,
      );
    });
  });

  group('Service-Specific Field Scoping Unit Tests', () {
    final repo = ApiServiceDetailsRepository();

    test('Parking service does not display tyre brands or delivery availability', () async {
      const parkingDetails = ServiceBusinessDetailsModel(
        categoryTitle: 'Parking',
        categoryId: 'parking',
        businessName: 'City Parking Hub',
        about: 'Secure multi-level parking',
        totalSlots: 150,
        deliveryAvailable: false,
        supportedTyreBrands: [],
      );

      final details = await repo.getServiceDetails(
        serviceId: 'srv_parking',
        categoryId: 'parking',
        branchId: 'branch_1',
        onboardingDetails: parkingDetails,
      );

      // Parking only displays total parking slots and supported vehicles
      expect(details.categorySpecificFields['total_parking_slots'], 150);
      expect(details.categorySpecificFields.containsKey('supported_tyre_brands'), isFalse);
      expect(details.categorySpecificFields.containsKey('delivery_available'), isFalse);
      expect(details.categorySpecificFields.containsKey('vehicle_home_delivery_available'), isFalse);
      expect(details.brands, isEmpty);
      expect(details.description, isEmpty); // Parking does not support about
      expect(details.yearsOfExperience, isNull);
    });

    test('Tyre repair displays supported tyre brands and jobs completed, no delivery', () async {
      const tyreDetails = ServiceBusinessDetailsModel(
        categoryTitle: 'Tyre Repair',
        categoryId: 'tyre_repair',
        businessName: 'MRF Tyre Hub',
        about: 'Complete tyre solution',
        supportedTyreBrands: ['MRF', 'Apollo', 'CEAT'],
        jobsCompleted: 1200,
        yearsOfExperience: 6,
      );

      final details = await repo.getServiceDetails(
        serviceId: 'srv_tyre',
        categoryId: 'tyre_repair',
        branchId: 'branch_1',
        onboardingDetails: tyreDetails,
      );

      expect(details.categorySpecificFields['supported_tyre_brands'], ['MRF', 'Apollo', 'CEAT']);
      expect(details.categorySpecificFields['jobs_completed'], 1200);
      expect(details.categorySpecificFields.containsKey('delivery_available'), isFalse);
      expect(details.yearsOfExperience, 6);
      expect(details.description, 'Complete tyre solution');
    });
  });
}
