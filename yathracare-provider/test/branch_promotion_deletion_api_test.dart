import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/branch_details/presentation/screens/branch_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  const samplePromoteBackendJson = {
    "success": true,
    "message": "Primary branch updated successfully",
    "data": {
      "id": "branch_1792757021_504",
      "name": "Main Branch",
      "address": "123, MG Road, Kochi, Kerala- 682016",
      "landmark": "",
      "latitude": 9.9312,
      "longitude": 76.2673,
      "contact_number": "7559811652",
      "whatsapp_number": "7559811652",
      "working_days": "Mon-Sun",
      "working_hours": "09:00 AM - 06:00 PM",
      "is_primary": true,
      "enabled_service_category_ids": ["ambulance"],
      "is_document_verified": false,
      "status": "ACTIVE",
      "created_at": "2026-10-23T12:03:41.000000Z",
      "updated_at": "2026-11-03T05:16:32.000000Z"
    }
  };

  const sampleDeleteBackendJson = {
    "success": true,
    "message": "Branch deleted successfully"
  };

  group('Branch Promotion & Deletion - Endpoints & Models', () {
    test('ApiEndpoints format promote and delete endpoints correctly', () {
      const branchId = 'branch_1792757021_504';
      expect(
        ApiEndpoints.promoteBranch(branchId),
        equals('/provider/branches/branch_1792757021_504/primary'),
      );
      expect(
        ApiEndpoints.deleteBranch(branchId),
        equals('/provider/branches/branch_1792757021_504'),
      );
    });

    test('PromoteBranchResponse parses backend success response accurately', () {
      final response =
          PromoteBranchResponse.fromJson(samplePromoteBackendJson);

      expect(response.success, isTrue);
      expect(response.message, equals('Primary branch updated successfully'));
      expect(response.branch, isNotNull);
      expect(response.branch!.id, equals('branch_1792757021_504'));
      expect(response.branch!.isPrimary, isTrue);
      expect(response.branch!.status, equals('ACTIVE'));
      expect(response.branch!.enabledServiceCategoryIds, contains('ambulance'));
    });

    test('PromoteBranchResponse handles failure response with errors', () {
      final failJson = {
        "success": false,
        "message": "Branch promotion failed",
        "errors": {
          "branch_id": ["Branch not found or inactive"]
        }
      };

      final response = PromoteBranchResponse.fromJson(failJson);

      expect(response.success, isFalse);
      expect(response.message, equals('Branch promotion failed'));
      expect(response.branch, isNull);
      expect(response.errors, isNotNull);
      expect(response.errors!['branch_id'], contains('Branch not found or inactive'));
    });

    test('DeleteBranchResponse parses backend success and failure responses', () {
      final successResp =
          DeleteBranchResponse.fromJson(sampleDeleteBackendJson);
      expect(successResp.success, isTrue);
      expect(successResp.message, equals('Branch deleted successfully'));

      final failResp = DeleteBranchResponse.fromJson({
        "success": false,
        "message": "Cannot delete primary branch",
      });
      expect(failResp.success, isFalse);
      expect(failResp.message, equals('Cannot delete primary branch'));
    });
  });

  group('BranchRepositoryImpl - Promotion & Deletion API Calls', () {
    test('promoteBranch sends POST to /provider/branches/{id}/primary with no body', () async {
      final dio = Dio();
      String? recordedMethod;
      String? recordedPath;
      dynamic recordedData;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            recordedMethod = options.method;
            recordedPath = options.path;
            recordedData = options.data;

            if (options.method == 'POST' &&
                options.path ==
                    '/provider/branches/branch_1792757021_504/primary') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: samplePromoteBackendJson,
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
      final response =
          await repo.promoteBranch('branch_1792757021_504');

      expect(recordedMethod, equals('POST'));
      expect(recordedPath,
          equals('/provider/branches/branch_1792757021_504/primary'));
      expect(recordedData, isNull);
      expect(response.success, isTrue);
      expect(response.message, equals('Primary branch updated successfully'));
      expect(response.branch?.id, equals('branch_1792757021_504'));
      expect(response.branch?.isPrimary, isTrue);
    });

    test('promoteBranch handles Dio error gracefully', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    'message': 'Cannot promote this branch',
                    'errors': {
                      'status': ['Branch is suspended']
                    }
                  },
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final response = await repo.promoteBranch('branch_invalid');

      expect(response.success, isFalse);
      expect(response.message, equals('Cannot promote this branch'));
      expect(response.errors?['status'], contains('Branch is suspended'));
    });

    test('deleteBranch sends DELETE to /provider/branches/{id} with no body', () async {
      final dio = Dio();
      String? recordedMethod;
      String? recordedPath;
      dynamic recordedData;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            recordedMethod = options.method;
            recordedPath = options.path;
            recordedData = options.data;

            if (options.method == 'DELETE' &&
                options.path ==
                    '/provider/branches/sub_branch_2') {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: sampleDeleteBackendJson,
                ),
              );
            }
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 400,
                  data: {'message': 'Branch cannot be deleted'},
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final response = await repo.deleteBranch('sub_branch_2');

      expect(recordedMethod, equals('DELETE'));
      expect(recordedPath, equals('/provider/branches/sub_branch_2'));
      expect(recordedData, isNull);
      expect(response.success, isTrue);
      expect(response.message, equals('Branch deleted successfully'));
    });

    test('deleteBranch handles Dio error gracefully', () async {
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
                  data: {'message': 'Branch not found'},
                ),
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final response = await repo.deleteBranch('sub_branch_nonexistent');

      expect(response.success, isFalse);
      expect(response.message, equals('Branch not found'));
    });
  });

  group('BranchListNotifier - Promotion & Deletion State Management', () {
    test('promoteBranch updates promoted branch to primary and demotes previous primary', () async {
      final container = ProviderContainer();

      final initialBranches = [
        const BranchModel(
          id: 'branch_hq',
          name: 'HQ Branch',
          address: 'Kaloor, Kochi',
          contactNumber: '9876543210',
          whatsappNumber: '9876543210',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: true,
        ),
        const BranchModel(
          id: 'branch_sub_1',
          name: 'Sub Branch 1',
          address: 'Edapally, Kochi',
          contactNumber: '9876543211',
          whatsappNumber: '9876543211',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: false,
        ),
      ];

      container.read(branchesProvider.notifier).setBranches(initialBranches);

      final mockRepo = _MockBranchRepo(
        onPromote: (id) async => PromoteBranchResponse(
          success: true,
          message: 'Primary branch updated successfully',
          branch: initialBranches[1].copyWith(isPrimary: true),
        ),
      );

      final res = await container
          .read(branchesProvider.notifier)
          .promoteBranch('branch_sub_1', repository: mockRepo);

      expect(res.success, isTrue);

      final currentBranches = container.read(branchesProvider);
      final subBranch =
          currentBranches.firstWhere((b) => b.id == 'branch_sub_1');
      final oldPrimary =
          currentBranches.firstWhere((b) => b.id == 'branch_hq');

      expect(subBranch.isPrimary, isTrue);
      expect(oldPrimary.isPrimary, isFalse);
    });

    test('deleteBranch calls API and updates remaining branches, reassigning primary', () async {
      final container = ProviderContainer();

      final initialBranches = [
        const BranchModel(
          id: 'branch_primary',
          name: 'Primary Branch',
          address: 'MG Road, Kochi',
          contactNumber: '9876543210',
          whatsappNumber: '9876543210',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: true,
        ),
        const BranchModel(
          id: 'branch_sub',
          name: 'Sub Branch',
          address: 'Aluva, Kochi',
          contactNumber: '9876543211',
          whatsappNumber: '9876543211',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: false,
        ),
      ];

      container.read(branchesProvider.notifier).setBranches(initialBranches);

      bool apiCalled = false;
      final mockRepo = _MockBranchRepo(
        onDelete: (id) async {
          apiCalled = true;
          return const DeleteBranchResponse(
            success: true,
            message: 'Branch deleted successfully',
            remainingBranches: [
              BranchModel(
                id: 'branch_sub',
                name: 'Sub Branch',
                address: 'Aluva, Kochi',
                isPrimary: true, // Backend reassigns primary
              ),
            ],
          );
        },
      );

      final res = await container
          .read(branchesProvider.notifier)
          .deleteBranch('branch_primary', repository: mockRepo);

      expect(res.success, isTrue);
      expect(apiCalled, isTrue);
      expect(container.read(branchesProvider).length, equals(1));
      expect(container.read(branchesProvider).first.id, equals('branch_sub'));
      expect(container.read(branchesProvider).first.isPrimary, isTrue);
    });

    test('deleteBranch removes branch on success and preserves branch on API failure', () async {
      final container = ProviderContainer();

      final initialBranches = [
        const BranchModel(
          id: 'branch_primary',
          name: 'Primary Branch',
          address: 'MG Road, Kochi',
          contactNumber: '9876543210',
          whatsappNumber: '9876543210',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: true,
        ),
        const BranchModel(
          id: 'branch_sub',
          name: 'Sub Branch',
          address: 'Aluva, Kochi',
          contactNumber: '9876543211',
          whatsappNumber: '9876543211',
          workingDays: 'Mon-Sun',
          workingHours: '09:00 AM - 06:00 PM',
          isPrimary: false,
        ),
      ];

      container.read(branchesProvider.notifier).setBranches(initialBranches);

      // 1. Failure case
      final failRepo = _MockBranchRepo(
        onDelete: (id) async => const DeleteBranchResponse(
          success: false,
          message: 'Server error deleting branch',
        ),
      );

      final failRes = await container
          .read(branchesProvider.notifier)
          .deleteBranch('branch_sub', repository: failRepo);

      expect(failRes.success, isFalse);
      expect(container.read(branchesProvider).length, equals(2));
      expect(
        container.read(branchesProvider).any((b) => b.id == 'branch_sub'),
        isTrue,
      );

      // 2. Success case
      final successRepo = _MockBranchRepo(
        onDelete: (id) async => const DeleteBranchResponse(
          success: true,
          message: 'Branch deleted successfully',
        ),
      );

      final successRes = await container
          .read(branchesProvider.notifier)
          .deleteBranch('branch_sub', repository: successRepo);

      expect(successRes.success, isTrue);
      expect(container.read(branchesProvider).length, equals(1));
      expect(
        container.read(branchesProvider).any((b) => b.id == 'branch_sub'),
        isFalse,
      );
    });
  });

  group('BranchDetailsScreen - UI Actions & Guards', () {
    testWidgets('shows HQ badge and no delete button when viewing primary branch',
        (tester) async {
      const primaryBranch = BranchModel(
        id: 'primary_1',
        name: 'Main HQ Branch',
        address: '123 MG Road, Kochi',
        contactNumber: '9876543210',
        whatsappNumber: '9876543210',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 06:00 PM',
        isPrimary: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchDetailsProvider('primary_1')
                .overrideWith((ref) => primaryBranch),
          ],
          child: const MaterialApp(
            home: BranchDetailsScreen(branchId: 'primary_1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Main HQ Branch'), findsOneWidget);
      expect(find.text('Primary Headquarters Branch'), findsOneWidget);
      // Promote and Delete buttons should NOT exist for primary branch
      expect(find.byKey(const Key('promoteBranchButton')), findsNothing);
      expect(find.byKey(const Key('deleteBranchButton')), findsNothing);
    });

    testWidgets('shows Promote and Delete buttons for sub-branch, opens delete dialog',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const subBranch = BranchModel(
        id: 'sub_1',
        name: 'Vyttila Sub-Branch',
        address: '456 Vyttila, Kochi',
        contactNumber: '9876543211',
        whatsappNumber: '9876543211',
        workingDays: 'Mon-Sun',
        workingHours: '09:00 AM - 06:00 PM',
        isPrimary: false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchDetailsProvider('sub_1').overrideWith((ref) => subBranch),
          ],
          child: const MaterialApp(
            home: BranchDetailsScreen(branchId: 'sub_1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Vyttila Sub-Branch'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('deleteBranchButton')));
      await tester.pumpAndSettle();

      // Action buttons exist
      expect(find.byKey(const Key('promoteBranchButton')), findsOneWidget);
      expect(find.byKey(const Key('deleteBranchButton')), findsOneWidget);

      // Tap Delete button -> shows confirmation dialog
      await tester.tap(find.byKey(const Key('deleteBranchButton')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Vyttila Sub-Branch?'), findsOneWidget);
      expect(find.text('Are you sure you want to delete this sub-branch? All configurations for this branch will be removed.'),
          findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      // Tapping Cancel dismisses dialog
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Vyttila Sub-Branch?'), findsNothing);
    });
  });
}

class _MockBranchRepo implements BranchRepository {
  _MockBranchRepo({this.onPromote, this.onDelete});

  final Future<PromoteBranchResponse> Function(String id)? onPromote;
  final Future<DeleteBranchResponse> Function(String id)? onDelete;

  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) async {
    if (onPromote != null) return onPromote!(branchId);
    return const PromoteBranchResponse(
      success: true,
      message: 'Primary branch updated successfully',
    );
  }

  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) async {
    if (onDelete != null) return onDelete!(branchId);
    return const DeleteBranchResponse(
      success: true,
      message: 'Branch deleted successfully',
    );
  }

  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) =>
      throw UnimplementedError();

  @override
  Future<List<BranchModel>> getBranches() => throw UnimplementedError();

  @override
  Future<BranchModel?> getBranchDetails(String branchId) =>
      throw UnimplementedError();
}
