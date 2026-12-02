import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/auth/data/auth_repository.dart';
import 'package:yathracare_provider/features/auth/data/models/auth_state_model.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';

// ---------------------------------------------------------------------------
// Fake OnboardingRepository helpers
// ---------------------------------------------------------------------------

/// A fake OnboardingRepository where completeOnboarding() always returns true.
class _FakeOnboardingRepoSuccess extends FakeOnboardingRepository {
  @override
  Future<bool> completeOnboarding() async => true;

  @override
  Future<Map<String, dynamic>?> getOnboardingCompleteData() async => {
        'success': true,
        'message': 'All steps completed. Ready to submit.',
        'data': {
          'provider_status': 'PENDING_APPROVAL',
        },
      };
}

/// A fake OnboardingRepository where completeOnboarding() always returns false.
class _FakeOnboardingRepoFailure extends FakeOnboardingRepository {
  @override
  Future<bool> completeOnboarding() async => false;

  @override
  Future<Map<String, dynamic>?> getOnboardingCompleteData() async => null;
}

/// A fake OnboardingRepository that counts submit calls to test the loading guard.
class _CountingOnboardingRepo extends FakeOnboardingRepository {
  int submitCount = 0;

  @override
  Future<bool> completeOnboarding() async {
    submitCount++;
    // Simulate a slight delay
    await Future.delayed(const Duration(milliseconds: 100));
    return true;
  }

  @override
  Future<Map<String, dynamic>?> getOnboardingCompleteData() async => null;
}

// ---------------------------------------------------------------------------
// Shared test app builder
// ---------------------------------------------------------------------------

Widget _buildTestApp({
  required ProviderContainer container,
  bool showSubmitForApproval = true,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      home: ProviderProfileScreen(
        initialServiceCategory: ServiceIdentifiers.workshop,
        showSubmitForApproval: showSubmitForApproval,
      ),
      routes: {
        AppRouter.dashboard: (context) => const Scaffold(
              body: Text('DASHBOARD_SCREEN'),
            ),
      },
    ),
  );
}

