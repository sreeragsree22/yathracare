import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/branch_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/widgets/service_navigation_tabs_bar.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class FakeSelectBusinessTypeNotifier
    extends StateNotifier<SelectBusinessTypeState>
    implements SelectBusinessTypeNotifier {
  FakeSelectBusinessTypeNotifier() : super(const SelectBusinessTypeState());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<bool> selectBusinessTypes(List<String> types) async {
    state = const SelectBusinessTypeState(isLoading: false, successMessage: 'Success');
    return true;
  }
}

void main() {
  group('GlobalKey Uniqueness and Multi-Branch Navigation Tests', () {
    testWidgets('1. BranchNavigationTabsBar handles duplicate branch IDs without throwing Duplicate GlobalKey', (tester) async {
      final branches = [
        const BranchModel(id: 'branch_1', name: 'Main Branch'),
        const BranchModel(id: 'branch_1', name: 'Duplicate Main Branch'),
        const BranchModel(id: 'branch_2', name: 'Branch 2'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BranchNavigationTabsBar(
              branches: branches,
              activeBranchId: 'branch_1',
              activeCategoryId: 'workshop',
              onBranchSelected: (_) {},
              onAddBranch: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Main Branch'), findsOneWidget);
      expect(find.text('Duplicate Main Branch'), findsOneWidget);
      expect(find.text('Branch 2'), findsOneWidget);
    });

    testWidgets('2. ServiceNavigationTabsBar renders cleanly with active categories', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceNavigationTabsBar(
              selectedCategoryIds: {'workshop', 'towing'},
              activeCategoryId: 'workshop',
              onTabSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('Towing'), findsOneWidget);
    });

    testWidgets('3. Full Flow: Business Type -> Service A -> Back -> Business Type -> Service B -> Back', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fakeNotifier = FakeSelectBusinessTypeNotifier();
      final container = ProviderContainer(
        overrides: [
          selectBusinessTypeNotifierProvider.overrideWith((ref) => fakeNotifier),
          businessTypesProvider.overrideWith((ref) async => [
            const BusinessTypeModel(
              id: 'workshop',
              title: 'Workshop',
              subtitle: 'Auto repair',
              imagePath: '',
            ),
            const BusinessTypeModel(
              id: 'towing',
              title: 'Towing',
              subtitle: 'Towing service',
              imagePath: '',
            ),
            const BusinessTypeModel(
              id: 'fuel',
              title: 'Fuel Service',
              subtitle: 'Fuel delivery',
              imagePath: '',
            ),
          ]),
        ],
      );
      addTearDown(container.dispose);

      // Start with Workshop
      container.read(selectedBusinessTypesProvider.notifier).state = {
        ServiceIdentifiers.workshop,
      };

      // Add Branch 2
      final branch2 = container.read(branchesProvider.notifier).addBranch(name: 'Branch 2');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.businessType,
            onGenerateRoute: AppRouter.generateRoute,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter Service A (Workshop)
      debugPrint('-> Entering Workshop Business Details');
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Switch to Branch 2
      debugPrint('-> Switching to Branch 2 badge');
      await tester.tap(find.text('Branch 2'));
      await tester.pumpAndSettle();
      expect(container.read(activeBranchTabProvider), branch2.id);

      // Switch back to Main Branch (which displays dynamic business name or branch name)
      debugPrint('-> Switching back to Main Branch badge');
      final mainBranchTabFinder = find.text('Main Branch').evaluate().isNotEmpty
          ? find.text('Main Branch')
          : (find.text('ABC Motors').evaluate().isNotEmpty
              ? find.text('ABC Motors')
              : find.text('ABC Motors Workshop'));
      await tester.ensureVisible(mainBranchTabFinder);
      await tester.tap(mainBranchTabFinder);
      await tester.pumpAndSettle();
      expect(container.read(activeBranchTabProvider), 'branch_1');

      // Click Back to return to BusinessTypeScreen
      debugPrint('-> Clicking BACK to return to BusinessTypeScreen');
      await tester.tap(find.text('BACK'));
      await tester.pumpAndSettle();

      expect(find.text('What best describes your business?'), findsOneWidget);

      // Select Service B (Towing)
      debugPrint('-> Changing to Towing on BusinessTypeScreen');
      container.read(selectedBusinessTypesProvider.notifier).state = {
        ServiceIdentifiers.towing,
      };
      await tester.pumpAndSettle();

      // Enter Towing Business Details
      debugPrint('-> Entering Towing Business Details');
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Verify we are on Towing Business Details
      expect(find.text('Towing Details'), findsOneWidget);

      // Click BACK to return to BusinessTypeScreen
      debugPrint('-> Clicking BACK to return to BusinessTypeScreen from Towing');
      await tester.tap(find.text('BACK'));
      await tester.pumpAndSettle();

      expect(find.text('What best describes your business?'), findsOneWidget);
    });

    testWidgets('4. Preserves entered form values when navigating back and forth', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fakeNotifier = FakeSelectBusinessTypeNotifier();
      final container = ProviderContainer(
        overrides: [
          selectBusinessTypeNotifierProvider.overrideWith((ref) => fakeNotifier),
          businessTypesProvider.overrideWith((ref) async => [
            const BusinessTypeModel(
              id: 'workshop',
              title: 'Workshop',
              subtitle: 'Auto repair',
              imagePath: '',
            ),
          ]),
        ],
      );
      addTearDown(container.dispose);

      container.read(selectedBusinessTypesProvider.notifier).state = {
        ServiceIdentifiers.workshop,
      };

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.businessType,
            onGenerateRoute: AppRouter.generateRoute,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // Verify Business Details loaded
      expect(find.text('Workshop Details'), findsOneWidget);

      // Find the business name text field and enter new name
      final textField = find.byType(TextField).first;
      await tester.enterText(textField, 'Super Star Auto Garage');
      await tester.pumpAndSettle();

      // Pop back to BusinessTypeScreen (which saves current tab state)
      await tester.tap(find.text('BACK'));
      await tester.pumpAndSettle();

      expect(find.text('What best describes your business?'), findsOneWidget);

      // Re-enter
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      // State is preserved in provider and controller
      final detailsNotifier = container.read(perServiceBusinessDetailsProvider.notifier);
      final savedDetails = detailsNotifier.getDetails(ServiceIdentifiers.workshop, 'Workshop');
      expect(savedDetails.businessName, 'Super Star Auto Garage');
    });
  });
}
