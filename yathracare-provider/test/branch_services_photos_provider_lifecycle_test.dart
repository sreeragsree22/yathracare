import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';
import 'package:yathracare_provider/features/service_details/providers/service_details_providers.dart';

class _MockOnboardingRepository extends Fake implements OnboardingRepository {
  _MockOnboardingRepository({
    this.photoResponses = const {},
  });

  final Map<String, ServicesPhotosResponse> photoResponses;
  final List<String> capturedBranchRequests = [];

  @override
  Future<ServicesPhotosResponse> getServicesPhotos({
    required String branchId,
    String? categoryId,
  }) async {
    capturedBranchRequests.add(branchId);
    if (photoResponses.containsKey(branchId)) {
      return photoResponses[branchId]!;
    }
    return ServicesPhotosResponse(
      success: true,
      message: 'Photos for $branchId',
      data: ServicesPhotosData(
        branchId: branchId,
        workPhotos: {
          '$branchId:workshop': ['https://example.com/photos/$branchId.jpg'],
        },
        mainPhotos: {
          '$branchId:main': 'https://example.com/main/$branchId.jpg',
        },
      ),
    );
  }

  @override
  Future<OnboardingCompleteDetailsResponse> getOnboardingComplete() async {
    return const OnboardingCompleteDetailsResponse(
      success: true,
      message: 'Complete',
      data: OnboardingCompleteData(
        businessTypes: ['workshop'],
        branches: [],
      ),
    );
  }

  @override
  Future<BranchModel?> getBranchDetails(String branchId) async {
    return BranchModel(
      id: branchId,
      name: 'Branch $branchId',
      address: 'Address $branchId',
      isPrimary: branchId == 'branch_1',
    );
  }

  @override
  Future<ServiceBusinessDetailsModel?> fetchCategoryBusinessDetails({
    required String categoryId,
    required String branchId,
  }) async {
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('branchServicesPhotosProvider - Lifecycle & Caching Tests', () {
    test('Fetches branch-specific service photos and returns ServicesPhotosResponse', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final photos = await container.read(branchServicesPhotosProvider('branch_1').future);

      expect(photos.success, isTrue);
      expect(photos.data?.branchId, equals('branch_1'));
      expect(mockRepo.capturedBranchRequests, equals(['branch_1']));
    });

    test('Prevents duplicate GET requests: re-reading the same branchId uses cached response', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      // First read: triggers API
      final res1 = await container.read(branchServicesPhotosProvider('branch_1').future);
      expect(mockRepo.capturedBranchRequests.length, equals(1));

      // Second read: should hit Riverpod provider cache, NOT repository
      final res2 = await container.read(branchServicesPhotosProvider('branch_1').future);
      expect(mockRepo.capturedBranchRequests.length, equals(1));
      expect(res1.data?.branchId, equals(res2.data?.branchId));
    });

    test('Separate branch IDs maintain isolated cached states', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final res1 = await container.read(branchServicesPhotosProvider('branch_1').future);
      final res2 = await container.read(branchServicesPhotosProvider('branch_2').future);

      expect(mockRepo.capturedBranchRequests, equals(['branch_1', 'branch_2']));
      expect(res1.data?.branchId, equals('branch_1'));
      expect(res2.data?.branchId, equals('branch_2'));
    });

    test('Invalidating branchServicesPhotosProvider triggers fresh re-fetch on next read', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(branchServicesPhotosProvider('branch_1').future);
      expect(mockRepo.capturedBranchRequests.length, equals(1));

      // Invalidate provider for branch_1
      container.invalidate(branchServicesPhotosProvider('branch_1'));

      await container.read(branchServicesPhotosProvider('branch_1').future);
      expect(mockRepo.capturedBranchRequests.length, equals(2));
    });

    test('Empty branch ID returns error response without triggering network call', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final res = await container.read(branchServicesPhotosProvider('   ').future);

      expect(res.success, isFalse);
      expect(res.message, contains('Branch ID cannot be empty'));
      expect(mockRepo.capturedBranchRequests, isEmpty);
    });
  });

  group('Riverpod Lifecycle Safety with serviceDetailsProvider', () {
    test('serviceDetailsProvider resolves without "Cannot use ref functions after dependency changed"', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'HQ Branch',
          address: 'Kochi',
          isPrimary: true,
        ),
      ]);

      const args = ServiceDetailsArgs(
        serviceId: 'srv_1',
        categoryId: 'workshop',
        branchId: 'branch_1',
      );

      // Read serviceDetailsProvider: exercises branchServicesPhotosProvider, branchDetailsProvider, completeFuture
      final details = await container.read(serviceDetailsProvider(args).future);

      expect(details.branchName, isNotEmpty);
      expect(mockRepo.capturedBranchRequests, contains('branch_1'));
    });

    test('Switching activeServiceDetailsBranchIdProvider rebuilds safely without lifecycle errors', () async {
      final mockRepo = _MockOnboardingRepository();
      final container = ProviderContainer(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(branchesProvider.notifier).setBranches([
        const BranchModel(
          id: 'branch_1',
          name: 'HQ Branch',
          address: 'Kochi',
          isPrimary: true,
        ),
        const BranchModel(
          id: 'branch_2',
          name: 'Sub Branch',
          address: 'Aluva',
          isPrimary: false,
        ),
      ]);

      const args = ServiceDetailsArgs(
        serviceId: 'srv_1',
        categoryId: 'workshop',
      );

      // Read for branch_1
      container.read(activeServiceDetailsBranchIdProvider.notifier).state = 'branch_1';
      final details1 = await container.read(serviceDetailsProvider(args).future);
      expect(details1.branchName, isNotEmpty);
      expect(mockRepo.capturedBranchRequests, contains('branch_1'));

      // Switch to branch_2 and read
      container.read(activeServiceDetailsBranchIdProvider.notifier).state = 'branch_2';
      final details2 = await container.read(serviceDetailsProvider(args).future);
      expect(details2.branchName, isNotEmpty);
      expect(mockRepo.capturedBranchRequests, contains('branch_2'));
    });
  });
}
