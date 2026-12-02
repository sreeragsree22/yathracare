import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/core/network/api_endpoints.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

void main() {
  group('Branch Model & Payload Serialization', () {
    test('toCreatePayload builds exact API payload matching specification', () {
      const branch = BranchModel(
        id: 'branch_draft_temp',
        name: 'Aluva Highway Sub-Branch',
        address: 'NH-544 Bypass Road, Near Metro Terminal, Aluva',
        landmark: 'Adjacent to IOCL Fuel Station',
        latitude: 10.10842,
        longitude: 76.35621,
        contactNumber: '9447123456',
        whatsappNumber: '9447123456',
        workingDays: 'Mon-Sun',
        workingHours: '24 Hours',
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop', 'towing', 'tyre_repair'},
      );

      final payload = branch.toCreatePayload();

      // Ensure id is NOT in create payload
      expect(payload.containsKey('id'), isFalse);

      // Verify all required fields
      expect(payload['name'], 'Aluva Highway Sub-Branch');
      expect(
          payload['address'], 'NH-544 Bypass Road, Near Metro Terminal, Aluva');
      expect(payload['landmark'], 'Adjacent to IOCL Fuel Station');
      expect(payload['latitude'], 10.10842);
      expect(payload['longitude'], 76.35621);
      expect(payload['contact_number'], '9447123456');
      expect(payload['whatsapp_number'], '9447123456');
      expect(payload['working_days'], 'Mon-Sun');
      expect(payload['working_hours'], '24 Hours');
      expect(payload['is_primary'], isFalse);

      final enabledServices = payload['enabled_service_category_ids'] as List;
      expect(
          enabledServices, containsAll(['workshop', 'towing', 'tyre_repair']));
    });

    test(
        'CreateBranchResponse.fromJson correctly parses backend response with server ID',
        () {
      final backendResponse = {
        "success": true,
        "message": "Branch created successfully",
        "data": {
          "id": "branch_1792733032_518",
          "name": "Aluva Highway Sub-Branch",
          "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
          "landmark": "Adjacent to IOCL Fuel Station",
          "latitude": 10.10842,
          "longitude": 76.35621,
          "contact_number": "9447123456",
          "whatsapp_number": "9447123456",
          "working_days": "Mon-Sun",
          "working_hours": "24 Hours",
          "is_primary": false,
          "enabled_service_category_ids": ["workshop", "towing", "tyre_repair"],
          "is_document_verified": false,
          "status": "ACTIVE",
          "created_at": "2026-10-23T05:23:52.000000Z",
          "updated_at": "2026-10-23T05:23:52.000000Z"
        }
      };

      final parsed = CreateBranchResponse.fromJson(backendResponse);

      expect(parsed.success, isTrue);
      expect(parsed.message, 'Branch created successfully');
      expect(parsed.branch, isNotNull);

      final branch = parsed.branch!;
      expect(branch.id, 'branch_1792733032_518');
      expect(branch.name, 'Aluva Highway Sub-Branch');
      expect(branch.status, 'ACTIVE');
      expect(branch.createdAt, '2026-10-23T05:23:52.000000Z');
      expect(branch.isPrimary, isFalse);
      expect(branch.enabledServiceCategoryIds,
          containsAll(['workshop', 'towing', 'tyre_repair']));
    });

    test(
        'BranchModel.fromJson gracefully supports list working_days and map working_hours',
        () {
      final altJson = {
        "id": "branch_99999",
        "name": "Kollam Branch",
        "address": "Kollam, Kerala",
        "landmark": "Near bus stand",
        "latitude": 8.8932,
        "longitude": 76.6141,
        "contact_number": "9876543210",
        "whatsapp_number": "9876543210",
        "working_days": ["Monday", "Tuesday", "Wednesday"],
        "working_hours": {"open": "09:00", "close": "18:00"},
        "is_primary": true,
        "enabled_service_category_ids": ["workshop", "ev_charging"]
      };

      final branch = BranchModel.fromJson(altJson);
      expect(branch.id, 'branch_99999');
      expect(branch.workingDays, 'Monday, Tuesday, Wednesday');
      expect(branch.workingHours, '09:00 - 18:00');
      expect(branch.isPrimary, isTrue);
      expect(branch.enabledServiceCategoryIds,
          containsAll(['workshop', 'ev_charging']));
    });
  });

  group('BranchRepositoryImpl Dio Integration', () {
    late Dio testDio;
    late List<RequestOptions> capturedRequests;

    setUp(() {
      capturedRequests = [];
      testDio = Dio(
        BaseOptions(
          baseUrl: 'https://relaxplzz.com/yatracare/api',
          headers: {'Authorization': 'Bearer test_token_123'},
        ),
      );
    });

    test('createBranch sends POST request to endpoint with payload and auth',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedRequests.add(options);
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 201,
                data: {
                  "success": true,
                  "message": "Branch created successfully",
                  "data": {
                    "id": "branch_1792733032_518",
                    "name": "Aluva Highway Sub-Branch",
                    "address": "NH-544 Bypass Road, Near Metro Terminal, Aluva",
                    "landmark": "Adjacent to IOCL Fuel Station",
                    "latitude": 10.10842,
                    "longitude": 76.35621,
                    "contact_number": "9447123456",
                    "whatsapp_number": "9447123456",
                    "working_days": "Mon-Sun",
                    "working_hours": "24 Hours",
                    "is_primary": false,
                    "enabled_service_category_ids": [
                      "workshop",
                      "towing",
                      "tyre_repair"
                    ],
                    "status": "ACTIVE",
                    "created_at": "2026-10-23T05:23:52.000000Z"
                  }
                },
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: testDio);
      const branchToCreate = BranchModel(
        id: 'temp_branch_id',
        name: 'Aluva Highway Sub-Branch',
        address: 'NH-544 Bypass Road, Near Metro Terminal, Aluva',
        contactNumber: '9447123456',
        whatsappNumber: '9447123456',
        isPrimary: false,
        enabledServiceCategoryIds: {'workshop', 'towing', 'tyre_repair'},
      );

      final result = await repo.createBranch(branchToCreate);

      expect(capturedRequests.length, 1);
      final req = capturedRequests.first;
      expect(req.method, 'POST');
      expect(req.path, ApiEndpoints.createBranch);
      expect(req.headers['Authorization'], 'Bearer test_token_123');

      expect(result.success, isTrue);
      expect(result.branch, isNotNull);
      expect(result.branch!.id, 'branch_1792733032_518');
    });

    test('createBranch handles 401 unauthorized session failure', () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  data: {'message': 'Unauthenticated.'},
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: testDio);
      const branchToCreate = BranchModel(id: 'temp_id', name: 'Test Branch');

      final result = await repo.createBranch(branchToCreate);

      expect(result.success, isFalse);
      expect(result.message, contains('Session expired or unauthorized'));
    });

    test(
        'createBranch handles 422 validation error and extracts message and errors',
        () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    "message": "The contact number has already been taken.",
                    "errors": {
                      "contact_number": [
                        "The contact number has already been taken."
                      ]
                    }
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: testDio);
      const branchToCreate = BranchModel(id: 'temp_id', name: 'Test Branch');

      final result = await repo.createBranch(branchToCreate);

      expect(result.success, isFalse);
      expect(result.message, 'The contact number has already been taken.');
      expect(result.errors?['contact_number'], isNotNull);
    });

    test('createBranch handles connection timeout', () async {
      testDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionTimeout,
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: testDio);
      const branchToCreate = BranchModel(id: 'temp_id', name: 'Test Branch');

      final result = await repo.createBranch(branchToCreate);

      expect(result.success, isFalse);
      expect(result.message, contains('Connection timed out'));
    });
  });

  group('Branch State Updates with Server ID & Primary Branch', () {
    test(
        'replaceBranch updates local ID to server ID and preserves primary logic',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Initial state has 1 default branch with id 'branch_1' (isPrimary: true)
      final initialBranches = container.read(branchesProvider);
      expect(initialBranches.length, 1);
      expect(initialBranches.first.id, 'branch_1');
      expect(initialBranches.first.isPrimary, isTrue);

      // Add a second draft branch
      final draftBranch = container
          .read(branchesProvider.notifier)
          .addBranch(name: 'Aluva Branch');
      expect(draftBranch.id.startsWith('branch_'), isTrue);
      expect(draftBranch.isPrimary, isFalse);
      expect(container.read(branchesProvider).length, 2);

      // Simulate successful server response with server ID 'branch_1792733032_518'
      final serverBranch = draftBranch.copyWith(
        id: 'branch_1792733032_518',
        name: 'Aluva Highway Sub-Branch',
        createdAt: '2026-10-23T05:23:52.000000Z',
        isPrimary: false,
      );

      // Replace draft branch with server-confirmed branch
      container
          .read(branchesProvider.notifier)
          .replaceBranch(draftBranch.id, serverBranch);

      final updatedBranches = container.read(branchesProvider);
      expect(updatedBranches.length, 2);

      // Ensure temporary ID is completely replaced by server ID
      expect(updatedBranches.any((b) => b.id == draftBranch.id), isFalse);
      expect(
          updatedBranches.any((b) => b.id == 'branch_1792733032_518'), isTrue);

      // Ensure primary status is preserved according to server response
      final primaryBranch = updatedBranches.firstWhere((b) => b.isPrimary);
      expect(primaryBranch.id, 'branch_1');

      final createdServerBranch =
          updatedBranches.firstWhere((b) => b.id == 'branch_1792733032_518');
      expect(createdServerBranch.isPrimary, isFalse);
      expect(createdServerBranch.createdAt, isNotNull);
    });

    test(
        'replaceBranch promotes server branch to primary if server designates isPrimary true',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final draftBranch = container
          .read(branchesProvider.notifier)
          .addBranch(name: 'Promoted Branch');

      final serverBranch = draftBranch.copyWith(
        id: 'branch_server_primary_999',
        isPrimary: true, // Server says this is primary
        createdAt: '2026-10-23T05:23:52.000000Z',
      );

      container
          .read(branchesProvider.notifier)
          .replaceBranch(draftBranch.id, serverBranch);

      final updatedBranches = container.read(branchesProvider);
      final primaryBranch = updatedBranches.firstWhere((b) => b.isPrimary);
      expect(primaryBranch.id, 'branch_server_primary_999');

      // The old primary branch 'branch_1' should no longer be primary
      final branch1 = updatedBranches.firstWhere((b) => b.id == 'branch_1');
      expect(branch1.isPrimary, isFalse);
    });

    test('syncServerBranches synchronizes branches from server into state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final serverBranches = [
        const BranchModel(
          id: 'server_b1',
          name: 'Main HQ',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'server_b2',
          name: 'Aluva Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop', 'towing'},
        ),
      ];

      container.read(branchesProvider.notifier).syncServerBranches(serverBranches);

      final branches = container.read(branchesProvider);
      expect(branches.length, 2);
      expect(branches[0].id, 'server_b1');
      expect(branches[0].name, 'Main HQ');
      expect(branches[1].id, 'server_b2');
      expect(branches[1].name, 'Aluva Branch');
    });
  });

  group('BranchRepositoryImpl & OnboardingRepository GET and POST Integration', () {
    test('getBranches sends GET request to /provider/branches and parses branches', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.branches);
            expect(options.method, 'GET');
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'data': [
                    {
                      'id': 'branch_101',
                      'name': 'Kochi Main',
                      'address': 'MG Road, Kochi',
                      'is_primary': true,
                      'enabled_service_category_ids': ['workshop'],
                    },
                    {
                      'id': 'branch_102',
                      'name': 'Kakkanad Sub',
                      'address': 'Infopark, Kakkanad',
                      'is_primary': false,
                      'enabled_service_category_ids': ['workshop', 'towing'],
                    },
                  ],
                },
              ),
            );
          },
        ),
      );

      final repo = BranchRepositoryImpl(dio: dio);
      final branches = await repo.getBranches();

      expect(branches.length, 2);
      expect(branches[0].id, 'branch_101');
      expect(branches[0].name, 'Kochi Main');
      expect(branches[0].isPrimary, isTrue);
      expect(branches[1].id, 'branch_102');
      expect(branches[1].name, 'Kakkanad Sub');
      expect(branches[1].isPrimary, isFalse);
    });

    test('completeOnboarding sends POST to /onboarding/complete with {} payload', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.completeOnboarding);
            expect(options.method, 'POST');
            expect(options.data, equals(<String, dynamic>{}));
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'message': 'Onboarding finalized successfully',
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final result = await repo.completeOnboarding();
      expect(result, isTrue);
    });

    test('getOnboardingCompleteData sends GET to /onboarding/complete', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://relaxplzz.com/yatracare/api'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, ApiEndpoints.completeOnboarding);
            expect(options.method, 'GET');
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'success': true,
                  'data': {
                    'provider_status': 'PENDING_APPROVAL',
                    'branches_count': 2,
                  },
                },
              ),
            );
          },
        ),
      );

      final repo = OnboardingRepositoryImpl(dio: dio);
      final data = await repo.getOnboardingCompleteData();
      expect(data, isNotNull);
      expect(data!['success'], isTrue);
    });
  });
}
