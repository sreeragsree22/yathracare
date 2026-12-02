import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/branch_details/presentation/screens/branch_details_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/presentation/widgets/branch_card_item.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  const sampleBranchJson = {
    'id': 'branch_1792757021_504',
    'name': 'Main Branch',
    'address': '123, MG Road, Kochi, Kerala- 682016',
    'landmark': 'Near Metro Station',
    'latitude': 9.9312,
    'longitude': 76.2673,
    'contact_number': '7559811652',
    'whatsapp_number': '7559811652',
    'working_days': 'Mon-Sun',
    'working_hours': '09:00 AM - 06:00 PM',
    'is_primary': false,
    'enabled_service_category_ids': ['accessories'],
    'is_document_verified': false,
    'status': 'ACTIVE',
    'created_at': '2026-10-23T12:03:41.000000Z',
    'updated_at': '2026-10-31T07:50:08.000000Z',
  };

  group('Individual Branch Details API - Endpoint & Model Tests', () {
    test('ApiEndpoints.branchDetails formats the exact GET endpoint with branch_id', () {
      const branchId = 'branch_1792757021_504';
      final endpoint = ApiEndpoints.branchDetails(branchId);
      expect(endpoint, equals('/provider/branches/branch_1792757021_504'));
    });

    test('BranchModel.fromJson safely parses the sample API response', () {
      final branch = BranchModel.fromJson(sampleBranchJson);

      expect(branch.id, equals('branch_1792757021_504'));
      expect(branch.name, equals('Main Branch'));
      expect(branch.address, equals('123, MG Road, Kochi, Kerala- 682016'));
      expect(branch.landmark, equals('Near Metro Station'));
      expect(branch.latitude, equals(9.9312));
      expect(branch.longitude, equals(76.2673));
      expect(branch.contactNumber, equals('7559811652'));
      expect(branch.whatsappNumber, equals('7559811652'));
      expect(branch.workingDays, equals('Mon-Sun'));
      expect(branch.workingHours, equals('09:00 AM - 06:00 PM'));
      expect(branch.isPrimary, isFalse);
      expect(branch.enabledServiceCategoryIds, contains('accessories'));
      expect(branch.isDocumentVerified, isFalse);
      expect(branch.status, equals('ACTIVE'));
      expect(branch.createdAt, equals('2026-10-23T12:03:41.000000Z'));
      expect(branch.updatedAt, equals('2026-10-31T07:50:08.000000Z'));
    });

    test('BranchModel.fromJson safely handles nulls, string coordinates, and integer booleans', () {
      final json = <String, dynamic>{
        'id': 'branch_999',
        'name': 'North Branch',
        'address': 'Kaloor, Kochi',
        'landmark': null,
        'latitude': '10.0123',
        'longitude': '76.3456',
        'contact_number': null,
        'whatsapp_number': null,
        'working_days': null,
        'working_hours': null,
        'is_primary': 1,
        'enabled_service_category_ids': null,
        'is_document_verified': 1,
        'status': null,
      };

      final branch = BranchModel.fromJson(json);

      expect(branch.id, equals('branch_999'));
      expect(branch.name, equals('North Branch'));
      expect(branch.address, equals('Kaloor, Kochi'));
      expect(branch.landmark, isEmpty);
      expect(branch.latitude, equals(10.0123));
      expect(branch.longitude, equals(76.3456));
      expect(branch.contactNumber, isEmpty);
      expect(branch.whatsappNumber, isEmpty);
      expect(branch.isPrimary, isTrue);
      expect(branch.isDocumentVerified, isTrue);
      expect(branch.enabledServiceCategoryIds, isEmpty);
    });
  });

  group('BranchRepository.getBranchDetails Integration Tests', () {
    test('getBranchDetails fetches branch data from GET /provider/branches/{branch_id}', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.method == 'GET' &&
                options.path == '/provider/branches/branch_1792757021_504') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'message': 'Branch retrieved successfully',
                    'data': sampleBranchJson,
                  },
                ),
              );
            }
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 404,
                  data: {'message': 'Branch not found'},
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final branch = await repo.getBranchDetails('branch_1792757021_504');

      expect(branch, isNotNull);
      expect(branch!.id, equals('branch_1792757021_504'));
      expect(branch.name, equals('Main Branch'));
      expect(branch.enabledServiceCategoryIds, contains('accessories'));
    });

    test('getBranchDetails throws meaningful exception on DioException 404 or network error', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 404,
                  data: {'message': 'Branch not found on server'},
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);

      expect(
        () => repo.getBranchDetails('non_existent_branch'),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Branch not found on server'),
        )),
      );
    });
  });

  group('BranchDetailsScreen Widget & UI Tests', () {
    testWidgets('renders all 9 required branch information fields correctly', (tester) async {
      final testBranch = BranchModel.fromJson(sampleBranchJson);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchDetailsProvider('branch_1792757021_504').overrideWith(
              (ref) async => testBranch,
            ),
          ],
          child: const MaterialApp(
            home: BranchDetailsScreen(
              branchId: 'branch_1792757021_504',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Branch Name & Title
      expect(find.text('Branch Details'), findsOneWidget);
      expect(find.text('Main Branch'), findsOneWidget);
      expect(find.text('ID: branch_1792757021_504'), findsOneWidget);

      // 2. Status, Primary, & Document Verification Badges
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.text('Sub Branch'), findsOneWidget);
      expect(find.text('Pending Verification'), findsOneWidget);

      // 3. Location Details (Address, Landmark, Coordinates)
      expect(find.text('Location & Address'), findsOneWidget);
      expect(find.text('123, MG Road, Kochi, Kerala- 682016'), findsOneWidget);
      expect(find.text('Near Metro Station'), findsOneWidget);
      expect(find.text('9.9312, 76.2673'), findsOneWidget);

      // 4. Contact Information
      expect(find.text('Contact Information'), findsOneWidget);
      expect(find.text('7559811652'), findsNWidgets(2)); // Phone and WhatsApp

      // 5. Operating Hours
      expect(find.text('Working Days & Hours'), findsOneWidget);
      expect(find.text('Mon-Sun'), findsOneWidget);
      expect(find.text('09:00 AM - 06:00 PM'), findsOneWidget);

      // 6. Enabled Service Categories
      expect(find.text('Enabled Service Categories (1)'), findsOneWidget);
      expect(find.text('Accessories'), findsOneWidget);
    });

    testWidgets('displays loading state and does NOT show data from another branch', (tester) async {
      final completer = Completer<BranchModel>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchDetailsProvider('branch_loading').overrideWith(
              (ref) => completer.future,
            ),
          ],
          child: const MaterialApp(
            home: BranchDetailsScreen(
              branchId: 'branch_loading',
            ),
          ),
        ),
      );

      // Pump 1 frame to build loading state
      await tester.pump();

      // Should show progress indicator and loading text
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading branch details...'), findsOneWidget);

      // Must NOT display details from another branch
      expect(find.text('Main Branch'), findsNothing);
      expect(find.text('123, MG Road, Kochi, Kerala- 682016'), findsNothing);

      // Complete future before ending test to clean up
      completer.complete(BranchModel.fromJson(sampleBranchJson));
      await tester.pumpAndSettle();
    });

    testWidgets('displays error state with retry button when request fails', (tester) async {
      int fetchAttempts = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchDetailsProvider('branch_error').overrideWith(
              (ref) async {
                fetchAttempts++;
                if (fetchAttempts == 1) {
                  throw Exception('Network connection timed out');
                }
                return BranchModel.fromJson(sampleBranchJson);
              },
            ),
          ],
          child: const MaterialApp(
            home: BranchDetailsScreen(
              branchId: 'branch_error',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Error state display
      expect(find.text('Failed to load branch details'), findsOneWidget);
      expect(find.text('Network connection timed out'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Tap Retry button
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // After retry, successful branch data is shown
      expect(fetchAttempts, equals(2));
      expect(find.text('Main Branch'), findsOneWidget);
    });
  });

  group('Dashboard Branch Card Navigation Test', () {
    testWidgets('tapping branch card on dashboard navigates to AppRouter.branchDetails', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockBranch = BranchModel.fromJson(sampleBranchJson);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(
              () => _MockBranchesNotifier([mockBranch]),
            ),
            branchDetailsProvider('branch_1792757021_504').overrideWith(
              (ref) async => mockBranch,
            ),
          ],
          child: const MaterialApp(
            onGenerateRoute: AppRouter.generateRoute,
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find BranchCardItem on dashboard
      final branchCard = find.byType(BranchCardItem);
      expect(branchCard, findsWidgets);

      // Tap the branch card
      await tester.tap(branchCard.first);
      await tester.pumpAndSettle();

      // Should open BranchDetailsScreen
      expect(find.byType(BranchDetailsScreen), findsOneWidget);
      expect(find.text('Main Branch'), findsOneWidget);
      expect(find.text('ID: branch_1792757021_504'), findsOneWidget);
    });
  });
}

class _MockBranchesNotifier extends BranchListNotifier {
  _MockBranchesNotifier(this._initial);
  final List<BranchModel> _initial;

  @override
  List<BranchModel> build() => _initial;
}