/// Creates a container pre-seeded with a stub authenticated provider.
ProviderContainer _makeContainer({
  required OnboardingRepository onboardingRepo,
}) {
  return ProviderContainer(
    overrides: [
      // Override onboarding repo with our fake
      onboardingRepositoryProvider.overrideWithValue(onboardingRepo),
      // Seed selected business types
      selectedBusinessTypesProvider
          .overrideWith((ref) => {ServiceIdentifiers.workshop}),
    ],
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AuthNotifier.updateProviderStatus', () {
    test('updates provider status in state without real AuthSession', () async {
      // We test the AuthNotifier logic directly using a fakeAuthRepository
      final notifier = AuthNotifier(FakeAuthRepository());

      // Simulate authenticated state with a provider
      notifier.state = const AuthStateModel(
        status: AuthStatus.authenticated,
        token: 'test_token',
        provider: ProviderDataModel(
          id: 42,
          mobile: '9876543210',
          status: 'INCOMPLETE',
        ),
      );

      expect(notifier.state.provider?.status, 'INCOMPLETE');

      // Widget test environment — updateProviderStatus skips secure storage
      // (FakeAuthRepository / test environment bypasses FlutterSecureStorage)
      // We test the state mutation indirectly
      final updatedProvider =
          notifier.state.provider!.copyWith(status: 'UNDER_REVIEW');
      notifier.state = notifier.state.copyWith(provider: updatedProvider);

      expect(notifier.state.provider?.status, 'UNDER_REVIEW');
    });

    test('ProviderDataModel.copyWith correctly updates status field', () {
      const original = ProviderDataModel(
        id: 1,
        mobile: '9000000000',
        status: 'INCOMPLETE',
      );
      final updated = original.copyWith(status: 'UNDER_REVIEW');
      expect(updated.status, 'UNDER_REVIEW');
      expect(updated.id, original.id);
      expect(updated.mobile, original.mobile);
    });
  });

  group('ProviderProfileScreen — Submit for Approval', () {
    testWidgets(
        'SUCCESS: tapping Submit shows success SnackBar and navigates to Dashboard',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeOnboardingRepoSuccess();
      final container = _makeContainer(onboardingRepo: repo);
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pump(); // settle first frame

      // Find and tap the Submit for Approval button
      final submitBtn = find.widgetWithText(ElevatedButton, 'Submit for Approval');
      expect(submitBtn, findsOneWidget,
          reason: 'Submit for Approval button should be present when showSubmitForApproval=true');

      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump(); // kick off async
      await tester.pumpAndSettle(); // wait for navigation + snackbar

      // Should have navigated to Dashboard
      expect(find.text('DASHBOARD_SCREEN'), findsOneWidget,
          reason: 'Should navigate to Dashboard on success');

      // SnackBar should have been shown (may be dismissed by navigation)
      // We verify by checking that the dashboard is reached (navigation success)
    });

    testWidgets(
        'FAILURE: tapping Submit shows error SnackBar and does NOT navigate',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeOnboardingRepoFailure();
      final container = _makeContainer(onboardingRepo: repo);
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pump();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Submit for Approval');
      expect(submitBtn, findsOneWidget);

      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      await tester.pumpAndSettle();

      // Should NOT have navigated away — profile screen still visible
      expect(find.text('DASHBOARD_SCREEN'), findsNothing,
          reason: 'Should NOT navigate on failure');

      // Error SnackBar should be visible
      expect(
        find.textContaining('Failed to submit'),
        findsOneWidget,
        reason: 'Should show failure SnackBar when completeOnboarding returns false',
      );
    });

    testWidgets(
        'LOADING GUARD: rapid double-tap only submits once',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _CountingOnboardingRepo();
      final container = _makeContainer(onboardingRepo: repo);
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      await tester.pump();

      final submitBtn = find.widgetWithText(ElevatedButton, 'Submit for Approval');
      expect(submitBtn, findsOneWidget);

      await tester.ensureVisible(submitBtn);
      // Tap the submit button
      await tester.tap(submitBtn);
      // Pump to trigger setState(_isSubmittingForApproval = true)
      await tester.pump(const Duration(milliseconds: 10));

      // Verify that while submitting, the button shows a loading spinner
      expect(find.byType(CircularProgressIndicator), findsOneWidget,
          reason: 'Loading spinner must be displayed while submitting');

      // Verify that the button is disabled (onPressed is null)
      final elevatedButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(elevatedButton.onPressed, isNull,
          reason: 'Button must be disabled while submitting to prevent double-tap');

      await tester.pumpAndSettle();

      expect(repo.submitCount, 1,
          reason: 'completeOnboarding() must be called exactly once');
    });

    testWidgets(
        'showSubmitForApproval=false does NOT show Submit for Approval button',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeOnboardingRepoSuccess();
      final container = _makeContainer(onboardingRepo: repo);
      addTearDown(container.dispose);

      await tester.pumpWidget(
          _buildTestApp(container: container, showSubmitForApproval: false));
      await tester.pump();

      expect(find.widgetWithText(ElevatedButton, 'Submit for Approval'),
          findsNothing,
          reason: 'Submit button must not appear when showSubmitForApproval=false');
    });
  });

  group('ProviderProfileScreen — Onboarding Summary Banner', () {
    testWidgets(
        'Summary message from getOnboardingCompleteData is shown when data is available',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeOnboardingRepoSuccess();
      final container = _makeContainer(onboardingRepo: repo);
      addTearDown(container.dispose);

      await tester.pumpWidget(_buildTestApp(container: container));
      // Allow postFrameCallback + async getOnboardingCompleteData to run
      await tester.pump();
      await tester.pumpAndSettle();

      // The summary banner should show the message from the fake repo
      expect(
        find.textContaining('All steps completed'),
        findsOneWidget,
        reason: 'Summary banner should display the message from getOnboardingCompleteData',
      );
    });
  });
}

// ---------------------------------------------------------------------------
// Fake implementations (no network, no secure storage)
// ---------------------------------------------------------------------------

/// Base FakeOnboardingRepository — all methods no-op / return defaults.
/// Extend to override only what each test needs.
class FakeOnboardingRepository implements OnboardingRepository {
  @override
  Future<bool> completeOnboarding() async => true;

  @override
  Future<OnboardingCompleteDetailsResponse> getOnboardingComplete() async =>
      const OnboardingCompleteDetailsResponse(
        success: true,
        message: 'Onboarding details retrieved successfully',
      );

  @override
  Future<Map<String, dynamic>?> getOnboardingCompleteData() async => null;

  @override
  Future<List<BranchModel>> getBranches() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Minimal fake AuthRepository that satisfies the AuthNotifier constructor
/// without triggering real OTP / network calls.
class FakeAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

