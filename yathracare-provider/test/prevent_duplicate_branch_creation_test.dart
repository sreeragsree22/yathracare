import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class MockBranchRepository implements BranchRepository {
  final List<BranchModel> serverBranches = [];
  int createBranchCallCount = 0;
  bool shouldThrowTimeout = false;
  BranchModel? branchToInjectOnTimeout;

  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) async {
    createBranchCallCount++;

    if (shouldThrowTimeout) {
      if (branchToInjectOnTimeout != null) {
        serverBranches.add(branchToInjectOnTimeout!);
      }
      throw Exception('Connection timeout on POST /provider/branches');
    }

    final serverId = 'branch_server_${serverBranches.length + 1}';
    final saved = branch.copyWith(
      id: serverId,
      isDraft: false,
    );
    serverBranches.add(saved);

    return CreateBranchResponse(
      success: true,
      message: 'Branch created successfully',
      branch: saved,
    );
  }

  @override
  Future<List<BranchModel>> getBranches() async {
    return List.from(serverBranches);
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    return serverBranches.firstWhere((b) => b.id == branchId);
  }

  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) async {
    return const PromoteBranchResponse(success: true, message: 'Promoted');
  }

  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) async {
    serverBranches.removeWhere((b) => b.id == branchId);
    return const DeleteBranchResponse(success: true, message: 'Branch deleted');
  }
}

