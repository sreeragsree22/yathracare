import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/business_availability_callout.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/edit_service_dialog.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/service_card_item.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/verification_pending_dialog.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';

class MockUnapprovedDashboardRepository extends MockDashboardRepository {
  @override
  Future<List<ServiceItemModel>> getServices() async =>
      const <ServiceItemModel>[
        ServiceItemModel(
          id: 's1',
          name: 'TyreHub Auto Care',
          category: 'Workshop',
          location: 'Kovalam, Trivandrum',
          isApproved: false,
          isAvailable: false,
        ),
      ];
}

void main() {
  group('Provider Dashboard Widget & Flow Tests', () {
    testWidgets(
        'Shows Verification Pending dialog when NO services are approved',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider
                .overrideWithValue(MockUnapprovedDashboardRepository()),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verification Pending dialog is displayed
      expect(find.text('Verification Pending!'), findsOneWidget);
      expect(
        find.text(
            'Your account has been created successfully. It will be activated once our admin team verifies and approves your details.'),
        findsOneWidget,
      );
      expect(find.byType(VerificationPendingDialog), findsOneWidget);
    });

    testWidgets(
        'Shows full functional Dashboard UI when at least one service is approved',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Main dashboard elements from Screenshot 1
      expect(find.textContaining('Hello, Auto Care Hub'), findsOneWidget);
      expect(find.text('Total Services'), findsOneWidget);
      expect(find.text('Active Services'), findsOneWidget);
      expect(find.text('Pending Approval'), findsOneWidget);
      expect(find.text('Avg. Rating'), findsOneWidget);
      expect(find.text('Service Rewards'), findsOneWidget);
      expect(find.textContaining('Your Services'), findsOneWidget);
      expect(find.text('Add New Service'), findsOneWidget);

      // Verification Pending modal is NOT shown when approved
      expect(find.byType(VerificationPendingDialog), findsNothing);
    });

    testWidgets(
        'ServiceCardItem displays details and triggers Edit & Delete callbacks when showActions is true',
        (tester) async {
      bool editCalled = false;
      bool deleteCalled = false;

      const service = ServiceItemModel(
        id: 's_test',
        name: 'Speedy Tyre Care',
        category: 'Workshop',
        location: 'MG Road, Kochi',
        isApproved: true,
        isAvailable: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceCardItem(
              service: service,
              showActions: true,
              onEdit: () => editCalled = true,
              onDelete: () => deleteCalled = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Speedy Tyre Care'), findsOneWidget);
      expect(find.text('Workshop'), findsOneWidget);
      expect(find.text('MG Road, Kochi'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);

      // Tap Edit icon
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pump();
      expect(editCalled, isTrue);

      // Tap Delete icon
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      expect(deleteCalled, isTrue);
    });

    testWidgets(
        'ServiceCardItem on Dashboard has NO Edit/Delete buttons and is clickable via onTap',
        (tester) async {
      bool tapCalled = false;

      const service = ServiceItemModel(
        id: 's_test',
        name: 'Speedy Tyre Care',
        category: 'Workshop',
        location: 'MG Road, Kochi',
        isApproved: true,
        isAvailable: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServiceCardItem(
              service: service,
              onTap: () => tapCalled = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Must NOT find edit or delete icons
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);

      // Tap the card
      await tester.tap(find.text('Speedy Tyre Care'));
      await tester.pump();
      expect(tapCalled, isTrue);
    });

    testWidgets(
        'DeleteConfirmationDialog shows confirmation message and returns true on confirm',
        (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await DeleteConfirmationDialog.show(context,
                      serviceName: 'TyreHub Auto Care');
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Service?'), findsOneWidget);
      expect(
          find.textContaining(
              'Are you sure you want to delete "TyreHub Auto Care"?'),
          findsOneWidget);

      // Tap Delete in dialog
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets(
        'EditServiceDialog allows editing name, availability and saving',
        (tester) async {
      ServiceItemModel? updatedResult;

      const initialService = ServiceItemModel(
        id: 's100',
        name: 'Original Service',
        category: 'Workshop',
        location: 'Trivandrum',
        isAvailable: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  updatedResult = await EditServiceDialog.show(context,
                      service: initialService);
                },
                child: const Text('Edit Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Edit Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Service'), findsOneWidget);
      expect(find.text('Original Service'), findsOneWidget);

      // Update name text
      await tester.enterText(find.widgetWithText(TextField, 'Original Service'),
          'Updated Auto Garage');
      await tester.pump();

      // Tap Save Changes
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(updatedResult, isNotNull);
      expect(updatedResult!.name, 'Updated Auto Garage');
    });

    testWidgets(
        'Bottom navigation switches to Customer Reviews tab (Screenshot 3)',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap Reviews tab in bottom bar
      await tester.tap(find.text('Reviews'));
      await tester.pumpAndSettle();

      // Review UI elements from Screenshot 3
      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.text('See what customers say about your service.'),
          findsOneWidget);
      expect(find.text('Based on 128 reviews'), findsOneWidget);
      expect(find.text('All(128)'), findsOneWidget);
      expect(find.text('5 Star'), findsOneWidget);
      expect(find.text('4 Star'), findsOneWidget);
      expect(find.text('Recent'), findsOneWidget);
    });

    testWidgets('Add New Service button navigates to businessType route',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? navigatedRoute;

      await tester.pumpWidget(
        ProviderScope(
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

      // Tap "+ Add New Service"
      await tester.tap(find.text('Add New Service'));
      await tester.pumpAndSettle();

      expect(navigatedRoute, AppRouter.businessType);
    });

    testWidgets(
        'BusinessAvailabilityCallout appears on top near toggle button and can turn on or dismiss',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      BusinessAvailabilityCallout.debugForceShow = true;
      addTearDown(() => BusinessAvailabilityCallout.debugForceShow = null);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            providerOnlineStatusProvider.overrideWith((ref) => false),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Small dialogue box appears on top
      expect(find.byType(BusinessAvailabilityCallout), findsOneWidget);
      expect(find.text('Availability Status'), findsOneWidget);
      expect(find.text('Turn ON'), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);

      // Tap Turn ON
      await tester.tap(find.text('Turn ON'));
      await tester.pumpAndSettle();

      // Dialogue box dismissed
      expect(find.byType(BusinessAvailabilityCallout), findsNothing);
    });
  });
}
