import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Service Continue Validation Tests (Pollution Check & Others)', () {
    testWidgets(
        'Main branch with server branches does not show "Please enable at least one service category" on Continue for Pollution Check',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.pollutionCheck},
          ),
        ],
      );
      addTearDown(container.dispose);

      // Simulate branch coming from server with workshop only
      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          contactNumber: '7559811652',
          whatsappNumber: '7559811652',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 08:00 PM',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const BusinessDetailsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find CONTINUE button
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pump();

      // Should NEVER show "Main Branch: Please enable at least one service category"
      expect(
        find.text('Main Branch: Please enable at least one service category'),
        findsNothing,
      );
    });

    testWidgets(
        'Main branch with multiple branches and Pollution Check does not block Continue with category validation error',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          selectedBusinessTypesProvider.overrideWith(
            (ref) => {ServiceIdentifiers.pollutionCheck},
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_main',
          name: 'Main Branch',
          address: '123, MG Road, Kochi',
          contactNumber: '7559811652',
          whatsappNumber: '7559811652',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 08:00 PM',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'branch_secondary',
          name: 'Branch 2',
          address: '456, Highway Road, Aluva',
          contactNumber: '9447123456',
          whatsappNumber: '9447123456',
          workingDays: 'Mon-Sat',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: false,
          enabledServiceCategoryIds: {ServiceIdentifiers.pollutionCheck},
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: const BusinessDetailsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find CONTINUE button
      final continueBtn = find.widgetWithText(ElevatedButton, 'CONTINUE');
      expect(continueBtn, findsOneWidget);

      await tester.tap(continueBtn);
      await tester.pump();

      // Should NEVER show "Main Branch: Please enable at least one service category"
      expect(
        find.text('Main Branch: Please enable at least one service category'),
        findsNothing,
      );
    });
  });
}
