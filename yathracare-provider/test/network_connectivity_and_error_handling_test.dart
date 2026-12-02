import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/dashboard/data/dashboard_repository.dart';
import 'package:yathracare_provider/features/dashboard/data/models/delete_service_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_response_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_dashboard_summary_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/provider_review_model.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';

class MockTestDashboardRepository implements DashboardRepository {
  MockTestDashboardRepository({this.onGetDashboard});

  Future<ProviderDashboardResponse> Function({bool forceRefresh})? onGetDashboard;

  @override
  void clearCache() {}

  @override
  Future<ProviderDashboardResponse> getDashboard({
    String? serviceId,
    String? serviceName,
    String? category,
    String? branchId,
    String? filter,
    bool forceRefresh = false,
  }) async {
    if (onGetDashboard != null) {
      return onGetDashboard!(forceRefresh: forceRefresh);
    }
    return const ProviderDashboardResponse(
      success: true,
      message: 'Success',
      data: ProviderDashboardData(
        servicesSummary: ServicesSummaryModel(items: []),
      ),
    );
  }

  @override
  Future<List<ServiceItemModel>> getServices() async => const [];

  @override
  Future<ServiceItemModel> addService(ServiceItemModel service) async => service;

  @override
  Future<ServiceItemModel> updateService(ServiceItemModel service) async => service;

  @override
  Future<DeleteServiceResponse> deleteService(String serviceId, {String? categorySlug, String? branchId}) async =>
      const DeleteServiceResponse(success: true, message: 'Deleted');

  @override
  Future<List<ProviderReviewModel>> getReviews() async => const [];

  @override
  Future<ProviderDashboardSummaryModel> getDashboardSummary() async =>
      const ProviderDashboardSummaryModel(providerName: 'Auto Hub');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NetworkErrorHandler Unit Tests', () {
    test('1. Detects DioExceptionType.connectionError and returns required message', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/api/test'),
        type: DioExceptionType.connectionError,
        message: 'The connection errored: host unreachable',
      );

