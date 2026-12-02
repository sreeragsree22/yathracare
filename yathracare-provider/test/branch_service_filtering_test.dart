import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/document_verification_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Branch Service Filtering Across Onboarding Screens', () {
    const mainBranch = BranchModel(
      id: 'branch_main',
      name: 'Main Branch',
      address: '123 MG Road, Kochi',
      contactNumber: '9876543210',
      whatsappNumber: '9876543210',
      workingDays: 'Mon-Sun',
      workingHours: '09:00 AM - 09:00 PM',
      isPrimary: true,
      enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
    );

    const branch2WorkshopDisabled = BranchModel(
      id: 'branch_2',
      name: 'Branch 2 Aluva',
      address: '456 Highway Road, Aluva',
      contactNumber: '9447123456',
      whatsappNumber: '9447123456',
      workingDays: 'Mon-Sat',
      workingHours: '09:00 AM - 06:00 PM',
      isPrimary: false,
      // Service is disabled for this branch!
      enabledServiceCategoryIds: {},
    );

    const branch2WorkshopEnabled = BranchModel(
      id: 'branch_2',
      name: 'Branch 2 Aluva',
      address: '456 Highway Road, Aluva',
      contactNumber: '9447123456',
      whatsappNumber: '9447123456',
      workingDays: 'Mon-Sat',
      workingHours: '09:00 AM - 06:00 PM',
      isPrimary: false,
      // Service is enabled for this branch!
      enabledServiceCategoryIds: {ServiceIdentifiers.workshop},
    );

    testWidgets(
        'ServicesPhotosScreen: disabled branch does not appear in branch tabs and does not show service fields',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 2 has workshop disabled (enabledServiceCategoryIds is empty)
      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        branch2WorkshopDisabled,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const ServicesPhotosScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 2 has no enabled services, so it must NOT appear in the branch selection tabs
      expect(find.text('Branch 2 Aluva'), findsNothing);
      expect(find.text('Select Branch to Configure Services & Photos:'), findsNothing);
    });

    testWidgets(
        'ServicesPhotosScreen: service name is NOT shown for a branch where that service is not enabled',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {
              ServiceIdentifiers.workshop,
              ServiceIdentifiers.accessories,
            },
          ),
        ],
      );
      addTearDown(container.dispose);

      const branch2AccessoriesOnly = BranchModel(
        id: 'branch_2',
        name: 'Branch 2 Aluva',
        address: '456 Highway Road, Aluva',
        isPrimary: false,
        // Only accessories enabled, workshop is disabled!
        enabledServiceCategoryIds: {ServiceIdentifiers.accessories},
      );

      const branch1AllEnabled = BranchModel(
        id: 'branch_main',
        name: 'Main Branch',
        address: '123 MG Road, Kochi',
        isPrimary: true,
        enabledServiceCategoryIds: {
          ServiceIdentifiers.workshop,
          ServiceIdentifiers.accessories,
        },
      );

      container.read(branchesProvider.notifier).setBranches([
        branch1AllEnabled,
        branch2AccessoriesOnly,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const ServicesPhotosScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both branches appear in the branch selection bar
      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Branch 2 Aluva'), findsWidgets);

      // Initially Main Branch is active -> Workshop is enabled
      expect(find.text('WORKSHOP Service List'), findsOneWidget);
      expect(find.text('ACCESSORIES Service List'), findsOneWidget);

      // Tap on Branch 2 Aluva
      await tester.tap(find.text('Branch 2 Aluva'));
      await tester.pumpAndSettle();

      // On Branch 2: Workshop is NOT enabled, so WORKSHOP service name must NOT be shown!
      expect(find.text('WORKSHOP Service List'), findsNothing);
      expect(find.text('Upload WORKSHOP Photos'), findsNothing);

      // Accessories IS enabled on Branch 2, so it MUST be shown
      expect(find.text('ACCESSORIES Service List'), findsOneWidget);
      expect(find.text('Upload ACCESSORIES Photos'), findsOneWidget);
    });

    testWidgets(
        'StaffAvailabilityScreen: disabled branch does not appear in branch badges or staff allocation',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
          activeServiceTabProvider.overrideWith(
            (ref) => ServiceIdentifiers.workshop,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 2 has workshop disabled
      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        branch2WorkshopDisabled,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const StaffAvailabilityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 2 must not appear in badges or staff allocation
      expect(find.text('Select Branch to Configure Staff & Availability:'), findsNothing);
      expect(find.text('Branch 2 Aluva'), findsNothing);
      // Because only 1 branch is enabled, multi-branch staff allocation is not shown
      expect(find.text('Branch Staff Allocation'), findsNothing);
    });

    testWidgets(
        'StaffAvailabilityScreen: enabled branch DOES appear in branch badges and staff allocation',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
          activeServiceTabProvider.overrideWith(
            (ref) => ServiceIdentifiers.workshop,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 2 has workshop enabled
      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        branch2WorkshopEnabled,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const StaffAvailabilityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 2 should appear because workshop is enabled
      expect(find.text('Branch 2 Aluva'), findsWidgets);
      expect(find.text('Main Branch'), findsWidgets);
    });

    testWidgets(
        'DocumentVerificationScreen: disabled branch does not appear in location badges',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
          activeServiceTabProvider.overrideWith(
            (ref) => ServiceIdentifiers.workshop,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 2 has workshop disabled
      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        branch2WorkshopDisabled,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const DocumentVerificationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 2 must not appear in the location badges for workshop verification
      expect(find.text('Branch 2 Aluva'), findsNothing);
    });

    testWidgets(
        'DocumentVerificationScreen: enabled branch DOES appear in location badges',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.workshop},
          ),
          activeServiceTabProvider.overrideWith(
            (ref) => ServiceIdentifiers.workshop,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Branch 2 has workshop enabled
      container.read(branchesProvider.notifier).setBranches([
        mainBranch,
        branch2WorkshopEnabled,
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const DocumentVerificationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Branch 2 should appear in location badges
      expect(find.text('Branch 2 Aluva'), findsWidgets);
    });
  });
}

