import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/data/models/parking_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/parking_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class MockBranchRepository implements BranchRepository {
  bool shouldFail = false;
  String failMessage = 'Server error creating branch';
  final List<BranchModel> serverBranches = [];
  BranchModel? lastSubmittedBranch;

  @override
  Future<CreateBranchResponse> createBranch(BranchModel branch) async {
    lastSubmittedBranch = branch;
    if (shouldFail) {
      return CreateBranchResponse(
        success: false,
        message: failMessage,
      );
    }
    final created = branch.copyWith(
      id: 'branch_server_987654321',
      isDraft: false,
      status: 'ACTIVE',
      createdAt: '2026-11-06T10:00:00Z',
    );
    serverBranches.add(created);
    return CreateBranchResponse(
      success: true,
      message: 'Branch created successfully',
      branch: created,
    );
  }

  @override
  Future<List<BranchModel>> getBranches() async {
    return List.from(serverBranches);
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    return serverBranches.firstWhere((b) => b.id == branchId, orElse: () => throw Exception('Not found'));
  }

  @override
  Future<PromoteBranchResponse> promoteBranch(String branchId) async => throw UnimplementedError();

  @override
  Future<DeleteBranchResponse> deleteBranch(String branchId) async => throw UnimplementedError();
}

class MockParkingRepository implements ParkingRepository {
  ParkingBusinessDetailsModel? lastSubmittedPayload;
  bool shouldFail = false;

  @override
  Future<ParkingDetailsResponse> saveParkingDetails(ParkingBusinessDetailsModel details) async {
    lastSubmittedPayload = details;
    if (shouldFail) {
      return const ParkingDetailsResponse(
        success: false,
        message: 'Invalid branch ID',
      );
    }
    return ParkingDetailsResponse(
      success: true,
      message: 'Parking details saved',
      data: details,
    );
  }

  @override
  Future<ParkingDetailsResponse> getParkingDetails(String branchId) async {
    throw UnimplementedError();
  }
}

void main() {
  group('Branch Backend Creation & Verified ID Flow Tests', () {
    late ProviderContainer container;
    late MockBranchRepository mockBranchRepo;
    late MockParkingRepository mockParkingRepo;

    setUp(() {
      mockBranchRepo = MockBranchRepository();
      mockParkingRepo = MockParkingRepository();
      container = ProviderContainer(
        overrides: [
          branchRepositoryProvider.overrideWithValue(mockBranchRepo),
          parkingRepositoryProvider.overrideWithValue(mockParkingRepo),
          selectedBusinessTypesProvider.overrideWith((ref) => {ServiceIdentifiers.parking}),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('1. addBranch() creates a draft branch marked isDraft=true and isServerConfirmed=false', () {
      final notifier = container.read(branchesProvider.notifier);
      final draft = notifier.addBranch(name: 'Kakkanad Sub-Branch');

      expect(draft.isDraft, isTrue);
      expect(draft.isServerConfirmed, isFalse);
      expect(draft.id.startsWith('branch_draft_'), isTrue);
      expect(container.read(branchesProvider).length, 2);
    });

    test('2. createBranchOnServer() sends branch to backend and replaces draft with real server ID', () async {
      final notifier = container.read(branchesProvider.notifier);
      final draft = notifier.addBranch(name: 'Kakkanad Sub-Branch');

      final filledDraft = draft.copyWith(
        address: 'Seaport Airport Road, Kakkanad, Kochi',
      );
      notifier.updateBranch(filledDraft);

      final res = await notifier.createBranchOnServer(filledDraft);
      expect(res.success, isTrue);
      expect(res.branch, isNotNull);
      expect(res.branch!.id, 'branch_server_987654321');
      expect(res.branch!.isDraft, isFalse);
      expect(res.branch!.isServerConfirmed, isTrue);

      // Verify state was updated and draft was replaced
      final branches = container.read(branchesProvider);
      expect(branches.any((b) => b.id == 'branch_server_987654321'), isTrue);
      expect(branches.any((b) => b.id == draft.id), isFalse);
    });

    test('3. syncServerBranches() preserves unsaved drafts separately without mistaking them for server branches', () {
      final notifier = container.read(branchesProvider.notifier);
      final draft = notifier.addBranch(name: 'Draft Branch');

      // Server returns existing server branch
      final serverBranches = [
        const BranchModel(
          id: 'branch_server_101',
          name: 'Main HQ',
          isPrimary: true,
          isDraft: false,
        ),
      ];

      notifier.syncServerBranches(serverBranches);

      final currentBranches = container.read(branchesProvider);
      expect(currentBranches.length, 2);

      final syncedServer = currentBranches.firstWhere((b) => b.id == 'branch_server_101');
      expect(syncedServer.isServerConfirmed, isTrue);
      expect(syncedServer.isDraft, isFalse);

      final syncedDraft = currentBranches.firstWhere((b) => b.id == draft.id);
      expect(syncedDraft.isDraft, isTrue);
      expect(syncedDraft.isServerConfirmed, isFalse);
    });

    test('4. Parking business-details payload receives verified server branch ID', () async {
      final notifier = container.read(branchesProvider.notifier);
      final draft = notifier.addBranch(name: 'Parking Sub-Branch');
      final filledDraft = draft.copyWith(
        address: 'MG Road Metro Station Parking',
      );
      notifier.updateBranch(filledDraft);

      // Simulate creation on server
      final createRes = await notifier.createBranchOnServer(filledDraft);
      final confirmedBranch = createRes.branch!;
      expect(confirmedBranch.id, 'branch_server_987654321');

      // Now create parking details using confirmed branch
      const serviceDetails = ServiceBusinessDetailsModel(
        categoryId: ServiceIdentifiers.parking,
        categoryTitle: 'Parking',
        businessName: 'Metro Parking Hub',
        totalSlots: 100,
      );

      final payload = ParkingBusinessDetailsModel.fromServiceBusinessDetails(
        branchId: confirmedBranch.id,
        details: serviceDetails,
        branch: confirmedBranch,
      );

      final parkingRes = await container.read(parkingRepositoryProvider).saveParkingDetails(payload);

      expect(parkingRes.success, isTrue);
      expect(mockParkingRepo.lastSubmittedPayload?.branchId, 'branch_server_987654321');
      expect(mockParkingRepo.lastSubmittedPayload?.branchId.contains('draft'), isFalse);
    });

    test('5. createBranch failure blocks submission and returns failure message without substituting another branch', () async {
      mockBranchRepo.shouldFail = true;
      mockBranchRepo.failMessage = 'Duplicate branch location detected';

      final notifier = container.read(branchesProvider.notifier);
      final draft = notifier.addBranch(name: 'Duplicate Branch');

      final res = await notifier.createBranchOnServer(draft);

      expect(res.success, isFalse);
      expect(res.message, 'Duplicate branch location detected');

      // Draft branch remains unconfirmed
      final branches = container.read(branchesProvider);
      final unchangedDraft = branches.firstWhere((b) => b.id == draft.id);
      expect(unchangedDraft.isServerConfirmed, isFalse);
      expect(unchangedDraft.isDraft, isTrue);
    });
  });
}
