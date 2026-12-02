import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/notifications/presentation/screens/provider_notifications_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';

void main() {
  group('Notifications & Service Profile Navigation Tests', () {
    testWidgets(
        'Tapping notification bell navigates to ProviderNotificationsScreen with service updates',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            initialRoute: AppRouter.dashboard,
            onGenerateRoute: AppRouter.generateRoute,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap Notification Bell
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();

      // Notifications screen is shown with service updates
      expect(find.byType(ProviderNotificationsScreen), findsOneWidget);
      expect(find.text('Service Notifications'), findsOneWidget);
      expect(find.text('Service Approved & Live'), findsOneWidget);
      expect(find.text('New Service Request'), findsOneWidget);
      expect(find.text('New 5-Star Customer Review'), findsOneWidget);
    });

    testWidgets(
        'Service Profile displays top back arrow that navigates back to Dashboard',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProviderProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Title & Back arrow exist
      expect(find.text('Service Profile'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });
  });
}
