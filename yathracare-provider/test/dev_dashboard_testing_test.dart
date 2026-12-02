import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/verification_pending_dialog.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_override.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_testing_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStorage.setMockInitialValues({
    'provider_auth_token': 'mock_jwt_token',
    'provider_token_type': 'Bearer',
  });

  group('Provider Dashboard & Verification Pending Dev/Testing Mechanism Tests', () {
    test('1. AppRouter.resolveInitialRoute routes UNDER_REVIEW and APPROVED to dashboard', () async {
      await AuthSession.instance.init();
      await AuthSession.instance.saveAuthData(
        token: 'mock_jwt_token',
        provider: const ProviderDataModel(
          id: 100,
          mobile: '9876543210',
          status: 'UNDER_REVIEW',
          businessType: 'workshop',
        ),
      );

      // 1. UNDER_REVIEW status
      final underReviewProvider = const ProviderDataModel(
        id: 101,
        mobile: '9876543210',
        status: 'UNDER_REVIEW',
        businessType: 'workshop',
      );
      final underReviewRoute = AppRouter.resolveInitialRoute(underReviewProvider);
      expect(underReviewRoute, equals(AppRouter.dashboard));

      // 2. APPROVED status
      final approvedProvider = const ProviderDataModel(
        id: 102,
        mobile: '9876543210',
        status: 'APPROVED',
        businessType: 'workshop',
      );
      final approvedRoute = AppRouter.resolveInitialRoute(approvedProvider);
      expect(approvedRoute, equals(AppRouter.dashboard));

      // 3. Incomplete status routes to businessType
      final incompleteProvider = const ProviderDataModel(
        id: 103,
        mobile: '9876543210',
        status: 'INCOMPLETE',
        businessType: 'workshop',
      );
      final incompleteRoute = AppRouter.resolveInitialRoute(incompleteProvider);
      expect(incompleteRoute, equals(AppRouter.businessType));
    });

    testWidgets('2. UNDER_REVIEW displays the Verification Pending screen overlay', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            devApprovalStateProvider.overrideWith(
              (ref) => DevApprovalStateNotifier()..state = DevApprovalState.underReview,
            ),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verification Pending modal dialog is displayed
      expect(find.byType(VerificationPendingDialog), findsOneWidget);
      expect(find.text('Verification Pending!'), findsOneWidget);
      expect(
        find.textContaining('Your account has been created successfully. It will be activated once our admin team verifies'),
        findsOneWidget,
      );
      expect(find.text('Simulate Admin Approval'), findsOneWidget);
      expect(find.text('Preview Dashboard (Dev Mode)'), findsOneWidget);
    });

    testWidgets('3. APPROVED allows direct navigation and access to the Dashboard', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            devApprovalStateProvider.overrideWith(
              (ref) => DevApprovalStateNotifier()..state = DevApprovalState.approved,
            ),
            devDashboardScenarioProvider.overrideWith(
              (ref) => DevDashboardScenarioNotifier()..state = DevDashboardDataScenario.mockFull,
            ),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verification Pending dialog is completely absent
      expect(find.byType(VerificationPendingDialog), findsNothing);

      // Core Dashboard UI is displayed and interactive
      expect(find.text('Hello, Kochi Auto Care Hub'), findsOneWidget);
      expect(find.text('Total Services'), findsOneWidget);
      expect(find.text('Active Services'), findsOneWidget);
      expect(find.text('Pending Approval'), findsOneWidget);
      expect(find.text('Avg. Rating'), findsOneWidget);
      expect(find.text('Service Rewards'), findsOneWidget);
      expect(find.text('Add New Service'), findsOneWidget);
      expect(find.text('Your Services (4)'), findsOneWidget);
    });

    testWidgets('4. Dashboard renders rich mock data with provider info, service cards, metrics and rewards', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            devApprovalStateProvider.overrideWith(
              (ref) => DevApprovalStateNotifier()..state = DevApprovalState.approved,
            ),
            devDashboardScenarioProvider.overrideWith(
              (ref) => DevDashboardScenarioNotifier()..state = DevDashboardDataScenario.mockFull,
            ),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Metrics
      expect(find.text('4'), findsWidgets); // Total services & Counts
      expect(find.text('3'), findsWidgets); // Active services
      expect(find.text('1'), findsWidgets); // Pending approval
      expect(find.text('4.8'), findsWidgets); // Avg. rating

      // Service Cards
      expect(find.text('Speedy Auto Workshop'), findsOneWidget);
      expect(find.text('24x7 Express Towing'), findsOneWidget);
      expect(find.text('Sparkle Car Spa & Detailing'), findsOneWidget);
      expect(find.text('Doorstep Emergency Mechanic'), findsOneWidget);

      // Filter chips: Switch to Pending
      await tester.tap(find.text('Pending(1)'));
      await tester.pumpAndSettle();

      // In Pending tab, only Doorstep Emergency Mechanic is visible
      expect(find.text('Doorstep Emergency Mechanic'), findsOneWidget);
      expect(find.text('Speedy Auto Workshop'), findsNothing);

      // Filter chips: Switch to Active
      await tester.tap(find.text('Active(3)'));
      await tester.pumpAndSettle();

      expect(find.text('Speedy Auto Workshop'), findsOneWidget);
      expect(find.text('Doorstep Emergency Mechanic'), findsNothing);
    });

    testWidgets('5. Dashboard renders empty state with 0 services and active "+ Add New Service" CTA', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? navigatedRoute;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            devApprovalStateProvider.overrideWith(
              (ref) => DevApprovalStateNotifier()..state = DevApprovalState.approved,
            ),
            devDashboardScenarioProvider.overrideWith(
              (ref) => DevDashboardScenarioNotifier()..state = DevDashboardDataScenario.mockEmpty,
            ),
          ],
          child: MaterialApp(
            home: const ProviderDashboardScreen(),
            onGenerateRoute: (settings) {
              navigatedRoute = settings.name;
              return MaterialPageRoute(builder: (_) => Container());
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Header shows 0 services
      expect(find.text('Your Services (0)'), findsOneWidget);

      // Empty State Box is displayed
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
      expect(find.text('No services found under "all"'), findsOneWidget);

      // "+ Add New Service" button is present and navigates to businessType
      final addBtn = find.text('Add New Service');
      expect(addBtn, findsOneWidget);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(navigatedRoute, equals(AppRouter.businessType));
    });

    testWidgets('6. Preview Dashboard button on Verification Pending Dialog switches state directly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          devApprovalStateProvider.overrideWith(
            (ref) => DevApprovalStateNotifier()..state = DevApprovalState.underReview,
          ),
          devDashboardScenarioProvider.overrideWith(
            (ref) => DevDashboardScenarioNotifier()..state = DevDashboardDataScenario.mockFull,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Modal is visible initially
      expect(find.byType(VerificationPendingDialog), findsOneWidget);

      // Tap "Preview Dashboard (Dev Mode)"
      final previewBtn = find.text('Preview Dashboard (Dev Mode)');
      expect(previewBtn, findsOneWidget);
      await tester.tap(previewBtn);
      await tester.pumpAndSettle();

      // Modal disappears and dashboard is revealed
      expect(find.byType(VerificationPendingDialog), findsNothing);
      expect(find.text('Hello, Kochi Auto Care Hub'), findsOneWidget);
      expect(container.read(devApprovalStateProvider), equals(DevApprovalState.approved));
    });

    testWidgets('7. DevDashboardTestingScreen controls approval state and scenario selection', (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DevDashboardTestingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Dashboard Dev & Test Tools'), findsOneWidget);
      expect(find.text('1. Provider Verification Status'), findsOneWidget);
      expect(find.text('2. Dashboard Data Scenario'), findsOneWidget);

      // Tap UNDER_REVIEW option
      await tester.tap(find.text('UNDER_REVIEW (Verification Pending)'));
      await tester.pumpAndSettle();
      expect(container.read(devApprovalStateProvider), equals(DevApprovalState.underReview));

      // Tap APPROVED option
      await tester.tap(find.text('APPROVED (Dashboard Active)'));
      await tester.pumpAndSettle();
      expect(container.read(devApprovalStateProvider), equals(DevApprovalState.approved));

      // Tap Empty State scenario
      await tester.tap(find.text('Empty State Dataset (0 Services)'));
      await tester.pumpAndSettle();
      expect(container.read(devDashboardScenarioProvider), equals(DevDashboardDataScenario.mockEmpty));

      // Tap Reset
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(container.read(devApprovalStateProvider), equals(DevApprovalState.production));
      expect(container.read(devDashboardScenarioProvider), equals(DevDashboardDataScenario.liveApi));
    });
  });
}
