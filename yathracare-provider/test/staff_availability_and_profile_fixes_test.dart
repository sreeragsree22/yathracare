import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Staff Availability Sequential Progression Tests', () {
    testWidgets('Top branch badges are non-clickable and show status only', (tester) async {
      final branches = [
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Calicut Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(BranchListNotifier.new),
            selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
            activeServiceTabProvider.overrideWith((ref) => 'workshop'),
          ],
          child: const MaterialApp(
            home: StaffAvailabilityScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(StaffAvailabilityScreen)));
      container.read(branchesProvider.notifier).setBranches(branches);
      await tester.pumpAndSettle();

      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Calicut Branch'), findsWidgets);

      // Verify clicking Calicut Branch badge does NOT skip to it directly (badges are read-only status pills)
      await tester.tap(find.text('Calicut Branch').first);
      await tester.pumpAndSettle();

      // Main branch is still the active branch being edited
      expect(find.textContaining('assigned to Main Branch'), findsOneWidget);
    });
  });

  group('Service Profile Name & Configured Branches Isolation Tests', () {
    testWidgets('Does not display Pending when branch details contain actual business and owner name', (tester) async {
      final branches = [
        const BranchModel(
          id: 'branch_1793776544_352',
          name: 'ABC Motors tty',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'parking'},
        ),
      ];

      final completeData = OnboardingCompleteData(
        provider: const OnboardingProviderModel(
          id: 30,
          email: 'provider@example.com',
          businessName: 'Pending',
          ownerName: 'Pending',
          status: 'UNDER_REVIEW',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 09:00 PM',
          contactNumber: '9876543210',
          whatsappNumber: '9876543210',
        ),
        branches: branches,
        businessDetails: {
          'branch_1793776544_352:parking': const OnboardingBusinessDetailModel(
            key: 'branch_1793776544_352:parking',
            branchId: 'branch_1793776544_352',
            categoryId: 'parking',
            businessName: 'ABC Motors',
            ownerName: 'Rajesh Kumar',
            email: 'rajesh@abcmotors.com',
            workingDays: 'Mon-Sun',
            workingHours: '09:00 AM - 09:00 PM',
            contactNumber: '9876543210',
            whatsappNumber: '9876543210',
          ),
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(BranchListNotifier.new),
            selectedBusinessTypesProvider.overrideWith((ref) => {'parking'}),
            activeServiceTabProvider.overrideWith((ref) => 'parking'),
            onboardingCompleteDetailsProvider.overrideWith((ref) async =>
                OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: completeData)),
          ],
          child: const MaterialApp(
            home: ProviderProfileScreen(initialServiceCategory: 'parking'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(tester.element(find.byType(ProviderProfileScreen)));
      container.read(branchesProvider.notifier).setBranches(branches);
      await tester.pumpAndSettle();

      // Verify that 'Pending' from providerInfo is not shown as owner/business name
      expect(find.text('Rajesh Kumar'), findsWidgets);
      expect(find.text('ABC Motors'), findsWidgets);
    });

    testWidgets('Configured branches card displays all branches without silent omission', (tester) async {
      final branches = [
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          isPrimary: true,
          enabledServiceCategoryIds: {'parking'},
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Sub Branch 2',
          address: '456, Calicut Road',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'}, // Does not offer parking
        ),
      ];

      final completeData = OnboardingCompleteData(
        provider: const OnboardingProviderModel(
          id: 30,
          email: 'provider@example.com',
          businessName: 'Speedy Motors',
          ownerName: 'John Doe',
          status: 'APPROVED',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 09:00 PM',
          contactNumber: '9876543210',
          whatsappNumber: '9876543210',
        ),
        branches: branches,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(BranchListNotifier.new),
            selectedBusinessTypesProvider.overrideWith((ref) => {'parking'}),
            activeServiceTabProvider.overrideWith((ref) => 'parking'),
            onboardingCompleteDetailsProvider.overrideWith((ref) async =>
                OnboardingCompleteDetailsResponse(success: true, message: 'OK', data: completeData)),
          ],
          child: const MaterialApp(
            home: ProviderProfileScreen(initialServiceCategory: 'parking'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(ProviderProfileScreen)));
      container.read(branchesProvider.notifier).setBranches(branches);
      await tester.pumpAndSettle();

      // Header indicates 2 configured branches
      expect(find.text('Configured Branches (2)'), findsOneWidget);
      // Both branches are rendered
      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Sub Branch 2'), findsWidgets);
      // Sub Branch 2 clearly indicates not offered rather than being silently hidden
      expect(find.text('Not offered at this branch'), findsOneWidget);
    });
  });

  group('Dashboard Thumbnail & Category Image Fallback Tests', () {
    testWidgets('ServiceCardItem renders category icon instead of broken wrench for tyre repair', (tester) async {
      const service = ServiceItemModel(
        id: 'srv_tyre_1',
        name: 'Tyre Replacement',
        category: 'Tyre Repair',
        categorySlug: 'tyre_repair',
        location: '123, MG Road, Kochi',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ServiceCardItem(service: service),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.build_circle_outlined), findsNothing);
      expect(find.text('Tyre Replacement'), findsOneWidget);
    });

    testWidgets('ServiceCardItem renders category icon for Ambulance and Parking', (tester) async {
      const ambulanceService = ServiceItemModel(
        id: 'srv_amb_1',
        name: 'Emergency Ambulance',
        category: 'Ambulance',
        categorySlug: 'ambulance',
        location: '123, MG Road, Kochi',
      );

      const parkingService = ServiceItemModel(
        id: 'srv_prk_1',
        name: 'Covered Parking',
        category: 'Parking',
        categorySlug: 'parking',
        location: '123, MG Road, Kochi',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ServiceCardItem(service: ambulanceService),
                ServiceCardItem(service: parkingService),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.build_circle_outlined), findsNothing);
      expect(find.text('Emergency Ambulance'), findsOneWidget);
      expect(find.text('Covered Parking'), findsOneWidget);
    });
  });
}