      expect(NetworkErrorHandler.isNoInternetError(dioError), isTrue);
      expect(
        NetworkErrorHandler.extractErrorMessage(dioError),
        equals('No internet connection. Please turn on Wi-Fi or mobile data and try again.'),
      );
    });

    test('2. Detects SocketException / DNS lookup failure and returns required message', () {
      const socketError = SocketException("Failed host lookup: 'api.yathracare.com'");
      final dioUnknownError = DioException(
        requestOptions: RequestOptions(path: '/api/test'),
        type: DioExceptionType.unknown,
        error: socketError,
      );

      expect(NetworkErrorHandler.isNoInternetError(socketError), isTrue);
      expect(NetworkErrorHandler.isNoInternetError(dioUnknownError), isTrue);
      expect(
        NetworkErrorHandler.extractErrorMessage(dioUnknownError),
        equals('No internet connection. Please turn on Wi-Fi or mobile data and try again.'),
      );
    });

    test('3. Detects Connection Timeout and returns required message', () {
      final timeoutError = DioException(
        requestOptions: RequestOptions(path: '/api/test'),
        type: DioExceptionType.connectionTimeout,
      );

      expect(NetworkErrorHandler.isNoInternetError(timeoutError), isTrue);
      expect(
        NetworkErrorHandler.extractErrorMessage(timeoutError),
        equals('No internet connection. Please turn on Wi-Fi or mobile data and try again.'),
      );
    });

    test('4. Distinguishes HTTP 401 and 500 errors from network offline', () {
      final error401 = DioException(
        requestOptions: RequestOptions(path: '/api/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/test'),
          statusCode: 401,
          data: {'message': 'Unauthenticated.'},
        ),
      );

      final error500 = DioException(
        requestOptions: RequestOptions(path: '/api/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/test'),
          statusCode: 500,
          data: {'message': 'Internal server error.'},
        ),
      );

      expect(NetworkErrorHandler.isNoInternetError(error401), isFalse);
      expect(NetworkErrorHandler.isNoInternetError(error500), isFalse);
      expect(NetworkErrorHandler.extractErrorMessage(error401), equals('Unauthenticated.'));
      expect(NetworkErrorHandler.extractErrorMessage(error500), equals('Internal server error.'));
    });
  });

  group('Scenario 1 to 7: Provider Dashboard Network & Error Handling Widget Tests', () {
    testWidgets('Scenario 1: Internet enabled and API returns records', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const sampleService = ServiceItemModel(
        id: 'serv_1',
        name: 'Brake Repair',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'Kochi',
        branchId: 'branch_1',
        isApproved: true,
      );

      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          return const ProviderDashboardResponse(
            success: true,
            message: 'Loaded successfully',
            data: ProviderDashboardData(
              servicesSummary: ServicesSummaryModel(
                counts: ServicesCountsModel(all: 1, active: 1, pending: 0),
                items: [sampleService],
              ),
            ),
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Brake Repair'), findsOneWidget);
      expect(find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'), findsNothing);
      expect(find.text('No services found under "all"'), findsNothing);
    });

    testWidgets('Scenario 2: Internet disabled before opening the app shows offline message and Retry', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          return const ProviderDashboardResponse(
            success: false,
            message: 'No internet connection. Please turn on Wi-Fi or mobile data and try again.',
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Must display offline message
      expect(
        find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'),
        findsOneWidget,
      );
      // Must provide Retry button
      expect(find.text('Retry'), findsOneWidget);
      // Must NOT display "No services found"
      expect(find.text('No services found under "all"'), findsNothing);
      // Must NOT display blurred VerificationPendingDialog
      expect(find.text('Verification Pending'), findsNothing);
    });

    testWidgets('Scenario 3: Internet disabled after records have loaded preserves data and shows offline banner', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      bool isOnline = true;
      const sampleService = ServiceItemModel(
        id: 'serv_1',
        name: 'Periodic Maintenance',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'Kochi',
        branchId: 'branch_1',
        isApproved: true,
      );

      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          if (isOnline) {
            return const ProviderDashboardResponse(
              success: true,
              message: 'Loaded',
              data: ProviderDashboardData(
                servicesSummary: ServicesSummaryModel(
                  counts: ServicesCountsModel(all: 1, active: 1, pending: 0),
                  items: [sampleService],
                ),
              ),
            );
          } else {
            return const ProviderDashboardResponse(
              success: false,
              message: 'No internet connection. Please turn on Wi-Fi or mobile data and try again.',
            );
          }
        },
      );

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              return const MaterialApp(
                home: ProviderDashboardScreen(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Periodic Maintenance'), findsOneWidget);

      // Now disable network and trigger refresh
      isOnline = false;
      await capturedRef.read(dashboardServicesProvider.notifier).loadServices(forceRefresh: true);
      await tester.pumpAndSettle();

      // Previously loaded service MUST still be visible (not cleared!)
      expect(find.text('Periodic Maintenance'), findsOneWidget);
      // Offline warning banner MUST be displayed
      expect(
        find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('Scenario 5: Internet restored after a failed request refreshes data cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      bool isOnline = false;
      const sampleService = ServiceItemModel(
        id: 'serv_10',
        name: 'AC Gas Refill',
        category: 'Workshop',
        categorySlug: 'workshop',
        location: 'Kochi',
        branchId: 'branch_1',
        isApproved: true,
      );

      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          if (!isOnline) {
            return const ProviderDashboardResponse(
              success: false,
              message: 'No internet connection. Please turn on Wi-Fi or mobile data and try again.',
            );
          } else {
            return const ProviderDashboardResponse(
              success: true,
              message: 'Success',
              data: ProviderDashboardData(
                servicesSummary: ServicesSummaryModel(
                  counts: ServicesCountsModel(all: 1, active: 1, pending: 0),
                  items: [sampleService],
                ),
              ),
            );
          }
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'), findsOneWidget);

      // Restore internet and tap Retry
      isOnline = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('AC Gas Refill'), findsOneWidget);
      expect(find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'), findsNothing);
    });

    testWidgets('Scenario 6: API returns HTTP 200 with genuinely empty records displays empty state without error', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          return const ProviderDashboardResponse(
            success: true,
            message: 'Dashboard fetched successfully',
            data: ProviderDashboardData(
              servicesSummary: ServicesSummaryModel(
                counts: ServicesCountsModel(all: 0, active: 0, pending: 0),
                items: [],
              ),
            ),
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show genuine empty state, NOT network error
      expect(find.text('No services found under "all"'), findsOneWidget);
      expect(find.text('No internet connection. Please turn on Wi-Fi or mobile data and try again.'), findsNothing);
    });

    testWidgets('Scenario 7: API returns HTTP 500 error display', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final mockRepo = MockTestDashboardRepository(
        onGetDashboard: ({bool forceRefresh = false}) async {
          return const ProviderDashboardResponse(
            success: false,
            message: 'Server encountered an error. Please try again later.',
          );
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: const MaterialApp(
            home: ProviderDashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Server encountered an error. Please try again later.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No services found under "all"'), findsNothing);
    });
  });
}
