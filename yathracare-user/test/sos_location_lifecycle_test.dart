import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/features/sos/presentation/screens/sos_emergency_screen.dart';
import 'package:yathra_care/features/sos/providers/sos_providers.dart';

class FakeLocationService extends LocationService {
  UserLocationResult? forcedResult;
  Exception? forcedException;
  Completer<UserLocationResult>? completer;
  int callCount = 0;

  @override
  Future<UserLocationResult> fetchCurrentLocationAndAddress() async {
    callCount++;
    if (completer != null) {
      return completer!.future;
    }
    if (forcedException != null) {
      throw forcedException!;
    }
    return forcedResult ??
        const UserLocationResult(
          latitude: 9.9312,
          longitude: 76.2673,
          locationTitle: 'Kochi, Kerala',
          fullAddress: 'MG Road, Ernakulam, Kerala 682016',
          isSuccess: true,
          locationState: LocationState.success,
        );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SosLocationNotifier Unit Tests', () {
    test('initial state triggers fetchLocation and sets data on success', () async {
      final fakeService = FakeLocationService();
      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      // Listen to keep autoDispose provider active
      final sub = container.listen(sosLocationProvider, (_, __) {});
      addTearDown(sub.close);

      // Wait for async fetch in constructor to finish
      await pumpEventQueue();

      final state = container.read(sosLocationProvider);
      expect(state.hasValue, isTrue);
      expect(state.value!.isSuccess, isTrue);
      expect(state.value!.locationTitle, equals('Kochi, Kerala'));
      expect(fakeService.callCount, equals(1));
    });

    test('failure result sets data with isSuccess: false and does not throw', () async {
      final fakeService = FakeLocationService()
        ..forcedResult = const UserLocationResult(
          latitude: 0.0,
          longitude: 0.0,
          locationTitle: 'Location Disabled',
          fullAddress: 'Please turn on GPS location services on your device.',
          isSuccess: false,
          errorMessage: 'Location services are disabled on your device.',
          locationState: LocationState.serviceDisabled,
        );

      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(sosLocationProvider, (_, __) {});
      addTearDown(sub.close);

      await pumpEventQueue();

      final state = container.read(sosLocationProvider);
      expect(state.hasValue, isTrue);
      expect(state.value!.isSuccess, isFalse);
      expect(state.value!.locationTitle, equals('Location Disabled'));
      expect(state.value!.errorMessage, contains('Location services are disabled'));
    });

    test('exception during fetch sets state to AsyncValue.error', () async {
      final fakeService = FakeLocationService()
        ..forcedException = Exception('GPS hardware error');

      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(sosLocationProvider, (_, __) {});
      addTearDown(sub.close);

      await pumpEventQueue();

      final state = container.read(sosLocationProvider);
      expect(state.hasError, isTrue);
      expect(state.error.toString(), contains('GPS hardware error'));
    });

    test('reset() resets state back to AsyncValue.loading', () async {
      final fakeService = FakeLocationService();
      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(sosLocationProvider, (_, __) {});
      addTearDown(sub.close);

      final notifier = container.read(sosLocationProvider.notifier);
      await pumpEventQueue();

      expect(container.read(sosLocationProvider).hasValue, isTrue);

      notifier.reset();
      expect(container.read(sosLocationProvider).isLoading, isTrue);
    });

    test('autoDispose clears state and recreates fresh notifier on new read', () async {
      final fakeService = FakeLocationService()
        ..forcedResult = const UserLocationResult(
          latitude: 0.0,
          longitude: 0.0,
          locationTitle: 'Permission Denied',
          fullAddress: 'Location permission was denied.',
          isSuccess: false,
          errorMessage: 'Permission denied.',
          locationState: LocationState.permissionDenied,
        );

      final container = ProviderContainer(
        overrides: [
          locationServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      // Listen to keep provider alive
      final sub1 = container.listen(sosLocationProvider, (_, __) {});
      await pumpEventQueue();

      // Verified failure state
      expect(container.read(sosLocationProvider).value!.isSuccess, isFalse);
      expect(fakeService.callCount, equals(1));

      // Close listener (simulates user navigating away from screen)
      sub1.close();
      await pumpEventQueue();

      // Change service result to success for the reopen visit
      fakeService.forcedResult = const UserLocationResult(
        latitude: 9.9312,
        longitude: 76.2673,
        locationTitle: 'Kochi',
        fullAddress: 'MG Road',
        isSuccess: true,
        locationState: LocationState.success,
      );

      // New listener (simulates user reopening SOS screen)
      final sub2 = container.listen(sosLocationProvider, (_, __) {});
      // Notice: Auto-disposed provider immediately initializes with loading
      expect(container.read(sosLocationProvider).isLoading, isTrue);

      await pumpEventQueue();
      // And now has new successful state, not the old error!
      expect(container.read(sosLocationProvider).value!.isSuccess, isTrue);
      expect(fakeService.callCount, equals(2));

      sub2.close();
    });
  });

  group('SosEmergencyScreen Widget Tests', () {
    testWidgets('renders loading state when fetching location', (tester) async {
      final fakeService = FakeLocationService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationServiceProvider.overrideWithValue(fakeService),
          ],
          child: const MaterialApp(
            home: SosEmergencyScreen(),
          ),
        ),
      );

      // Before pumpEventQueue completes, loading UI is shown
      expect(find.text('Fetching real GPS location...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
    });

    testWidgets('renders success state with address and View on Map button', (tester) async {
      final fakeService = FakeLocationService()
        ..forcedResult = const UserLocationResult(
          latitude: 9.9312,
          longitude: 76.2673,
          locationTitle: 'Kochi, Kerala',
          fullAddress: 'MG Road, Ernakulam, Kerala 682016',
          isSuccess: true,
          locationState: LocationState.success,
        );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationServiceProvider.overrideWithValue(fakeService),
          ],
          child: const MaterialApp(
            home: SosEmergencyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Kochi, Kerala'), findsOneWidget);
      expect(find.text('MG Road, Ernakulam, Kerala 682016'), findsOneWidget);
      expect(find.text('View on Map'), findsOneWidget);
      expect(find.text('RETRY'), findsNothing);
    });

    testWidgets('renders error card with RETRY button when location disabled / denied', (tester) async {
      final fakeService = FakeLocationService()
        ..forcedResult = const UserLocationResult(
          latitude: 0.0,
          longitude: 0.0,
          locationTitle: 'Location Disabled',
          fullAddress: 'Please turn on GPS location services on your device.',
          isSuccess: false,
          errorMessage: 'Location services are disabled on your device.',
          locationState: LocationState.serviceDisabled,
        );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationServiceProvider.overrideWithValue(fakeService),
          ],
          child: const MaterialApp(
            home: SosEmergencyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Location Disabled'), findsOneWidget);
      expect(find.text('Location services are disabled on your device.'), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);
      expect(find.text('View on Map'), findsNothing);

      // Tapping RETRY calls fetchLocation again
      fakeService.forcedResult = const UserLocationResult(
        latitude: 9.9312,
        longitude: 76.2673,
        locationTitle: 'Kochi, Kerala',
        fullAddress: 'MG Road, Ernakulam',
        isSuccess: true,
        locationState: LocationState.success,
      );

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(find.text('Kochi, Kerala'), findsOneWidget);
      expect(find.text('View on Map'), findsOneWidget);
      expect(find.text('RETRY'), findsNothing);
    });

    testWidgets('renders error card with RETRY button on AsyncValue.error', (tester) async {
      final fakeService = FakeLocationService()
        ..forcedException = Exception('Location timed out');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationServiceProvider.overrideWithValue(fakeService),
          ],
          child: const MaterialApp(
            home: SosEmergencyScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Location Error'), findsOneWidget);
      expect(find.textContaining('Location timed out'), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);
    });

    testWidgets('navigating away clears active SnackBar and reopening resets state', (tester) async {
      final fakeService = FakeLocationService()
        ..forcedResult = const UserLocationResult(
          latitude: 0.0,
          longitude: 0.0,
          locationTitle: 'Location Disabled',
          fullAddress: 'Please turn on GPS location services on your device.',
          isSuccess: false,
          errorMessage: 'Location services are disabled on your device.',
          locationState: LocationState.serviceDisabled,
        );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            locationServiceProvider.overrideWithValue(fakeService),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        ctx,
                        MaterialPageRoute(builder: (_) => const SosEmergencyScreen()),
                      );
                    },
                    child: const Text('Open SOS'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // 1. Open SOS screen
      await tester.tap(find.text('Open SOS'));
      await tester.pumpAndSettle();

      expect(find.text('Location Disabled'), findsOneWidget);

      // Trigger a SnackBar
      final scaffoldMessenger = ScaffoldMessenger.of(tester.element(find.byType(SosEmergencyScreen)));
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Test Error SnackBar')),
      );
      await tester.pump();
      expect(find.text('Test Error SnackBar'), findsOneWidget);

      // 2. Navigate away (pop SOS screen)
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Verify we are back on root screen and SnackBar is cleared!
      expect(find.text('Open SOS'), findsOneWidget);
      expect(find.text('Test Error SnackBar'), findsNothing);

      // 3. Set pending completer for second visit
      final completer = Completer<UserLocationResult>();
      fakeService.completer = completer;

      // Reopen SOS
      await tester.tap(find.text('Open SOS'));
      await tester.pump(); // Triggers onPressed -> Navigator.push
      await tester.pump(const Duration(milliseconds: 350)); // Completes route push transition

      // While fetch is pending, fresh loading state is shown and previous error is completely gone!
      expect(find.text('Fetching real GPS location...'), findsOneWidget);
      expect(find.text('Location Disabled'), findsNothing);

      // Now complete location fetch
      completer.complete(
        const UserLocationResult(
          latitude: 9.9312,
          longitude: 76.2673,
          locationTitle: 'Resolved Location',
          fullAddress: 'City Center',
          isSuccess: true,
          locationState: LocationState.success,
        ),
      );
      await tester.pumpAndSettle();

      // Completes successfully
      expect(find.text('Resolved Location'), findsOneWidget);
      expect(find.text('View on Map'), findsOneWidget);
    });
  });
}
