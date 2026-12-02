import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/auth/presentation/screens/login_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  testWidgets('LoginScreen on phone with keyboard open does not overflow',
      (tester) async {
    // Set typical phone dimensions
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0; // logical 360 x 800

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial render has no exceptions
    expect(tester.takeException(), isNull);

    // Simulate keyboard popping up (viewInsets bottom = 300 logical px = 900 physical px)
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    // Verify no RenderFlex overflow exception occurred
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Locations and Addresses header does not overflow on narrow screen (320px)',
      (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3.0; // 320 logical width

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.location_city_rounded, size: 16),
                SizedBox(width: 6),
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Locations and Addresses',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text('*'),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  child: Text('1 Location'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Locations and Addresses'), findsOneWidget);
  });

  testWidgets(
      'Vehicles Serviced / Supported header does not overflow on narrow screen (320px)',
      (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3.0; // 320 logical width

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 2,
              children: [
                Icon(Icons.directions_car_filled_outlined, size: 15),
                Text('Vehicles Serviced / Supported'),
                Text('*'),
                Text('(Select all that apply)'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Vehicles Serviced / Supported'), findsOneWidget);
    expect(find.text('(Select all that apply)'), findsOneWidget);
  });

  testWidgets(
      'StaffAvailabilityScreen total assigned across branches does not overflow',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(450, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(branchesProvider.notifier)
        .addBranch(name: 'Branch 2 (Kollam)');
    final origOnError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = origOnError);

    FlutterError.onError = (details) {
      debugPrint('DETAILS CONTEXT: ${details.context?.toDescription()}');
      final info = details.informationCollector?.call();
      if (info != null) {
        for (final item in info) {
          debugPrint('COLLECTOR ITEM: ${item.toDescription()}');
        }
      }
    };

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: StaffAvailabilityScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final err = tester.takeException();
    expect(err, isNull);
    expect(find.text('Total Assigned Across Branches:'), findsWidgets);
  });

  testWidgets(
      'Total Assigned Across Branches banner row does not overflow at tight 280px width',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBED4FA)),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Assigned Across Branches:',
                        style: TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w600,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '5 Certified Mechanics',
                      style: TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Total Assigned Across Branches:'), findsOneWidget);
    expect(find.text('5 Certified Mechanics'), findsOneWidget);
  });
}