void main() {
  late MockBranchRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockBranchRepository();
    container = ProviderContainer(
      overrides: [
        branchRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('Duplicate Branch Prevention Tests', () {
    test('1. Adding two different branches creates exactly two server branch records', () async {
      final notifier = container.read(branchesProvider.notifier);

      // Initial state has Main Branch
      expect(container.read(branchesProvider).length, 1);
      expect(container.read(branchesProvider).first.id, 'branch_1');

      // Add Branch 2
      final draft2 = notifier.addBranch(name: 'Branch 2');
      expect(draft2.isDraft, isTrue);

      // Create Branch 2 on server
      final res2 = await notifier.createBranchOnServer(draft2, repository: mockRepo);
      expect(res2.success, isTrue);
      expect(res2.branch?.id, 'branch_server_1');
      expect(res2.branch?.isDraft, isFalse);
      expect(mockRepo.createBranchCallCount, 1);

      // Add Branch 3
      final draft3 = notifier.addBranch(name: 'Branch 3');
      expect(draft3.isDraft, isTrue);

      // Create Branch 3 on server
      final res3 = await notifier.createBranchOnServer(draft3, repository: mockRepo);
      expect(res3.success, isTrue);
      expect(res3.branch?.id, 'branch_server_2');
      expect(res3.branch?.isDraft, isFalse);
      expect(mockRepo.createBranchCallCount, 2);

      // Total records created on server is exactly 2
      expect(mockRepo.serverBranches.length, 2);
    });

    test('2. Navigating back to an existing branch does not trigger branch creation', () async {
      final notifier = container.read(branchesProvider.notifier);

      // Create a confirmed server branch
      final draft = notifier.addBranch(name: 'Sub Branch');
      final res = await notifier.createBranchOnServer(draft, repository: mockRepo);
      expect(mockRepo.createBranchCallCount, 1);

      final confirmedBranch = res.branch!;
      expect(confirmedBranch.isDraft, isFalse);

      // User navigates back and triggers createBranchOnServer on the confirmed branch
      final revisitRes = await notifier.createBranchOnServer(confirmedBranch, repository: mockRepo);

      expect(revisitRes.success, isTrue);
      expect(revisitRes.branch?.id, confirmedBranch.id);
      // createBranch API was NOT called again
      expect(mockRepo.createBranchCallCount, 1);
    });

    test('3. Revisiting Branch 2 does not create another Branch 2', () async {
      final notifier = container.read(branchesProvider.notifier);

      final draft2 = notifier.addBranch(name: 'Branch 2');
      final res2 = await notifier.createBranchOnServer(draft2, repository: mockRepo);
      expect(mockRepo.createBranchCallCount, 1);

      // Current branch in state is now server-confirmed (isDraft == false)
      final currentBranch2 = container.read(branchesProvider).firstWhere((b) => b.id == res2.branch!.id);
      expect(currentBranch2.isDraft, isFalse);

      // Revisiting and clicking continue
      final revisitRes = await notifier.createBranchOnServer(currentBranch2, repository: mockRepo);
      expect(revisitRes.success, isTrue);
      expect(revisitRes.branch?.id, currentBranch2.id);
      // Must not create another Branch 2 record
      expect(mockRepo.createBranchCallCount, 1);
      expect(mockRepo.serverBranches.length, 1);
    });

    test('4. Retrying service-details submission reuses the same branch ID without creating another branch', () async {
      final notifier = container.read(branchesProvider.notifier);

      final draft = notifier.addBranch(name: 'Branch 2');
      final createRes = await notifier.createBranchOnServer(draft, repository: mockRepo);
      expect(createRes.success, isTrue);
      final confirmedId = createRes.branch!.id;
      expect(mockRepo.createBranchCallCount, 1);

      // Simulate service details submission failure
      // When the user retries, state branch is confirmed
      final branchInState = container.read(branchesProvider).firstWhere((b) => b.id == confirmedId);
      expect(branchInState.isDraft, isFalse);

      // Retry should not invoke createBranch
      final retryRes = await notifier.createBranchOnServer(branchInState, repository: mockRepo);
      expect(retryRes.success, isTrue);
      expect(retryRes.branch?.id, confirmedId);
      expect(mockRepo.createBranchCallCount, 1);
    });

    test('5. Rapidly tapping Add Branch reuses the existing draft without creating multiple empty drafts', () {
      final notifier = container.read(branchesProvider.notifier);

      // First tap creates a draft
      final draft1 = notifier.addBranch();
      expect(draft1.isDraft, isTrue);
      expect(container.read(branchesProvider).length, 2);

      // Rapid second and third taps
      final draft2 = notifier.addBranch();
      final draft3 = notifier.addBranch();

      // Both re-use draft1 without adding extra drafts to state
      expect(draft2.id, draft1.id);
      expect(draft3.id, draft1.id);
      expect(container.read(branchesProvider).length, 2);
    });

    test('6. Simultaneous requests for the same branch ID are debounced / prevented', () async {
      final notifier = container.read(branchesProvider.notifier);

      final draft = notifier.addBranch(name: 'Simultaneous Test Branch');

      // Fire two create requests simultaneously
      final future1 = notifier.createBranchOnServer(draft, repository: mockRepo);
      final future2 = notifier.createBranchOnServer(draft, repository: mockRepo);

      final results = await Future.wait([future1, future2]);

      // Exactly one succeeds with API creation, the other is debounced
      final successful = results.where((r) => r.success).toList();
      expect(successful.length, 1);
      expect(mockRepo.createBranchCallCount, 1);
    });

    test('7. Failed/timed-out branch creation reconciles with server without uncontrolled duplicate records', () async {
      final notifier = container.read(branchesProvider.notifier);

      final draft = notifier.addBranch(name: 'Timeout Branch');
      mockRepo.shouldThrowTimeout = true;
      mockRepo.branchToInjectOnTimeout = BranchModel(
        id: 'branch_reconciled_123',
        name: 'Timeout Branch',
        address: 'MG Road',
        isDraft: false,
      );

      // Server creation times out, but reconciliation detects that the branch was saved
      final res = await notifier.createBranchOnServer(draft, repository: mockRepo);

      expect(res.success, isTrue);
      expect(res.branch?.id, 'branch_reconciled_123');
      expect(res.branch?.isDraft, isFalse);

      // Verify the state branch was migrated to the server ID
      final branchInState = container.read(branchesProvider).firstWhere((b) => b.id == 'branch_reconciled_123');
      expect(branchInState.isDraft, isFalse);
    });
  });
}
