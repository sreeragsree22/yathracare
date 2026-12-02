import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/core/network/network_error_handler.dart';
import 'package:yathracare_provider/features/auth/providers/auth_providers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_action_response_models.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/create_branch_response.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/business_type_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/data/models/service_business_details_model.dart';
import 'package:yathracare_provider/features/onboarding/business_details/domain/service_identifiers.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_staff_model.dart';
import 'package:yathracare_provider/features/onboarding/data/branch_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/staff_availability_model.dart';
import 'package:yathracare_provider/features/onboarding/data/onboarding_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/workshop_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/fuel_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/taxi_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/doorstep_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/towing_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/service_station_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/pollution_check_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/marketplace_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/vehicle_scrap_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/ambulance_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/rental_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/tyre_repair_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/vehicle_care_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/vehicle_detailing_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/parking_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/accessories_repository.dart';
import 'package:yathracare_provider/features/onboarding/data/models/services_photos_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/onboarding_complete_details_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/update_onboarding_request_model.dart';
import 'package:yathracare_provider/features/dashboard/providers/dashboard_providers.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepositoryImpl();
});

final branchRepositoryProvider = Provider<BranchRepository>((ref) {
  return BranchRepositoryImpl();
});

/// Fetches latest details for an individual branch by its backend-generated ID.
/// Auto-disposed and family-scoped so each branch ID manages its own async state
/// without displaying data from another branch during loading or failure.
final branchDetailsProvider =
    FutureProvider.autoDispose.family<BranchModel, String>((ref, branchId) async {
  final cleanId = branchId.trim();
  if (cleanId.isEmpty) {
    throw Exception('Branch ID cannot be empty');
  }
  final repository = ref.watch(branchRepositoryProvider);
  final branch = await repository.getBranchDetails(cleanId);
  if (branch == null) {
    throw Exception('Branch details not found');
  }
  return branch;
});

final workshopRepositoryProvider = Provider<WorkshopRepository>((ref) {
  return WorkshopRepositoryImpl();
});

final fuelRepositoryProvider = Provider<FuelRepository>((ref) {
  return FuelRepositoryImpl();
});

final taxiRepositoryProvider = Provider<TaxiRepository>((ref) {
  return TaxiRepositoryImpl();
});

final doorstepRepositoryProvider = Provider<DoorstepRepository>((ref) {
  return DoorstepRepositoryImpl();
});

final towingRepositoryProvider = Provider<TowingRepository>((ref) {
  return TowingRepositoryImpl();
});

final serviceStationRepositoryProvider =
    Provider<ServiceStationRepository>((ref) {
  return ServiceStationRepositoryImpl();
});

final pollutionCheckRepositoryProvider =
    Provider<PollutionCheckRepository>((ref) {
  return PollutionCheckRepositoryImpl();
});

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepositoryImpl();
});

final vehicleScrapRepositoryProvider = Provider<VehicleScrapRepository>((ref) {
  return VehicleScrapRepositoryImpl();
});

final ambulanceRepositoryProvider = Provider<AmbulanceRepository>((ref) {
  return AmbulanceRepositoryImpl();
});

final rentalRepositoryProvider = Provider<RentalRepository>((ref) {
  return RentalRepositoryImpl();
});

final tyreRepairRepositoryProvider = Provider<TyreRepairRepository>((ref) {
  return TyreRepairRepositoryImpl();
});

final vehicleCareRepositoryProvider = Provider<VehicleCareRepository>((ref) {
  return VehicleCareRepositoryImpl();
});

final vehicleDetailingRepositoryProvider =
    Provider<VehicleDetailingRepository>((ref) {
  return VehicleDetailingRepositoryImpl();
});

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  return ParkingRepositoryImpl();
});

final accessoriesRepositoryProvider = Provider<AccessoriesRepository>((ref) {
  return AccessoriesRepositoryImpl();
});

final businessTypesProvider =
    FutureProvider<List<BusinessTypeModel>>((ref) async {
  final repository = ref.watch(onboardingRepositoryProvider);
  return repository.getBusinessTypes();
});

// Multi-Business Selection Provider (Starts empty, no business pre-selected)
final selectedBusinessTypesProvider =
    StateProvider<Set<String>>((ref) => <String>{});

class SelectBusinessTypeState {
  const SelectBusinessTypeState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.response,
  });

  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final SelectBusinessTypeResponse? response;

  SelectBusinessTypeState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    SelectBusinessTypeResponse? response,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SelectBusinessTypeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      response: response ?? this.response,
    );
  }
}

class SelectBusinessTypeNotifier
    extends StateNotifier<SelectBusinessTypeState> {
  SelectBusinessTypeNotifier(this._repository)
      : super(const SelectBusinessTypeState());

  final OnboardingRepository _repository;

  Future<bool> selectBusinessTypes(List<String> businessTypes) async {
    if (state.isLoading) return false;
    state =
        state.copyWith(isLoading: true, clearError: true, clearSuccess: true);

    try {
      final response = await _repository.selectBusinessTypes(businessTypes);
      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          successMessage: response.message.isNotEmpty
              ? response.message
              : 'Business type selected successfully',
          response: response,
          clearError: true,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: response.message.isNotEmpty
              ? response.message
              : 'Failed to select business type. Please try again.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred: ${e.toString()}',
      );
      return false;
    }
  }
}

final selectBusinessTypeNotifierProvider =
    StateNotifierProvider<SelectBusinessTypeNotifier, SelectBusinessTypeState>(
        (ref) {
  final repo = ref.watch(onboardingRepositoryProvider);
  return SelectBusinessTypeNotifier(repo);
});

// Active Selected Service Navigation Tab Provider
final activeServiceTabProvider = StateProvider<String>((ref) {
  final selected = ref.read(selectedBusinessTypesProvider);
  final filtered = selected
      .where((s) =>
          !ServiceIdentifiers.isMechanic(s) && !ServiceIdentifiers.isDriver(s))
      .toList();
  return filtered.isNotEmpty ? filtered.first : ServiceIdentifiers.workshop;
});

// -----------------------------------------------------------------------------
// CANONICAL BRANCHES NOTIFIER & ACTIVE BRANCH TAB PROVIDER
// -----------------------------------------------------------------------------
class BranchListNotifier extends Notifier<List<BranchModel>> {
  final Set<String> _inFlightBranchCreations = {};

  @override
  List<BranchModel> build() {
    final authPhone = ref.read(authNotifierProvider).phoneNumber.trim();
    final shared = ref.read(sharedBusinessDetailsProvider);
    final selectedTypes = ref.read(selectedBusinessTypesProvider);
    final activeCategories =
        selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toList();
    if (activeCategories.isEmpty) {
      activeCategories.add(ServiceIdentifiers.workshop);
    }

    return [
      BranchModel(
        id: 'branch_1',
        name: 'Main Branch',
        address: shared.address.isNotEmpty
            ? shared.address
            : '123, MG Road, Kochi, Kerala- 682016',
        landmark: '',
        latitude: shared.latitude,
        longitude: shared.longitude,
        contactNumber: authPhone.isNotEmpty
            ? authPhone
            : (shared.contactNumbers.isNotEmpty
                ? shared.contactNumbers.first
                : '9876543210'),
        whatsappNumber: authPhone.isNotEmpty
            ? authPhone
            : (shared.whatsappNumbers.isNotEmpty
                ? shared.whatsappNumbers.first
                : '9876543210'),
        workingDays:
            shared.workingDays.isNotEmpty ? shared.workingDays : 'Mon-Sun',
        workingHours: shared.workingHours.isNotEmpty
            ? shared.workingHours
            : '09:00 AM - 09:00 PM',
        isPrimary: true,
        enabledServiceCategoryIds: Set<String>.from(activeCategories),
      ),
    ];
  }

  BranchModel addBranch({String? name, bool copyFromPrimary = false}) {
    // If an identical unconfigured draft branch already exists, reuse it to prevent creating multiple empty drafts
    final existingEmptyDraftIndex = state.indexWhere(
      (b) => b.isDraft && b.address.trim().isEmpty && (name == null || b.name == name),
    );
    if (existingEmptyDraftIndex != -1 && name == null) {
      debugPrint(
          'ℹ️ [BranchListNotifier] Reusing existing draft branch: ${state[existingEmptyDraftIndex].id}');
      return state[existingEmptyDraftIndex];
    }

    final currentList = state;
    final int nextIndex = currentList.length + 1;
    int counter = 1;
    String candidateId = 'branch_draft_${DateTime.now().millisecondsSinceEpoch}';
    while (state.any((b) => b.id == candidateId)) {
      candidateId = 'branch_draft_${DateTime.now().millisecondsSinceEpoch}_$counter';
      counter++;
    }
    final String branchId = candidateId;
    final primary = currentList.firstWhere((b) => b.isPrimary,
        orElse: () => currentList.first);
    final selectedTypes = ref.read(selectedBusinessTypesProvider);
    final activeCategories =
        selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toList();
    if (activeCategories.isEmpty) {
      activeCategories.add(ServiceIdentifiers.workshop);
    }

    final newBranch = BranchModel(
      id: branchId,
      isDraft: true,
      name: name ?? 'Branch $nextIndex',
      address: copyFromPrimary ? primary.address : '',
      landmark: copyFromPrimary ? primary.landmark : '',
      latitude: copyFromPrimary ? primary.latitude : null,
      longitude: copyFromPrimary ? primary.longitude : null,
      contactNumber: copyFromPrimary ? primary.contactNumber : '',
      whatsappNumber: copyFromPrimary ? primary.whatsappNumber : '',
      workingDays: copyFromPrimary ? primary.workingDays : 'Mon-Sat',
      workingHours:
          copyFromPrimary ? primary.workingHours : '09:00 AM - 06:00 PM',
      isPrimary: false,
      enabledServiceCategoryIds: const <String>{}, // Additional branches have service toggles OFF by default
    );

    state = [...state, newBranch];
    return newBranch;
  }

  /// Creates a draft branch on the backend server and replaces local state with confirmed server ID
  Future<CreateBranchResponse> createBranchOnServer(
    BranchModel draftBranch, {
    BranchRepository? repository,
  }) async {
    // 1. Guard against calling create branch for an already server-confirmed branch
    if (!draftBranch.isDraft && draftBranch.isServerConfirmed) {
      debugPrint(
          'ℹ️ [BranchListNotifier] Branch ${draftBranch.id} is already server-confirmed. Skipping POST /provider/branches.');
      return CreateBranchResponse(
        success: true,
        message: 'Branch already confirmed on server',
        branch: draftBranch,
      );
    }

    // 2. Prevent duplicate simultaneous requests for the same branch
    if (_inFlightBranchCreations.contains(draftBranch.id)) {
      debugPrint(
          '⚠️ [BranchListNotifier] Creation already in progress for branch ${draftBranch.id}. Ignoring duplicate call.');
      return const CreateBranchResponse(
        success: false,
        message: 'Branch creation is already in progress.',
      );
    }

    _inFlightBranchCreations.add(draftBranch.id);
    try {
      ref.read(isBranchCreatingProvider.notifier).state = true;
    } catch (_) {}

    final BranchRepository repo =
        repository ?? ref.read(branchRepositoryProvider);
    try {
      final response = await repo.createBranch(draftBranch);
      if (response.success && response.branch != null) {
        final serverBranch = response.branch!.copyWith(
          isDraft: false,
          enabledServiceCategoryIds:
              draftBranch.enabledServiceCategoryIds.isNotEmpty
                  ? draftBranch.enabledServiceCategoryIds
                  : response.branch!.enabledServiceCategoryIds,
        );
        replaceBranch(draftBranch.id, serverBranch);
        return CreateBranchResponse(
          success: true,
          message: response.message,
          branch: serverBranch,
        );
      }

      // If server returned error or response was lost/timeout, attempt reconciliation
      final reconciled = await _reconcileWithServerBranches(draftBranch, repo);
      if (reconciled != null) {
        return CreateBranchResponse(
          success: true,
          message: 'Branch confirmed from server',
          branch: reconciled,
        );
      }

      return response;
    } catch (e) {
      // Reconcile on exception or timeout before failing
      final reconciled = await _reconcileWithServerBranches(draftBranch, repo);
      if (reconciled != null) {
        return CreateBranchResponse(
          success: true,
          message: 'Branch confirmed from server',
          branch: reconciled,
        );
      }

      return CreateBranchResponse(
        success: false,
        message: 'Failed to create branch: $e',
      );
    } finally {
      _inFlightBranchCreations.remove(draftBranch.id);
      try {
        ref.read(isBranchCreatingProvider.notifier).state = false;
      } catch (_) {}
    }
  }

  Future<BranchModel?> _reconcileWithServerBranches(
    BranchModel draftBranch,
    BranchRepository repo,
  ) async {
    try {
      final serverBranches = await repo.getBranches();
      for (final sb in serverBranches) {
        if (!sb.isDraft &&
            sb.id.isNotEmpty &&
            !state.any((b) => b.id == sb.id && !b.isDraft)) {
          final serverBranch = sb.copyWith(
            isDraft: false,
            enabledServiceCategoryIds:
                draftBranch.enabledServiceCategoryIds.isNotEmpty
                    ? draftBranch.enabledServiceCategoryIds
                    : sb.enabledServiceCategoryIds,
          );
          replaceBranch(draftBranch.id, serverBranch);
          debugPrint(
              '🔄 [BranchListNotifier] Reconciled branch creation from server: ${serverBranch.id}');
          return serverBranch;
        }
      }
    } catch (e) {
      debugPrint('ℹ️ [BranchListNotifier] Reconciliation check error: $e');
    }
    return null;
  }

  void updateBranch(BranchModel updated) {
    state = state.map((b) => b.id == updated.id ? updated : b).toList();
  }

  void renameBranch(String branchId, String newName) {
    state = state
        .map((b) => b.id == branchId ? b.copyWith(name: newName) : b)
        .toList();
  }

  void setBranches(List<BranchModel> newBranches) {
    state = newBranches;
  }

  void syncServerBranches(List<BranchModel> serverBranches) {
    if (serverBranches.isEmpty) return;
    final selectedTypes = ref.read(selectedBusinessTypesProvider);
    final activeCategories =
        selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toSet();

    if (state.length == 1 && state.first.id == 'branch_1') {
      final oldId = state.first.id;
      state = serverBranches.map((b) {
        final effectiveCategories = b.enabledServiceCategoryIds.isNotEmpty
            ? Set<String>.from(b.enabledServiceCategoryIds)
            : (b.isPrimary && activeCategories.isNotEmpty
                ? Set<String>.from(activeCategories)
                : const <String>{});
        return b.copyWith(
          name: b.name.isNotEmpty ? b.name : 'Branch',
          isPrimary: b.isPrimary,
          enabledServiceCategoryIds: effectiveCategories,
        );
      }).toList();

      if (state.isNotEmpty) {
        final primaryBranch = state.firstWhere((b) => b.isPrimary, orElse: () => state.first);
        ref.read(perServiceBusinessDetailsProvider.notifier).migrateBranchId(oldId, primaryBranch.id);

        final allServerCats = state
            .where((b) => !b.isDraft)
            .expand((b) => b.enabledServiceCategoryIds)
            .map(ServiceIdentifiers.normalize)
            .toSet();
        allServerCats.addAll(ref.read(selectedBusinessTypesProvider));
        allServerCats.addAll(ref.read(unsubmittedCategoriesProvider));
        if (allServerCats.isNotEmpty) {
          ref.read(selectedBusinessTypesProvider.notifier).state = allServerCats;
        }
      }
      return;
    }

    final updated = <BranchModel>[];
    final serverIds = serverBranches.map((b) => b.id).toSet();

    for (final sb in serverBranches) {
      // Unique branch identity is branch ID ONLY - never deduplicate by name or address
      final existingIndex = state.indexWhere((b) => b.id == sb.id);
      if (existingIndex != -1) {
        final existing = state[existingIndex];
        // Preserve locally added categories that are unsubmitted or currently selected
        final unsubmitted = ref.read(unsubmittedCategoriesProvider);
        final currentSelected = ref.read(selectedBusinessTypesProvider);
        final locallyAdded = existing.enabledServiceCategoryIds.where((cat) =>
            activeCategories.contains(cat) ||
            unsubmitted.contains(cat) ||
            currentSelected.contains(cat)).toSet();

        // If the branch is a local draft, preserve draft edits; if it is server-confirmed, preserve server categories plus locally added services.
        final effectiveCategories = existing.isDraft && existing.enabledServiceCategoryIds.isNotEmpty
            ? Set<String>.from(existing.enabledServiceCategoryIds)
            : (Set<String>.from(sb.enabledServiceCategoryIds)..addAll(locallyAdded));

        updated.add(existing.copyWith(
          id: sb.id,
          name: sb.name.isNotEmpty
              ? sb.name
              : (existing.name.isNotEmpty ? existing.name : 'Branch'),
          address: sb.address.isNotEmpty ? sb.address : existing.address,
          landmark: sb.landmark.isNotEmpty ? sb.landmark : existing.landmark,
          latitude: sb.latitude ?? existing.latitude,
          longitude: sb.longitude ?? existing.longitude,
          contactNumber: sb.contactNumber.isNotEmpty ? sb.contactNumber : existing.contactNumber,
          whatsappNumber: sb.whatsappNumber.isNotEmpty ? sb.whatsappNumber : existing.whatsappNumber,
          workingDays: sb.workingDays.isNotEmpty ? sb.workingDays : existing.workingDays,
          workingHours: sb.workingHours.isNotEmpty ? sb.workingHours : existing.workingHours,
          isPrimary: sb.isPrimary,
          isDocumentVerified: sb.isDocumentVerified || existing.isDocumentVerified,
          createdAt: sb.createdAt ?? existing.createdAt,
          updatedAt: sb.updatedAt ?? existing.updatedAt,
          status: sb.status ?? existing.status,
          enabledServiceCategoryIds: effectiveCategories,
        ));
      } else {
        final effectiveCategories = sb.enabledServiceCategoryIds.isNotEmpty
            ? Set<String>.from(sb.enabledServiceCategoryIds)
            : (sb.isPrimary && activeCategories.isNotEmpty
                ? Set<String>.from(activeCategories)
                : const <String>{});
        updated.add(sb.copyWith(
          name: sb.name.isNotEmpty ? sb.name : 'Branch',
          isPrimary: sb.isPrimary,
          enabledServiceCategoryIds: effectiveCategories,
        ));
      }
    }
    // Preserve local drafts so user-entered draft information is NOT silently discarded:
    for (final local in state) {
      if (local.isDraft) {
        if (!serverIds.contains(local.id) &&
            !updated.any((b) => b.id == local.id)) {
          updated.add(local);
        }
      }
    }
    final seenBranchIds = <String>{};
    state = updated.where((b) => seenBranchIds.add(b.id)).toList();

    // Synchronize active business types with confirmed server branches
    final allServerCats = state
        .where((b) => !b.isDraft)
        .expand((b) => b.enabledServiceCategoryIds)
        .map(ServiceIdentifiers.normalize)
        .toSet();
    if (allServerCats.isNotEmpty) {
      ref.read(selectedBusinessTypesProvider.notifier).state = allServerCats;
    }
    if (state.isNotEmpty) {
      final currentActive = ref.read(activeBranchTabProvider);
      if (!state.any((b) => b.id == currentActive)) {
        ref.read(activeBranchTabProvider.notifier).state = state.first.id;
      }
    }
  }

  void replaceBranch(String oldId, BranchModel serverBranch) {
    final existingBranch = state.firstWhere(
      (b) => b.id == oldId,
      orElse: () => serverBranch,
    );

    // If server returned duplicate ID belonging to another branch, reject it to avoid ID collision
    final hasCollision = serverBranch.id.isNotEmpty &&
        state.any((b) => b.id == serverBranch.id && b.id != oldId);
    if (hasCollision) {
      debugPrint(
          '⚠️ [BranchListNotifier] Error: Server returned duplicate branch ID (${serverBranch.id}) already belonging to another branch. Preserving existing branch ID ($oldId).');
      return;
    }

    // Never append timestamps to backend branch IDs
    final effectiveId = serverBranch.id.isNotEmpty ? serverBranch.id : oldId;

    // Retain user-entered branch name if server returned empty
    final effectiveName = serverBranch.name.isNotEmpty
        ? serverBranch.name
        : (existingBranch.name.isNotEmpty
            ? existingBranch.name
            : 'Branch');

    final effectiveIsPrimary = serverBranch.isPrimary || existingBranch.isPrimary;

    final effectiveBranch = existingBranch.copyWith(
      id: effectiveId,
      name: effectiveName,
      address: serverBranch.address.isNotEmpty
          ? serverBranch.address
          : existingBranch.address,
      landmark: serverBranch.landmark.isNotEmpty
          ? serverBranch.landmark
          : existingBranch.landmark,
      latitude: serverBranch.latitude ?? existingBranch.latitude,
      longitude: serverBranch.longitude ?? existingBranch.longitude,
      contactNumber: serverBranch.contactNumber.isNotEmpty
          ? serverBranch.contactNumber
          : existingBranch.contactNumber,
      whatsappNumber: serverBranch.whatsappNumber.isNotEmpty
          ? serverBranch.whatsappNumber
          : existingBranch.whatsappNumber,
      workingDays: serverBranch.workingDays.isNotEmpty
          ? serverBranch.workingDays
          : existingBranch.workingDays,
      workingHours: serverBranch.workingHours.isNotEmpty
          ? serverBranch.workingHours
          : existingBranch.workingHours,
      isPrimary: effectiveIsPrimary,
      isDraft: false,
      enabledServiceCategoryIds: serverBranch.enabledServiceCategoryIds.isNotEmpty
          ? serverBranch.enabledServiceCategoryIds
          : existingBranch.enabledServiceCategoryIds,
      status: serverBranch.status ?? existingBranch.status,
      createdAt: serverBranch.createdAt ?? existingBranch.createdAt,
      updatedAt: serverBranch.updatedAt ?? existingBranch.updatedAt,
    );

    state = state.map((b) {
      if (b.id == oldId) {
        return effectiveBranch;
      }
      if (effectiveIsPrimary && b.isPrimary) {
        return b.copyWith(isPrimary: false);
      }
      return b;
    }).toList();

    if (effectiveBranch.id != oldId) {
      ref
          .read(perServiceBusinessDetailsProvider.notifier)
          .migrateBranchId(oldId, effectiveBranch.id);
      ref
          .read(completedBranchServicesProvider.notifier)
          .migrateBranchId(oldId, effectiveBranch.id);
      if (ref.read(activeBranchTabProvider) == oldId) {
        ref.read(activeBranchTabProvider.notifier).state = effectiveBranch.id;
      }
    }
  }

  void setPrimaryBranch(String branchId) {
    state = state.map((b) => b.copyWith(isPrimary: b.id == branchId)).toList();
    final primaryBranch =
        state.firstWhere((b) => b.id == branchId, orElse: () => state.first);
    final detailsNotifier =
        ref.read(perServiceBusinessDetailsProvider.notifier);
    final currentDetails = ref.read(perServiceBusinessDetailsProvider);
    final updatedMap =
        Map<String, ServiceBusinessDetailsModel>.from(currentDetails);
    for (final catId in primaryBranch.enabledServiceCategoryIds) {
      final compositeKey = '${primaryBranch.id}:$catId';
      if (updatedMap.containsKey(compositeKey)) {
        updatedMap[catId] = updatedMap[compositeKey]!;
      }
    }
    detailsNotifier.replaceState(updatedMap);
  }

  Future<PromoteBranchResponse> promoteBranch(String branchId,
      {BranchRepository? repository}) async {
    final cleanId = branchId.trim();
    if (cleanId.isEmpty) {
      return const PromoteBranchResponse(
        success: false,
        message: 'Invalid branch ID',
      );
    }
    final BranchRepository repo =
        repository ?? ref.read(branchRepositoryProvider);
    try {
      final response = await repo.promoteBranch(cleanId);
      if (response.success) {
        state = state.map((b) {
          if (b.id == cleanId) {
            return (response.branch != null)
                ? b.copyWith(
                    isPrimary: true,
                    status: response.branch!.status ?? b.status,
                    updatedAt: response.branch!.updatedAt ?? b.updatedAt,
                  )
                : b.copyWith(isPrimary: true);
          } else {
            return b.copyWith(isPrimary: false);
          }
        }).toList();

        final primaryBranch =
            state.firstWhere((b) => b.id == cleanId, orElse: () => state.first);
        final detailsNotifier =
            ref.read(perServiceBusinessDetailsProvider.notifier);
        final currentDetails = ref.read(perServiceBusinessDetailsProvider);
        final updatedMap =
            Map<String, ServiceBusinessDetailsModel>.from(currentDetails);
        for (final catId in primaryBranch.enabledServiceCategoryIds) {
          final compositeKey = '${primaryBranch.id}:$catId';
          if (updatedMap.containsKey(compositeKey)) {
            updatedMap[catId] = updatedMap[compositeKey]!;
          }
        }
        detailsNotifier.replaceState(updatedMap);
      }
      return response;
    } catch (e) {
      return PromoteBranchResponse(
        success: false,
        message: 'Failed to promote branch: $e',
      );
    }
  }

  Future<DeleteBranchResponse> deleteBranch(String branchId,
      {BranchRepository? repository}) async {
    final cleanId = branchId.trim();
    if (cleanId.isEmpty) {
      return const DeleteBranchResponse(
        success: false,
        message: 'Invalid branch ID',
      );
    }

    if (state.length <= 1) {
      return const DeleteBranchResponse(
        success: false,
        message: 'Cannot delete the only remaining branch.',
      );
    }

    final BranchRepository repo =
        repository ?? ref.read(branchRepositoryProvider);
    try {
      final response = await repo.deleteBranch(cleanId);
      if (response.success) {
        // On HTTP 200: update branch list using data.remaining_branches
        if (response.remainingBranches.isNotEmpty) {
          state = response.remainingBranches;
        } else {
          removeBranch(cleanId);
        }

        // Clean up per-service branch data for the deleted branch
        ref
            .read(perServiceBusinessDetailsProvider.notifier)
            .removeBranchEntries(cleanId);
        ref
            .read(completedBranchServicesProvider.notifier)
            .removeBranchEntries(cleanId);

        // Invalidate branch-dependent providers
        ref.invalidate(branchDetailsProvider(cleanId));
        ref.invalidate(branchServicesPhotosProvider(cleanId));
        ref.invalidate(onboardingCompleteDetailsProvider);

        // Synchronize active business types with remaining branches
        final remainingCats = state
            .expand((b) => b.enabledServiceCategoryIds)
            .map(ServiceIdentifiers.normalize)
            .toSet();
        ref.read(selectedBusinessTypesProvider.notifier).state = remainingCats;

        // If the deleted branch was active in branch navigation, switch to remaining primary branch
        if (state.isNotEmpty) {
          final remainingPrimary = state.firstWhere(
            (b) => b.isPrimary,
            orElse: () => state.first,
          );

          final currentActiveTab = ref.read(activeBranchTabProvider);
          if (currentActiveTab == cleanId) {
            ref.read(activeBranchTabProvider.notifier).state =
                remainingPrimary.id;
          }
        }
      } else {
        // On 404: refresh branch list from server
        if (response.message.toLowerCase().contains('not found') ||
            response.message.contains('404')) {
          repo.getBranches().then((serverBranches) {
            if (serverBranches.isNotEmpty) {
              setBranches(serverBranches);
            }
          }).catchError((_) {});
        }
      }
      return response;
    } catch (e) {
      return DeleteBranchResponse(
        success: false,
        message: 'Failed to delete branch: $e',
      );
    }
  }

  void reconcileWithCategories(Set<String> activeCategories) {
    state = state.map((b) {
      if (b.isPrimary) {
        return b.copyWith(
          enabledServiceCategoryIds: Set<String>.from(activeCategories),
        );
      }
      final updatedServices = b.enabledServiceCategoryIds
          .where((id) => activeCategories.contains(id))
          .toSet();
      return b.copyWith(enabledServiceCategoryIds: updatedServices);
    }).toList();
  }

  bool removeBranch(String branchId) {
    if (state.length <= 1) return false;
    final removing =
        state.firstWhere((b) => b.id == branchId, orElse: () => state.first);
    final filtered = state.where((b) => b.id != branchId).toList();
    if (removing.isPrimary && filtered.isNotEmpty) {
      filtered[0] = filtered[0].copyWith(isPrimary: true);
    }
    state = filtered;
    ref
        .read(perServiceBusinessDetailsProvider.notifier)
        .removeBranchEntries(branchId);
    return true;
  }

  void toggleServiceForBranch(String branchId, String categoryId) {
    state = state.map((b) {
      if (b.id != branchId) return b;
      // Primary branch restriction: Cannot disable services on primary branch
      if (b.isPrimary && b.enabledServiceCategoryIds.contains(categoryId)) {
        return b;
      }
      final currentServices = Set<String>.from(b.enabledServiceCategoryIds);
      if (currentServices.contains(categoryId)) {
        currentServices.remove(categoryId);
      } else {
        currentServices.add(categoryId);
      }
      return b.copyWith(enabledServiceCategoryIds: currentServices);
    }).toList();
  }

  void setServiceEnabledForBranch(
      String branchId, String categoryId, bool enabled) {
    state = state.map((b) {
      if (b.id != branchId) return b;
      // Primary branch restriction: Cannot disable services on primary branch
      if (b.isPrimary && !enabled) {
        return b;
      }
      final currentServices = Set<String>.from(b.enabledServiceCategoryIds);
      if (enabled && !currentServices.contains(categoryId)) {
        currentServices.add(categoryId);
      } else if (!enabled && currentServices.contains(categoryId)) {
        currentServices.remove(categoryId);
      }
      return b.copyWith(enabledServiceCategoryIds: currentServices);
    }).toList();
  }

  void toggleCategory(String branchId, String categoryId, [bool? enabled]) {
    if (enabled != null) {
      setServiceEnabledForBranch(branchId, categoryId, enabled);
    } else {
      toggleServiceForBranch(branchId, categoryId);
    }
  }

  void toggleBranchDocumentVerification(String branchId) {
    state = state
        .map((b) => b.id == branchId
            ? b.copyWith(isDocumentVerified: !b.isDocumentVerified)
            : b)
        .toList();
  }

  void updateBranchDocumentVerification(String branchId, bool isVerified) {
    state = state
        .map((b) => b.id == branchId
            ? b.copyWith(isDocumentVerified: isVerified)
            : b)
        .toList();
  }
}

final branchesProvider =
    NotifierProvider<BranchListNotifier, List<BranchModel>>(() {
  return BranchListNotifier();
});

final activeBranchTabProvider = StateProvider<String>((ref) => 'branch_1');
final isBranchCreatingProvider = StateProvider<bool>((ref) => false);
final showBranchDialogsInTestProvider = StateProvider<bool>((ref) => false);

/// Tracks completed and saved branch-service combinations on the backend.
/// Contains keys in the format "$branchId:$serviceId" and "branch:$branchId".
class CompletedBranchServicesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void markCompleted(String branchId, String serviceId) {
    final norm = ServiceIdentifiers.normalize(serviceId);
    state = {
      ...state,
      '$branchId:$norm',
      'branch:$branchId',
    };
  }

  void markUncompleted(String branchId, String serviceId) {
    final norm = ServiceIdentifiers.normalize(serviceId);
    final key = '$branchId:$norm';
    if (state.contains(key) || state.contains('$branchId:$serviceId')) {
      final updated = Set<String>.from(state);
      updated.remove(key);
      updated.remove('$branchId:$serviceId');
      state = updated;
    }
  }

  void migrateBranchId(String oldBranchId, String newBranchId) {
    if (oldBranchId == newBranchId) return;
    final updated = <String>{};
    for (final key in state) {
      if (key == 'branch:$oldBranchId') {
        updated.add('branch:$newBranchId');
      } else if (key.startsWith('$oldBranchId:')) {
        final suffix = key.substring(oldBranchId.length + 1);
        updated.add('$newBranchId:$suffix');
      } else {
        updated.add(key);
      }
    }
    state = updated;
  }

  void removeBranchEntries(String branchId) {
    final updated = Set<String>.from(state);
    updated.removeWhere((k) => k == 'branch:$branchId' || k.startsWith('$branchId:'));
    state = updated;
  }

  void removeCategoryEntries(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    final updated = Set<String>.from(state);
    updated.removeWhere((k) {
      if (k.contains(':')) {
        final cat = ServiceIdentifiers.normalize(k.split(':').last);
        return cat == norm || cat == categoryId;
      }
      return false;
    });
    state = updated;
  }

  void markBranchCreated(String branchId) {
    state = {
      ...state,
      'branch:$branchId',
    };
  }

  bool isCompleted(String branchId, String serviceId) {
    final norm = ServiceIdentifiers.normalize(serviceId);
    return state.contains('$branchId:$norm') || state.contains('$branchId:$serviceId');
  }

  bool isBranchCreated(String branchId) {
    return state.contains('branch:$branchId');
  }

  void reset() {
    state = {};
  }
}

final completedBranchServicesProvider =
    NotifierProvider<CompletedBranchServicesNotifier, Set<String>>(() {
  return CompletedBranchServicesNotifier();
});

// Global Business Details Notifier & Shared State Provider for Common Business Details
class BusinessDetailsNotifier extends Notifier<BusinessDetailsModel> {
  @override
  BusinessDetailsModel build() {
    final authPhone = ref.read(authNotifierProvider).phoneNumber.trim();
    final defaultPhone = authPhone.isNotEmpty ? authPhone : '9876543210';
    return BusinessDetailsModel(
      businessName: 'ABC Motors',
      ownerName: 'John Davis',
      address: '123, MG Road, Kochi, Kerala- 682016',
      serviceArea: '10km',
      workingDays: 'Mon-Sun',
      workingHours: '09:00 AM - 09:00 PM',
      contactNumbers: [defaultPhone],
      whatsappNumbers: [defaultPhone],
      email: 'example123@gmail.com',
    );
  }

  void updateBusinessName(String name) =>
      state = state.copyWith(businessName: name);
  void updateOwnerName(String name) => state = state.copyWith(ownerName: name);
  void updateAddress(String address) =>
      state = state.copyWith(address: address);
  void updateContactNumber(String number) =>
      state = state.copyWith(contactNumber: number);
  void updateWhatsappNumber(String number) =>
      state = state.copyWith(whatsappNumber: number);
  void updateServiceArea(String area) =>
      state = state.copyWith(serviceArea: area);
  void updateWorkingDays(String days) =>
      state = state.copyWith(workingDays: days);
  void updateWorkingHours(String hours) =>
      state = state.copyWith(workingHours: hours);
  void updateEmail(String email) => state = state.copyWith(email: email);

  /// Update shared common details from individual fields (e.g. from Service 1)
  void updateFromCommonFields({
    String? businessName,
    String? ownerName,
    String? workingDays,
    String? workingHours,
    String? contactNumber,
    String? whatsappNumber,
    String? email,
  }) {
    state = state.copyWith(
      businessName: businessName ?? state.businessName,
      ownerName: ownerName ?? state.ownerName,
      workingDays: workingDays ?? state.workingDays,
      workingHours: workingHours ?? state.workingHours,
      contactNumber: contactNumber ?? state.contactNumber,
      whatsappNumber: whatsappNumber ?? state.whatsappNumber,
      email: email ?? state.email,
    );
  }

  /// Update shared common details from a ServiceBusinessDetailsModel
  void updateFromServiceDetails(ServiceBusinessDetailsModel details) {
    state = state.copyWith(
      businessName: details.businessName,
      ownerName: details.ownerName,
      workingDays: details.workingDays,
      workingHours: details.workingHours,
      contactNumbers: details.contactNumbers.isNotEmpty
          ? details.contactNumbers
          : (details.contactNumber.isNotEmpty
              ? [details.contactNumber]
              : state.contactNumbers),
      whatsappNumbers: details.whatsappNumbers.isNotEmpty
          ? details.whatsappNumbers
          : (details.whatsappNumber.isNotEmpty
              ? [details.whatsappNumber]
              : state.whatsappNumbers),
      email: details.email,
    );
  }

  /// Reset/clear shared details if required
  void clear() {
    state = const BusinessDetailsModel(
      businessName: '',
      ownerName: '',
      workingDays: '',
      workingHours: '',
      contactNumbers: [],
      whatsappNumbers: [],
      email: '',
    );
  }
}

final sharedBusinessDetailsProvider =
    NotifierProvider<BusinessDetailsNotifier, BusinessDetailsModel>(() {
  return BusinessDetailsNotifier();
});

// Legacy and backwards-compatible alias
final businessDetailsProvider = sharedBusinessDetailsProvider;

// Selected Services Catalogue Provider
final serviceCatalogProvider =
    FutureProvider<List<ServiceCatalogItemModel>>((ref) async {
  final repository = ref.watch(onboardingRepositoryProvider);
  final categories = ref.watch(selectedBusinessTypesProvider);
  final branches = ref.watch(branchesProvider);
  final allBranchCategories = <String>{};
  for (final b in branches) {
    allBranchCategories.addAll(b.enabledServiceCategoryIds);
  }
  final combined = {
    ...categories,
    ...allBranchCategories,
  };
  final filteredCategories = Set<String>.from(combined)
    ..remove(ServiceIdentifiers.mechanic);
  return repository.getServiceCatalogForCategories(
    filteredCategories.isEmpty
        ? {ServiceIdentifiers.workshop}
        : filteredCategories,
  );
});

final selectedServicesProvider =
    StateProvider<List<ServiceCatalogItemModel>>((ref) => []);

/// Stores branch-specific service catalog lists including selected states and custom services.
/// Key: branchId -> List<ServiceCatalogItemModel>
final branchServicesProvider =
    StateProvider<Map<String, List<ServiceCatalogItemModel>>>((ref) => {});

// Photo Upload & Price Range Providers (Global & Per-Business Type)
final isMainPhotoUploadedProvider = StateProvider<bool>((ref) => false);
final isSecondaryPhotoUploadedProvider = StateProvider<bool>((ref) => false);
final workPhotosProvider =
    StateProvider<List<String>>((ref) => []);
final startingPriceProvider = StateProvider<String>((ref) => '499');

final businessMainPhotosProvider =
    StateProvider<Map<String, bool>>((ref) => {});
final businessWorkPhotosProvider =
    StateProvider<Map<String, List<String>>>((ref) => {});
final businessMainPhotoPathsProvider =
    StateProvider<Map<String, String>>((ref) => {});
final businessWorkPhotoPathsProvider =
    StateProvider<Map<String, List<String>>>((ref) => {});

/// Helper function to clear previous service and photo selections when business type changes
void resetOnboardingServicesAndPhotos(WidgetRef ref) {
  ref.read(selectedServicesProvider.notifier).state = [];
  ref.read(branchServicesProvider.notifier).state = {};
  ref.read(businessMainPhotosProvider.notifier).state = {};
  ref.read(businessWorkPhotosProvider.notifier).state = {};
  ref.read(businessMainPhotoPathsProvider.notifier).state = {};
  ref.read(businessWorkPhotoPathsProvider.notifier).state = {};
  ref.read(isMainPhotoUploadedProvider.notifier).state = false;
  ref.read(isSecondaryPhotoUploadedProvider.notifier).state = false;
  ref.read(workPhotosProvider.notifier).state = [];
}

// -----------------------------------------------------------------------------
// PER-SERVICE BUSINESS DETAILS NOTIFIER & SMART PREFILL SYSTEM (PURE READS)
// -----------------------------------------------------------------------------
class PerServiceBusinessDetailsNotifier
    extends Notifier<Map<String, ServiceBusinessDetailsModel>> {
  @override
  Map<String, ServiceBusinessDetailsModel> build() {
    return {};
  }

  /// Pure getter: Returns state for (branchId, catId) if present or constructs initial default without mutating state during build
  ServiceBusinessDetailsModel getDetails(String catId, String catTitle,
      {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final compositeKey = '$bId:$catId';
    if (state.containsKey(compositeKey)) {
      return state[compositeKey]!;
    }
    if (state.containsKey(catId) && (bId == 'branch_1' || bId.isEmpty)) {
      return state[catId]!;
    }

    final selectedTypes = ref.read(selectedBusinessTypesProvider);
    final activeCategories =
        selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toList();
    final firstCatId = activeCategories.isNotEmpty
        ? activeCategories.first
        : ServiceIdentifiers.workshop;
    final firstKey = '$bId:$firstCatId';
    final firstEntry = state[firstKey] ??
        state[firstCatId] ??
        (state.values.isNotEmpty ? state.values.first : null);
    final isFirstService = catId == firstCatId;
    final shared = ref.read(sharedBusinessDetailsProvider);

    // Look up canonical branch
    final branchList = ref.read(branchesProvider);
    final BranchModel? branch = branchList.cast<BranchModel?>().firstWhere(
          (b) => b?.id == bId,
          orElse: () => branchList.isNotEmpty ? branchList.first : null,
        );

    final String branchName =
        branch?.name ?? (bId == 'branch_1' ? 'Main Branch' : 'Branch');
    final String defaultBusinessName = (branch != null && !branch.isPrimary)
        ? '$branchName - $catTitle'
        : (ServiceIdentifiers.isWorkshop(catId)
            ? (shared.businessName.isNotEmpty
                ? shared.businessName
                : 'ABC Motors Workshop')
            : (shared.businessName.isNotEmpty
                ? shared.businessName
                : '$catTitle Services'));

    final authPhone = ref.read(authNotifierProvider).phoneNumber.trim();
    final bool isSecondaryBranch = branch != null && !branch.isPrimary;
    final bool isBranchCategoryEnabled = branch?.isCategoryEnabled(catId) ?? true;

    final branchContact = branch?.contactNumber.isNotEmpty == true
        ? [branch!.contactNumber]
        : null;
    final branchWhatsapp = branch?.whatsappNumber.isNotEmpty == true
        ? [branch!.whatsappNumber]
        : null;

    final defaultContact = branchContact ??
        (!isSecondaryBranch && firstEntry != null && firstEntry.contactNumbers.isNotEmpty
            ? firstEntry.contactNumbers
            : (shared.contactNumbers.isNotEmpty
                ? shared.contactNumbers
                : (authPhone.isNotEmpty ? [authPhone] : const <String>[])));

    final defaultWhatsapp = branchWhatsapp ??
        (!isSecondaryBranch && firstEntry != null && firstEntry.whatsappNumbers.isNotEmpty
            ? firstEntry.whatsappNumbers
            : (shared.whatsappNumbers.isNotEmpty
                ? shared.whatsappNumbers
                : (authPhone.isNotEmpty ? [authPhone] : const <String>[])));

    final defaultAddress = (branch?.address.isNotEmpty == true)
        ? branch!.address
        : (!isSecondaryBranch && isFirstService
            ? (firstEntry?.address ?? '123, MG Road, Kochi, Kerala- 682016')
            : '');

    final defaultLandmark = (branch?.landmark.isNotEmpty == true)
        ? branch!.landmark
        : (!isSecondaryBranch && isFirstService ? (firstEntry?.landmark ?? '') : '');

    final defaultWorkingDays = (branch?.workingDays.isNotEmpty == true)
        ? branch!.workingDays
        : (isFirstService
            ? (shared.workingDays.isNotEmpty ? shared.workingDays : 'Mon-Sun')
            : 'Mon-Sat');

    final defaultWorkingHours = (branch?.workingHours.isNotEmpty == true)
        ? branch!.workingHours
        : (isFirstService
            ? (shared.workingHours.isNotEmpty
                ? shared.workingHours
                : '09:00 AM - 09:00 PM')
            : '09:00 AM - 06:00 PM');

    final List<LocationItemModel> defaultLocations = branch != null
        ? [branch.toLocationItemModel().copyWith(isPrimary: true)]
        : (isFirstService
            ? (firstEntry?.locations ??
                const [
                  LocationItemModel(
                    id: 'loc_1',
                    name: 'Primary Location',
                    address: '123, MG Road, Kochi, Kerala- 682016',
                    landmark: '',
                    isPrimary: true,
                  ),
                ])
            : const []);

    return ServiceBusinessDetailsModel(
      id: null,
      providerId: null,
      branchId: bId,
      isEnabled: isBranchCategoryEnabled,
      isConfigured: false,
      categoryId: catId,
      categoryTitle: catTitle,
      businessName: isFirstService
          ? defaultBusinessName
          : (isSecondaryBranch
              ? '$branchName - $catTitle'
              : ''),
      ownerName: isFirstService
          ? (shared.ownerName.isNotEmpty ? shared.ownerName : 'John Davis')
          : '',
      address: defaultAddress,
      landmark: defaultLandmark,
      latitude: branch?.latitude ??
          (!isSecondaryBranch && branch?.isPrimary == true ? firstEntry?.latitude : null),
      longitude: branch?.longitude ??
          (!isSecondaryBranch && branch?.isPrimary == true ? firstEntry?.longitude : null),
      locations: defaultLocations,
      serviceArea: ServiceIdentifiers.requiresServiceArea(catId)
          ? (!isSecondaryBranch && isFirstService
              ? (firstEntry?.serviceArea.isNotEmpty == true
                  ? firstEntry!.serviceArea
                  : (shared.serviceArea.isNotEmpty
                      ? shared.serviceArea
                      : '10km'))
              : '10km')
          : '',
      workingDays: defaultWorkingDays,
      workingHours: defaultWorkingHours,
      contactNumbers: defaultContact,
      whatsappNumbers: defaultWhatsapp,
      email: (!isSecondaryBranch && isFirstService)
          ? (shared.email.isNotEmpty ? shared.email : 'example123@gmail.com')
          : '',
      brands: (!isSecondaryBranch && ServiceIdentifiers.isWorkshop(catId))
          ? const ['Maruti Suzuki', 'Hyundai']
          : const [],
      isManuallyEdited: false,
      prefilledFromCategoryTitle: null,
    );
  }

  void updateDetails(
    String catId,
    ServiceBusinessDetailsModel updated, {
    String? branchId,
    bool isManuallyEdited = true,
    bool clearCoordinates = false,
  }) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final compositeKey = '$bId:$catId';
    final branchList = ref.read(branchesProvider);
    final idx = branchList.indexWhere((b) => b.id == bId);
    final currentB = idx != -1 ? branchList[idx] : null;

    final double? effectiveLat =
        clearCoordinates ? null : (updated.latitude ?? currentB?.latitude);
    final double? effectiveLng =
        clearCoordinates ? null : (updated.longitude ?? currentB?.longitude);

    final updatedModel = updated.copyWith(
      isManuallyEdited: isManuallyEdited,
      latitude: effectiveLat,
      longitude: effectiveLng,
      clearCoordinates: clearCoordinates,
    );

    final Map<String, ServiceBusinessDetailsModel> nextState = Map.from(state);
    nextState[compositeKey] = updatedModel;
    final bool isPrimary = currentB?.isPrimary ?? (bId == 'branch_1');
    if (isPrimary) {
      nextState[catId] = updatedModel;
    }
    state = nextState;

    // Sync physical branch fields to branchesProvider
    if (currentB != null) {
      final updatedBranch = currentB.copyWith(
        address:
            updated.address.isNotEmpty ? updated.address : currentB.address,
        landmark:
            updated.landmark.isNotEmpty ? updated.landmark : currentB.landmark,
        latitude: effectiveLat,
        longitude: effectiveLng,
        clearCoordinates: clearCoordinates,
        workingDays: updated.workingDays.isNotEmpty
            ? updated.workingDays
            : currentB.workingDays,
        workingHours: updated.workingHours.isNotEmpty
            ? updated.workingHours
            : currentB.workingHours,
        contactNumber: updated.contactNumber.isNotEmpty
            ? updated.contactNumber
            : currentB.contactNumber,
        whatsappNumber: updated.whatsappNumber.isNotEmpty
            ? updated.whatsappNumber
            : currentB.whatsappNumber,
      );
      ref.read(branchesProvider.notifier).updateBranch(updatedBranch);
    }
  }

  void removeDeselectedServices(Set<String> activeCategories) {
    final Map<String, ServiceBusinessDetailsModel> nextState = {};
    for (final entry in state.entries) {
      final parts = entry.key.split(':');
      final catId = parts.length > 1 ? parts[1] : parts[0];
      if (activeCategories.contains(catId)) {
        nextState[entry.key] = entry.value;
      }
    }
    state = nextState;
  }

  void removeBranchEntries(String branchId) {
    state = Map.fromEntries(
        state.entries.where((e) => !e.key.startsWith('$branchId:')));
  }

  void removeCategory(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    state = Map.fromEntries(state.entries.where((e) {
      final parts = e.key.split(':');
      final cat = parts.length > 1 ? parts.last : parts.first;
      return ServiceIdentifiers.normalize(cat) != norm;
    }));
  }

  void replaceState(Map<String, ServiceBusinessDetailsModel> newState) {
    state = newState;
  }

  void migrateBranchId(String oldBranchId, String newBranchId) {
    if (oldBranchId == newBranchId) return;
    final Map<String, ServiceBusinessDetailsModel> nextState = {};
    for (final entry in state.entries) {
      if (entry.key.startsWith('$oldBranchId:')) {
        final catId = entry.key.substring('$oldBranchId:'.length);
        nextState['$newBranchId:$catId'] = entry.value;
      } else {
        nextState[entry.key] = entry.value;
      }
    }
    state = nextState;
  }

  void applyBrandsToAllBranches(String categoryId, List<String> brands) {
    final branches = ref.read(branchesProvider);
    final Map<String, ServiceBusinessDetailsModel> nextState = Map.from(state);
    for (final branch in branches) {
      if (branch.enabledServiceCategoryIds.contains(categoryId)) {
        final key = '${branch.id}:$categoryId';
        final current = nextState[key] ??
            getDetails(
                categoryId, categoryId.replaceAll('_', ' ').toUpperCase(),
                branchId: branch.id);
        final updated = current.copyWith(brands: List<String>.from(brands));
        nextState[key] = updated;
        if (branch.id == 'branch_1') {
          nextState[categoryId] = updated;
        }
      }
    }
    state = nextState;
  }

  void applyToAll(String sourceId, List<String> allCatIds, {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final source = getDetails(
        sourceId, sourceId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);

    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    for (final id in allCatIds) {
      final existing = updatedMap['$bId:$id'] ??
          getDetails(id, id.replaceAll('_', ' ').toUpperCase(), branchId: bId);
      final title = existing.categoryTitle;
      final targetRequiresArea = ServiceIdentifiers.requiresServiceArea(id);
      final resolvedServiceArea = targetRequiresArea
          ? (source.serviceArea.isNotEmpty
              ? source.serviceArea
              : (existing.serviceArea.isNotEmpty
                  ? existing.serviceArea
                  : '10km'))
          : '';

      final updated = source.copyWith(
        categoryId: id,
        categoryTitle: title,
        businessName: '${source.businessName} ($title)',
        serviceArea: resolvedServiceArea,
        isManuallyEdited: id == sourceId,
        prefilledFromCategoryTitle: source.categoryTitle,
      );
      updatedMap['$bId:$id'] = updated;
      if (bId == 'branch_1') {
        updatedMap[id] = updated;
      }
    }
    state = updatedMap;
  }

  void copyFrom(String targetId, String sourceId, {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final source = getDetails(
        sourceId, sourceId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final target = getDetails(
        targetId, targetId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final targetRequiresArea = ServiceIdentifiers.requiresServiceArea(targetId);
    final resolvedServiceArea = targetRequiresArea
        ? (source.serviceArea.isNotEmpty
            ? source.serviceArea
            : (target.serviceArea.isNotEmpty ? target.serviceArea : '10km'))
        : '';

    final updated = source.copyWith(
      categoryId: targetId,
      categoryTitle: target.categoryTitle,
      businessName: '${source.businessName} (${target.categoryTitle})',
      serviceArea: resolvedServiceArea,
      isManuallyEdited: true,
      prefilledFromCategoryTitle: source.categoryTitle,
    );
    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    updatedMap['$bId:$targetId'] = updated;
    if (bId == 'branch_1') {
      updatedMap[targetId] = updated;
    }
    state = updatedMap;
  }

  void resetToPrefilled(String catId, String sourceId, {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final source = getDetails(
        sourceId, sourceId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final target = getDetails(catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final targetRequiresArea = ServiceIdentifiers.requiresServiceArea(catId);
    final resolvedServiceArea = targetRequiresArea
        ? (source.serviceArea.isNotEmpty
            ? source.serviceArea
            : (target.serviceArea.isNotEmpty ? target.serviceArea : '10km'))
        : '';

    final updated = source.copyWith(
      categoryId: catId,
      categoryTitle: target.categoryTitle,
      businessName: '${source.businessName} (${target.categoryTitle})',
      serviceArea: resolvedServiceArea,
      isManuallyEdited: false,
      prefilledFromCategoryTitle: source.categoryTitle,
    );
    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    updatedMap['$bId:$catId'] = updated;
    if (bId == 'branch_1') {
      updatedMap[catId] = updated;
    }
    state = updatedMap;
  }

  void addLocation(String catId, LocationItemModel location,
      {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final current = getDetails(catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final sanitizedLoc = ServiceIdentifiers.requiresServiceArea(catId)
        ? location
        : location.copyWith(serviceArea: '');
    final updated = current.copyWith(
      locations: [...current.locations, sanitizedLoc],
      isManuallyEdited: true,
    );
    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    updatedMap['$bId:$catId'] = updated;
    if (bId == 'branch_1') {
      updatedMap[catId] = updated;
    }
    state = updatedMap;
  }

  void updateLocation(String catId, LocationItemModel location,
      {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final current = getDetails(catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final sanitizedLoc = ServiceIdentifiers.requiresServiceArea(catId)
        ? location
        : location.copyWith(serviceArea: '');
    final updatedLocations = current.locations
        .map((loc) => loc.id == sanitizedLoc.id ? sanitizedLoc : loc)
        .toList();
    final updated = current.copyWith(
      locations: updatedLocations,
      isManuallyEdited: true,
    );
    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    updatedMap['$bId:$catId'] = updated;
    if (bId == 'branch_1') {
      updatedMap[catId] = updated;
    }
    state = updatedMap;
  }

  void removeLocation(String catId, String locationId, {String? branchId}) {
    final bId = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : ref.read(activeBranchTabProvider);
    final current = getDetails(catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: bId);
    final updatedLocations =
        current.locations.where((loc) => loc.id != locationId).toList();
    final updated = current.copyWith(
      locations: updatedLocations,
      isManuallyEdited: true,
    );
    final Map<String, ServiceBusinessDetailsModel> updatedMap = Map.from(state);
    updatedMap['$bId:$catId'] = updated;
    if (bId == 'branch_1') {
      updatedMap[catId] = updated;
    }
    state = updatedMap;
  }
}

final perServiceBusinessDetailsProvider = NotifierProvider<
    PerServiceBusinessDetailsNotifier,
    Map<String, ServiceBusinessDetailsModel>>(() {
  return PerServiceBusinessDetailsNotifier();
});

/// Argument class for fetching category-specific business details by category and branch.
class CategoryBusinessDetailsArgs {
  final String categoryId;
  final String branchId;

  const CategoryBusinessDetailsArgs({
    required this.categoryId,
    required this.branchId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBusinessDetailsArgs &&
          runtimeType == other.runtimeType &&
          ServiceIdentifiers.normalize(categoryId) ==
              ServiceIdentifiers.normalize(other.categoryId) &&
          branchId.trim() == other.branchId.trim();

  @override
  int get hashCode =>
      ServiceIdentifiers.normalize(categoryId).hashCode ^ branchId.trim().hashCode;
}

/// Fetches latest category-specific business details from the backend for an active branch & category.
/// Synchronizes retrieved data into [perServiceBusinessDetailsProvider] for the branch.
final categoryBusinessDetailsProvider = FutureProvider.autoDispose
    .family<ServiceBusinessDetailsModel?, CategoryBusinessDetailsArgs>(
        (ref, args) async {
  final cleanBranchId = args.branchId.trim();
  final cleanCategoryId = ServiceIdentifiers.normalize(args.categoryId);
  if (cleanBranchId.isEmpty || cleanCategoryId.isEmpty) {
    return null;
  }
  final repo = ref.watch(onboardingRepositoryProvider);
  final details = await repo.fetchCategoryBusinessDetails(
    categoryId: cleanCategoryId,
    branchId: cleanBranchId,
  );
  if (details != null) {
    ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
          cleanCategoryId,
          details,
          branchId: cleanBranchId,
          isManuallyEdited: true,
        );
  }
  return details;
});

// -----------------------------------------------------------------------------
// PER-SERVICE STAFF NOTIFIER (PURE READS)
// -----------------------------------------------------------------------------
class PerServiceStaffNotifier extends Notifier<Map<String, ServiceStaffModel>> {
  @override
  Map<String, ServiceStaffModel> build() {
    return {};
  }

  String _staffKey(String catId, [String? branchId]) {
    if (branchId != null && branchId.isNotEmpty && branchId != 'all') {
      return '$branchId:$catId';
    }
    return catId;
  }

  /// Pure getter: Returns state[key] if present or constructs default without mutating state during build
  ServiceStaffModel getStaff(String catId, String catTitle, {String? branchId}) {
    final key = _staffKey(catId, branchId);
    if (state.containsKey(key)) {
      return state[key]!;
    }
    if ((branchId == null || branchId.isEmpty) && state.containsKey(catId)) {
      return state[catId]!;
    }

    String primaryRole = 'Staff Members';
    String secondaryRole = 'Supervisors';

    final normalized = ServiceIdentifiers.normalize(catId);
    switch (normalized) {
      case ServiceIdentifiers.workshop:
        primaryRole = 'Mechanics';
        secondaryRole = 'Workshop Supervisors';
        break;
      case ServiceIdentifiers.towing:
        primaryRole = 'Towing Trucks & Drivers';
        secondaryRole = 'Recovery Operators';
        break;
      case ServiceIdentifiers.fuel:
        primaryRole = 'Fuel Service Staff';
        secondaryRole = 'Hazmat Operators';
        break;
      case ServiceIdentifiers.taxiService:
        primaryRole = 'Taxi Drivers';
        secondaryRole = 'Fleet Cars';
        break;
      case ServiceIdentifiers.vehicleCare:
      case ServiceIdentifiers.doorstepService:
        primaryRole = 'Wash & Detailing Operators';
        secondaryRole = 'Cleaning Specialists';
        break;
      default:
        primaryRole = '$catTitle Specialists';
        secondaryRole = 'Supervisors';
    }

    return ServiceStaffModel(
      categoryId: catId,
      categoryTitle: catTitle,
      primaryRole: primaryRole,
      secondaryRole: secondaryRole,
      primaryCount: 2,
      secondaryCount: 1,
      is24x7Available: true,
    );
  }

  void updatePrimaryCount(String catId, int count, {String? branchId}) {
    final safeCount = count < 0 ? 0 : count;
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase(), branchId: branchId);
    final key = _staffKey(catId, branchId);
    final updated = current.copyWith(primaryCount: safeCount);
    state = {...state, key: updated};
  }

  void updateSecondaryCount(String catId, int count, {String? branchId}) {
    final safeCount = count < 0 ? 0 : count;
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase(), branchId: branchId);
    final key = _staffKey(catId, branchId);
    final updated = current.copyWith(secondaryCount: safeCount);
    state = {...state, key: updated};
  }

  void updateBranchStaffCount(String catId, String locationId, int count) {
    final safeCount = count < 0 ? 0 : count;
    updatePrimaryCount(catId, safeCount, branchId: locationId);
  }

  void set24x7Available(String catId, bool available, {String? branchId}) {
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase(), branchId: branchId);
    final key = _staffKey(catId, branchId);
    final updated = current.copyWith(is24x7Available: available);
    state = {...state, key: updated};
  }

  void assignStaffMember(String catId, StaffMemberItemModel member) {
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase());
    state = {
      ...state,
      catId: current.copyWith(
        assignedStaff: [...current.assignedStaff, member],
      ),
    };
  }

  void removeStaffMember(String catId, String memberId) {
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase());
    state = {
      ...state,
      catId: current.copyWith(
        assignedStaff:
            current.assignedStaff.where((m) => m.id != memberId).toList(),
      ),
    };
  }

  void toggleStaffMemberAvailability(String catId, String memberId) {
    final current = getStaff(catId, catId.replaceAll('_', ' ').toUpperCase());
    final updated = current.assignedStaff.map((m) {
      if (m.id == memberId) {
        return m.copyWith(isAvailable: !m.isAvailable);
      }
      return m;
    }).toList();
    state = {...state, catId: current.copyWith(assignedStaff: updated)};
  }

  void removeDeselectedServices(Set<String> activeCategories) {
    state = Map.fromEntries(
        state.entries.where((e) => activeCategories.contains(e.key)));
  }

  void removeCategory(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    state = Map.fromEntries(state.entries
        .where((e) => ServiceIdentifiers.normalize(e.key) != norm));
  }

  /// Builds complete aggregated staff availability request payload for all active categories and branches
  StaffAvailabilityRequestModel buildStaffAvailabilityRequest({
    required List<String> activeCategories,
    required List<BranchModel> allBranches,
  }) {
    final Map<String, ServiceStaffModel> result = {};
    final perServiceMap = ref.read(perServiceBusinessDetailsProvider);
    String fallbackBackendBranchId = '';
    for (final entry in perServiceMap.entries) {
      if (entry.key.contains(':')) {
        final prefix = entry.key.split(':').first;
        if (prefix.startsWith('branch_') && prefix != 'branch_1') {
          fallbackBackendBranchId = prefix;
          break;
        }
      }
    }

    for (final catId in activeCategories) {
      // Strictly include ONLY branches where this category is enabled
      final targetBranches = allBranches
          .where((b) => b.enabledServiceCategoryIds.contains(catId))
          .toList();
      if (targetBranches.isEmpty) continue;

      final primaryBranch = targetBranches.firstWhere(
        (b) => b.isPrimary,
        orElse: () => targetBranches.first,
      );

      final catTitle = ServiceIdentifiers.getDisplayName(catId);
      final primaryStaff =
          getStaff(catId, catTitle, branchId: primaryBranch.id);

      final Map<String, int> allocationMap = {};
      for (final b in targetBranches) {
        final effectiveId = (b.id == 'branch_1' && fallbackBackendBranchId.isNotEmpty)
            ? fallbackBackendBranchId
            : b.id;
        final bStaff = getStaff(catId, catTitle, branchId: b.id);
        allocationMap[effectiveId] = bStaff.primaryCount;
      }

      result[catId] = ServiceStaffModel(
        categoryId: catId,
        categoryTitle: catTitle,
        primaryRole: primaryStaff.primaryRole,
        secondaryRole: primaryStaff.secondaryRole,
        primaryCount: primaryStaff.primaryCount,
        secondaryCount: primaryStaff.secondaryCount,
        is24x7Available: primaryStaff.is24x7Available,
        assignedStaff: primaryStaff.assignedStaff,
        branchStaffAllocation: allocationMap,
      );
    }

    return StaffAvailabilityRequestModel(staffAvailability: result);
  }
}

final perServiceStaffProvider =
    NotifierProvider<PerServiceStaffNotifier, Map<String, ServiceStaffModel>>(
        () {
  return PerServiceStaffNotifier();
});

// -----------------------------------------------------------------------------
// STAFF AVAILABILITY SUBMISSION NOTIFIER
// -----------------------------------------------------------------------------
class StaffAvailabilitySubmissionState {
  final bool isLoading;
  final String? errorMessage;
  final StaffAvailabilityResponse? lastResponse;

  const StaffAvailabilitySubmissionState({
    this.isLoading = false,
    this.errorMessage,
    this.lastResponse,
  });

  StaffAvailabilitySubmissionState copyWith({
    bool? isLoading,
    String? errorMessage,
    StaffAvailabilityResponse? lastResponse,
  }) {
    return StaffAvailabilitySubmissionState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastResponse: lastResponse ?? this.lastResponse,
    );
  }
}

class StaffAvailabilitySubmissionNotifier
    extends Notifier<StaffAvailabilitySubmissionState> {
  @override
  StaffAvailabilitySubmissionState build() {
    return const StaffAvailabilitySubmissionState();
  }

  Future<StaffAvailabilityResponse> submitStaffAvailability(
      StaffAvailabilityRequestModel request) async {
    if (state.isLoading) {
      return const StaffAvailabilityResponse(
        success: false,
        message: 'Submission already in progress.',
      );
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final repo = ref.read(onboardingRepositoryProvider);
      final response = await repo.submitStaffAvailability(request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          lastResponse: response,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          lastResponse: response,
          errorMessage: response.message,
        );
      }
      return response;
    } catch (e) {
      final errorMsg = 'Failed to submit staff availability: $e';
      final failureResponse = StaffAvailabilityResponse(
        success: false,
        message: errorMsg,
      );
      state = state.copyWith(
        isLoading: false,
        lastResponse: failureResponse,
        errorMessage: errorMsg,
      );
      return failureResponse;
    }
  }
}

final staffAvailabilitySubmissionProvider = NotifierProvider<
    StaffAvailabilitySubmissionNotifier, StaffAvailabilitySubmissionState>(() {
  return StaffAvailabilitySubmissionNotifier();
});

// -----------------------------------------------------------------------------
// PER-SERVICE DOCUMENTS NOTIFIER (PURE READS)
// -----------------------------------------------------------------------------
class PerServiceDocumentsNotifier
    extends Notifier<Map<String, List<DocumentItemModel>>> {
  @override
  Map<String, List<DocumentItemModel>> build() {
    return {};
  }

  /// Pure getter: Returns state[key] if present or constructs standard default checklist without mutating state during build
  List<DocumentItemModel> getDocuments(String catId, String catTitle,
      {String? branchId}) {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;

    if (state.containsKey(effectiveKey)) {
      return state[effectiveKey]!;
    }

    if (branchId != null && branchId.isNotEmpty && branchId != 'all') {
      final branches = ref.read(branchesProvider);
      final match = branches.where((b) => b.id == branchId);
      final branchName = match.isNotEmpty ? match.first.name : 'Branch';

      // Check if branch documents were returned by backend server
      final Map<String, DocumentItemModel> hydratedBranchDocs = {};
      DocumentItemModel buildBranchDoc({
        required String docTypeSuffix,
        required String title,
        required String subtitle,
      }) {
        return hydratedBranchDocs[docTypeSuffix] ??
            DocumentItemModel(
              id: '${branchId}_$docTypeSuffix',
              title: title,
              subtitle: subtitle,
              iconSvgPath: AppIcons.aadharSvg,
              isRequired: false,
              isUploaded: false,
              branchId: branchId,
            );
      }

      try {
        final serverData = ref.read(onboardingCompleteDetailsProvider).value?.data;
        if (serverData != null && serverData.documents.isNotEmpty) {
          final branchTemplates = <String, Map<String, String>>{
            'trade_license': {
              'title': '$branchName Municipal Trade License',
              'subtitle': 'Upload valid commercial / shop establishment license (Optional)',
            },
            'lease_agreement': {
              'title': '$branchName Lease / Possession Proof',
              'subtitle': 'Upload commercial lease agreement or electricity bill (Optional)',
            },
            'fire_noc': {
              'title': '$branchName Fire & Safety Clearance',
              'subtitle': 'Upload Fire Safety NOC for branch premises (Optional)',
            },
          };

          for (final sDoc in serverData.documents) {
            if (sDoc.branchId == branchId) {
              final docType = sDoc.documentType.toLowerCase();
              final title = sDoc.title.toLowerCase();
              String? matchedKey;
              if (docType.contains('trade_license') || title.contains('trade')) {
                matchedKey = 'trade_license';
              } else if (docType.contains('lease_agreement') || title.contains('lease')) {
                matchedKey = 'lease_agreement';
              } else if (docType.contains('fire_noc') || title.contains('fire')) {
                matchedKey = 'fire_noc';
              }
              if (matchedKey != null && !hydratedBranchDocs.containsKey(matchedKey)) {
                final tpl = branchTemplates[matchedKey]!;
                hydratedBranchDocs[matchedKey] = DocumentItemModel(
                  id: '${branchId}_$matchedKey',
                  title: tpl['title']!,
                  subtitle: tpl['subtitle']!,
                  iconSvgPath: AppIcons.aadharSvg,
                  isRequired: false,
                  isUploaded: true,
                  remoteDocumentId: sDoc.id,
                  remoteFilePath: sDoc.filePath,
                  remoteStatus: sDoc.status,
                  remoteFileUrl: sDoc.fileUrl,
                  fileName: sDoc.originalFilename,
                  uploadStatus: DocumentUploadStatus.uploaded,
                  branchId: branchId,
                );
              }
            }
          }
        }
      } catch (_) {}

      return [
        buildBranchDoc(
          docTypeSuffix: 'trade_license',
          title: '$branchName Municipal Trade License',
          subtitle: 'Upload valid commercial / shop establishment license (Optional)',
        ),
        buildBranchDoc(
          docTypeSuffix: 'lease_agreement',
          title: '$branchName Lease / Possession Proof',
          subtitle: 'Upload commercial lease agreement or electricity bill (Optional)',
        ),
        buildBranchDoc(
          docTypeSuffix: 'fire_noc',
          title: '$branchName Fire & Safety Clearance',
          subtitle: 'Upload Fire Safety NOC for branch premises (Optional)',
        ),
      ];
    }

    final bool isDriverOrMechanic = ServiceIdentifiers.isMechanic(catId) ||
        ServiceIdentifiers.isDriver(catId);

    if (isDriverOrMechanic) {
      return [
        const DocumentItemModel(
          id: 'aadhar',
          title: 'Aadhaar Card',
          subtitle: 'Upload front & back side of the Aadhaar Card',
          iconSvgPath: AppIcons.aadharSvg,
          isRequired: true,
          isUploaded: false,
        ),
        const DocumentItemModel(
          id: 'license',
          title: 'Driving License',
          subtitle: 'Upload valid Driving License',
          iconSvgPath: AppIcons.aadharSvg,
          isRequired: true,
          isUploaded: false,
        ),
        const DocumentItemModel(
          id: 'experience',
          title: 'Experience Certificate',
          subtitle: 'Upload experience certificate (Optional)',
          iconSvgPath: AppIcons.experienceSvg,
          isRequired: false,
          isUploaded: false,
        ),
        const DocumentItemModel(
          id: 'technical',
          title: 'Technical Certificate',
          subtitle: 'Upload relevant technical or training certificate.(if any)',
          iconSvgPath: AppIcons.technicalSvg,
          isRequired: false,
          isUploaded: false,
        ),
        const DocumentItemModel(
          id: 'workshop_proof',
          title: 'Workshop Association Proof',
          subtitle: 'Workshop ID Card / Employment Letter',
          iconSvgPath: AppIcons.workshopAssociationSvg,
          isRequired: false,
          isUploaded: false,
        ),
      ];
    }

    // Common Provider-Level Documents for all 17 services (except Driver and Mechanic)
    // 1. Check if owner documents were already selected or uploaded in any other service tab in local state
    DocumentItemModel? existingAadhaar;
    DocumentItemModel? existingLicense;

    for (final docList in state.values) {
      for (final d in docList) {
        if ((d.id == 'aadhar' || d.title.toLowerCase().contains('aadhaar') || d.title.toLowerCase().contains('aadhar')) &&
            (d.isUploaded || (d.localFilePath != null && d.localFilePath!.isNotEmpty))) {
          existingAadhaar ??= d;
        }
        if ((d.id == 'license' || d.id == 'driving_license' || d.title.toLowerCase().contains('driving')) &&
            (d.isUploaded || (d.localFilePath != null && d.localFilePath!.isNotEmpty))) {
          existingLicense ??= d;
        }
      }
    }

    // 2. Check if owner documents were returned by backend server in onboardingCompleteDetailsProvider
    try {
      final serverData = ref.read(onboardingCompleteDetailsProvider).value?.data;
      if (serverData != null && serverData.documents.isNotEmpty) {
        for (final sDoc in serverData.documents) {
          if (sDoc.branchId == null || sDoc.branchId!.isEmpty) {
            final docType = sDoc.documentType.toLowerCase();
            final title = sDoc.title.toLowerCase();
            if (docType == 'aadhar' || title.contains('aadhaar') || title.contains('aadhar')) {
              existingAadhaar ??= DocumentItemModel(
                id: 'aadhar',
                title: 'Aadhaar Card',
                subtitle: 'Upload front & back side of the Aadhaar Card',
                iconSvgPath: AppIcons.aadharSvg,
                isRequired: true,
                isUploaded: true,
                remoteDocumentId: sDoc.id,
                remoteFilePath: sDoc.filePath,
                remoteStatus: sDoc.status,
                remoteFileUrl: sDoc.fileUrl,
                fileName: sDoc.originalFilename,
                uploadStatus: DocumentUploadStatus.uploaded,
              );
            }
            if (docType == 'driving_license' || docType == 'license' || title.contains('driving')) {
              existingLicense ??= DocumentItemModel(
                id: 'license',
                title: 'Driving License',
                subtitle: 'Upload valid Driving License (Optional)',
                iconSvgPath: AppIcons.aadharSvg,
                isRequired: false,
                isUploaded: true,
                remoteDocumentId: sDoc.id,
                remoteFilePath: sDoc.filePath,
                remoteStatus: sDoc.status,
                remoteFileUrl: sDoc.fileUrl,
                fileName: sDoc.originalFilename,
                uploadStatus: DocumentUploadStatus.uploaded,
              );
            }
          }
        }
      }
    } catch (_) {}

    return [
      existingAadhaar ??
          const DocumentItemModel(
            id: 'aadhar',
            title: 'Aadhaar Card',
            subtitle: 'Upload front & back side of the Aadhaar Card',
            iconSvgPath: AppIcons.aadharSvg,
            isRequired: true,
            isUploaded: false,
          ),
      existingLicense ??
          const DocumentItemModel(
            id: 'license',
            title: 'Driving License',
            subtitle: 'Upload valid Driving License (Optional)',
            iconSvgPath: AppIcons.aadharSvg,
            isRequired: false,
            isUploaded: false,
          ),
    ];
  }

  void selectDocumentFile({
    required String catId,
    required String docId,
    required File file,
    String? originalFileName,
    int? fileSizeBytes,
    String? branchId,
  }) {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;
    final fileName = originalFileName ?? file.path.split(RegExp(r'[/\\]')).last;
    final fileSize =
        fileSizeBytes ?? (file.existsSync() ? file.lengthSync() : 0);

    final currentList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);
    final updatedList = currentList.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          localFilePath: file.path,
          fileName: fileName,
          fileSizeBytes: fileSize,
          branchId: branchId,
          uploadStatus: DocumentUploadStatus.selected,
          errorMessage: null,
        );
      }
      return doc;
    }).toList();

    final newState = {...state, effectiveKey: updatedList};
    if (branchId == null || branchId.isEmpty || branchId == 'all') {
      final selectedTypes = {
        ...ref.read(selectedBusinessTypesProvider),
        ...state.keys.map((k) => k.split(':').first),
      };
      for (final otherCat in selectedTypes) {
        if (otherCat != catId &&
            !ServiceIdentifiers.isDriver(otherCat) &&
            !ServiceIdentifiers.isMechanic(otherCat)) {
          final otherList = getDocuments(
              otherCat, otherCat.replaceAll('_', ' ').toUpperCase(),
              branchId: null);
          newState[otherCat] = otherList.map((d) {
            if (d.id == docId) {
              return updatedList.firstWhere((u) => u.id == docId, orElse: () => d);
            }
            return d;
          }).toList();
        }
      }
    }
    state = newState;
  }

  Future<DocumentUploadResponse> uploadDocumentFile({
    required String catId,
    required String docId,
    required File file,
    String? originalFileName,
    String? branchId,
    String? title,
  }) async {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;
    final fileName = originalFileName ?? file.path.split(RegExp(r'[/\\]')).last;
    final fileSize = file.existsSync() ? file.lengthSync() : 0;

    // 1. Mark as uploading
    final currentList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);
    final uploadingList = currentList.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          localFilePath: file.path,
          fileName: fileName,
          fileSizeBytes: fileSize,
          branchId: branchId,
          uploadStatus: DocumentUploadStatus.uploading,
          errorMessage: null,
        );
      }
      return doc;
    }).toList();
    state = {...state, effectiveKey: uploadingList};

    // 2. Call repository
    final repo = ref.read(onboardingRepositoryProvider);
    final response = await repo.uploadDocument(
      documentType: docId,
      file: file,
      branchId: branchId,
      categoryId: catId,
      title: title,
    );

    // 3. Update state based on response
    final latestList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);
    final updatedList = latestList.map((doc) {
      if (doc.id == docId) {
        if (response.success && response.data.isNotEmpty) {
          final item = response.data.first;
          return doc.copyWith(
            isUploaded: true,
            uploadStatus: DocumentUploadStatus.uploaded,
            remoteDocumentId: item.id,
            remoteFilePath: item.filePath,
            remoteStatus: item.status,
            branchId: item.branchId ?? branchId,
            errorMessage: null,
          );
        } else {
          return doc.copyWith(
            isUploaded: false,
            uploadStatus: DocumentUploadStatus.failed,
            errorMessage: response.message.isNotEmpty
                ? response.message
                : 'Upload failed. Please try again.',
          );
        }
      }
      return doc;
    }).toList();

    final newState = {...state, effectiveKey: updatedList};
    if (branchId == null || branchId.isEmpty || branchId == 'all') {
      final selectedTypes = {
        ...ref.read(selectedBusinessTypesProvider),
        ...state.keys.map((k) => k.split(':').first),
      };
      for (final otherCat in selectedTypes) {
        if (otherCat != catId &&
            !ServiceIdentifiers.isDriver(otherCat) &&
            !ServiceIdentifiers.isMechanic(otherCat)) {
          final otherList = getDocuments(
              otherCat, otherCat.replaceAll('_', ' ').toUpperCase(),
              branchId: null);
          newState[otherCat] = otherList.map((d) {
            if (d.id == docId) {
              return updatedList.firstWhere((u) => u.id == docId, orElse: () => d);
            }
            return d;
          }).toList();
        }
      }
    }
    state = newState;

    // If branch documents are uploaded, update branch compliance flag
    if (branchId != null && branchId.isNotEmpty && branchId != 'all') {
      final anyUploaded = updatedList.any((d) => d.isUploaded);
      if (anyUploaded) {
        ref
            .read(branchesProvider.notifier)
            .updateBranchDocumentVerification(branchId, true);
      }
    }

    return response;
  }

  Future<DocumentUploadResponse?> retryUpload({
    required String catId,
    required String docId,
    String? branchId,
  }) async {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;
    final currentList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);
    final match = currentList.where((d) => d.id == docId);
    if (match.isEmpty) return null;
    final doc = match.first;

    if (doc.localFilePath == null || doc.localFilePath!.isEmpty) {
      return null;
    }

    final file = File(doc.localFilePath!);
    if (!file.existsSync()) {
      final updatedList = currentList.map((d) {
        if (d.id == docId) {
          return d.copyWith(
            uploadStatus: DocumentUploadStatus.failed,
            errorMessage: 'Local file no longer exists. Please re-select.',
          );
        }
        return d;
      }).toList();
      state = {...state, effectiveKey: updatedList};
      return null;
    }

    return uploadDocumentFile(
      catId: catId,
      docId: docId,
      file: file,
      originalFileName: doc.fileName,
      branchId: branchId ?? doc.branchId,
      title: doc.title,
    );
  }

  void removeDocument(String catId, String docId, {String? branchId}) {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;
    final currentList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);
    final updatedList = currentList.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          isUploaded: false,
          uploadStatus: DocumentUploadStatus.idle,
          clearLocalFile: true,
          errorMessage: null,
        );
      }
      return doc;
    }).toList();
    state = {...state, effectiveKey: updatedList};

    if (branchId != null && branchId.isNotEmpty && branchId != 'all') {
      ref
          .read(branchesProvider.notifier)
          .updateBranchDocumentVerification(branchId, false);
    }
  }

  void toggleDocument(String catId, String docId, {String? branchId}) {
    final effectiveKey =
        (branchId != null && branchId.isNotEmpty && branchId != 'all')
            ? '$catId:$branchId'
            : catId;
    final currentList = getDocuments(
        catId, catId.replaceAll('_', ' ').toUpperCase(),
        branchId: branchId);

    final updated = currentList.map((doc) {
      if (doc.id == docId) {
        final newUploaded = !doc.isUploaded;
        return doc.copyWith(
          isUploaded: newUploaded,
          uploadStatus: newUploaded
              ? DocumentUploadStatus.uploaded
              : DocumentUploadStatus.idle,
          fileName: newUploaded ? '${doc.id}.png' : null,
        );
      }
      return doc;
    }).toList();

    state = {...state, effectiveKey: updated};
  }

  void removeDeselectedServices(Set<String> activeCategories) {
    state = Map.fromEntries(state.entries.where((e) {
      final cat = e.key.contains(':') ? e.key.split(':').first : e.key;
      return activeCategories.contains(cat);
    }));
  }

  void removeCategory(String categoryId) {
    final norm = ServiceIdentifiers.normalize(categoryId);
    state = Map.fromEntries(state.entries.where((e) {
      final keyCat = e.key.contains(':') ? e.key.split(':').last : e.key;
      return ServiceIdentifiers.normalize(keyCat) != norm;
    }));
  }
}

final perServiceDocumentsProvider = NotifierProvider<
    PerServiceDocumentsNotifier, Map<String, List<DocumentItemModel>>>(() {
  return PerServiceDocumentsNotifier();
});

/// Reconciles all onboarding state with the currently selected business types:
/// - Prunes deselected service IDs from branches' enabledServiceCategoryIds
/// - Purges deselected service details, staff allocations, and documents
/// - Purges deselected services from selectedServicesProvider
void reconcileSelectedBusinessTypes(dynamic ref, Set<String> selectedTypes) {
  final activeCategories =
      selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toSet();
  if (activeCategories.isEmpty) {
    activeCategories.add(ServiceIdentifiers.workshop);
  }

  // 1. Reconcile branches enabledServiceCategoryIds
  ref.read(branchesProvider.notifier).reconcileWithCategories(activeCategories);

  // 2. Remove deselected services from perServiceBusinessDetailsProvider
  ref
      .read(perServiceBusinessDetailsProvider.notifier)
      .removeDeselectedServices(activeCategories);

  // 3. Remove deselected services from staff & docs
  ref
      .read(perServiceStaffProvider.notifier)
      .removeDeselectedServices(activeCategories);
  ref
      .read(perServiceDocumentsProvider.notifier)
      .removeDeselectedServices(activeCategories);

  // 4. Remove deselected services from selectedServicesProvider & branchServicesProvider
  final currentServices = ref.read(selectedServicesProvider);
  final filteredServices = currentServices
      .where((s) => activeCategories.contains(s.categoryId) || s.categoryId == 'custom')
      .toList();
  if (filteredServices.length != currentServices.length) {
    ref.read(selectedServicesProvider.notifier).state = filteredServices;
  }

  final branchServicesMap = ref.read(branchServicesProvider);
  if (branchServicesMap.isNotEmpty) {
    final updatedMap = <String, List<ServiceCatalogItemModel>>{};
    for (final entry in branchServicesMap.entries) {
      updatedMap[entry.key] = entry.value
          .where((s) => activeCategories.contains(s.categoryId) || s.categoryId == 'custom')
          .toList();
    }
    ref.read(branchServicesProvider.notifier).state = updatedMap;
  }
}

// -----------------------------------------------------------------------------
// SERVICE COMPLETION STATUS PROVIDER
// -----------------------------------------------------------------------------
class ServiceCompletionInfo {
  const ServiceCompletionInfo({
    required this.categoryId,
    required this.categoryTitle,
    required this.isDetailsComplete,
    required this.isServicesComplete,
    required this.isStaffComplete,
    required this.isDocsComplete,
    required this.totalDocs,
    required this.uploadedDocs,
    required this.verifiedDocs,
  });

  final String categoryId;
  final String categoryTitle;
  final bool isDetailsComplete;
  final bool isServicesComplete;
  final bool isStaffComplete;
  final bool isDocsComplete;
  final int totalDocs;
  final int uploadedDocs;
  final int verifiedDocs;

  bool get isFullyComplete =>
      isDetailsComplete &&
      isServicesComplete &&
      isStaffComplete &&
      isDocsComplete;
}

final serviceCompletionMapProvider =
    Provider<Map<String, ServiceCompletionInfo>>((ref) {
  final selectedTypes = ref.watch(selectedBusinessTypesProvider);
  final activeCategories =
      selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toList();
  if (activeCategories.isEmpty) {
    activeCategories.add(ServiceIdentifiers.workshop);
  }

  final detailsMap = ref.watch(perServiceBusinessDetailsProvider);
  final detailsNotifier = ref.read(perServiceBusinessDetailsProvider.notifier);

  final staffMap = ref.watch(perServiceStaffProvider);
  final staffNotifier = ref.read(perServiceStaffProvider.notifier);

  final docsMap = ref.watch(perServiceDocumentsProvider);
  final docsNotifier = ref.read(perServiceDocumentsProvider.notifier);

  final services = ref.watch(selectedServicesProvider);

  final Map<String, ServiceCompletionInfo> result = {};

  for (final catId in activeCategories) {
    final String catTitle = catId.replaceAll('_', ' ').toUpperCase();
    final details =
        detailsMap[catId] ?? detailsNotifier.getDetails(catId, catTitle);
    final bool isEv = ServiceIdentifiers.isEvCharging(catId);
    final bool isTow = ServiceIdentifiers.isTowing(catId);
    final bool isDetailing = ServiceIdentifiers.isVehicleDetailing(catId);
    final bool isMarketplace = ServiceIdentifiers.isMarketplace(catId);

    final bool isRental = ServiceIdentifiers.isRental(catId);
    final bool isFuel = ServiceIdentifiers.isFuel(catId);
    final bool isTaxi = ServiceIdentifiers.isTaxi(catId);
    final bool isParking = ServiceIdentifiers.isParking(catId);
    final bool isScrap = ServiceIdentifiers.isVehicleScrap(catId);

    final branches = ref.watch(branchesProvider);
    final branchesOfferingCat = branches
        .where((b) => b.enabledServiceCategoryIds.contains(catId))
        .toList();

    bool isDetailsDone = true;
    final branchesToCheck = branchesOfferingCat.isNotEmpty
        ? branchesOfferingCat
        : (branches.isNotEmpty ? [branches.first] : const <BranchModel>[]);

    if (branchesToCheck.isEmpty) {
      final details =
          detailsMap[catId] ?? detailsNotifier.getDetails(catId, catTitle);
      isDetailsDone = details.businessName.trim().isNotEmpty &&
          details.contactNumber.trim().isNotEmpty &&
          details.whatsappNumber.trim().isNotEmpty;
    } else {
      for (final branch in branchesToCheck) {
        final bKey = '${branch.id}:$catId';
        final bDetails = detailsMap[bKey] ??
            (branch.isPrimary && detailsMap.containsKey(catId)
                ? detailsMap[catId]!
                : detailsNotifier.getDetails(catId, catTitle,
                    branchId: branch.id));

        bool bDone = bDetails.businessName.trim().isNotEmpty &&
            bDetails.contactNumber.trim().isNotEmpty &&
            bDetails.whatsappNumber.trim().isNotEmpty;

        final normalizedCatId = ServiceIdentifiers.normalize(catId);
        const brandServiceIds = {
          ServiceIdentifiers.workshop,
          ServiceIdentifiers.taxiService,
          ServiceIdentifiers.driver,
          ServiceIdentifiers.vehicleDetailing,
          ServiceIdentifiers.rental,
          ServiceIdentifiers.marketplace,
          ServiceIdentifiers.accessories,
          ServiceIdentifiers.vehicleCare,
          ServiceIdentifiers.doorstepService,
          ServiceIdentifiers.serviceStation,
        };
        if (brandServiceIds.contains(normalizedCatId)) {
          bDone = bDone && bDetails.brands.isNotEmpty;
        }

        const expServiceIds = {
          ServiceIdentifiers.workshop,
          ServiceIdentifiers.vehicleCare,
          ServiceIdentifiers.tyreRepair,
          ServiceIdentifiers.pollutionCheck,
          ServiceIdentifiers.vehicleDetailing,
          ServiceIdentifiers.doorstepService,
          ServiceIdentifiers.accessories,
        };
        if (expServiceIds.contains(normalizedCatId)) {
          bDone = bDone &&
              bDetails.yearsOfExperience != null &&
              bDetails.yearsOfExperience! > 0;
        }

        if (isEv) {
          bDone = bDone &&
              (bDetails.totalEvSlots != null && bDetails.totalEvSlots! > 0) &&
              bDetails.amenities.isNotEmpty &&
              bDetails.stationHighlights.isNotEmpty;
        } else if (isTow) {
          bDone = bDone && bDetails.paymentMethods.isNotEmpty;
        } else if (isDetailing) {
          bDone = bDone && bDetails.languages.isNotEmpty;
        } else if (isMarketplace) {
          bDone = bDone &&
              bDetails.languages.isNotEmpty &&
              bDetails.popularVehicles.isNotEmpty &&
              bDetails.availableVehicleTypes.isNotEmpty &&
              bDetails.whyChoose.isNotEmpty;
        } else if (isRental) {
          bDone = bDone &&
              bDetails.languages.isNotEmpty &&
              bDetails.availableCarTypes.isNotEmpty &&
              bDetails.popularCars.isNotEmpty &&
              (bDetails.carWhyChoose.isNotEmpty ||
                  bDetails.whyChoose.isNotEmpty) &&
              bDetails.availableBikeTypes.isNotEmpty &&
              bDetails.popularBikes.isNotEmpty &&
              bDetails.bikeWhyChoose.isNotEmpty;
        } else if (isFuel) {
          bDone = bDone &&
              bDetails.availableFuelTypes.isNotEmpty &&
              bDetails.amenities.isNotEmpty &&
              bDetails.stationHighlights.isNotEmpty;
        } else if (isTaxi) {
          bDone = bDone &&
              bDetails.taxiVehicles.isNotEmpty &&
              bDetails.availableVehicleTypes.isNotEmpty;
        } else if (isParking) {
          bDone =
              bDone && bDetails.totalSlots != null && bDetails.totalSlots! > 0;
        } else if (isScrap) {
          bDone = bDone &&
              bDetails.paymentMethods.isNotEmpty &&
              bDetails.supportedVehicleTypes.isNotEmpty;
        }

        if (!bDone) {
          isDetailsDone = false;
          break;
        }
      }
    }

    final catServices = services
        .where((s) => s.categoryId == catId || s.categoryId == 'custom');
    final bool noServiceList =
        isMarketplace || isEv || isDetailing || isFuel || isTaxi || isRental;
    final bool isServicesDone =
        noServiceList ? true : catServices.any((s) => s.isSelected);

    final staff = staffMap[catId] ?? staffNotifier.getStaff(catId, catTitle);
    final bool isStaffDone = staff.primaryCount >= 1;

    final docs = docsMap[catId] ?? docsNotifier.getDocuments(catId, catTitle);
    final int totalDocs = docs.length;
    final int uploadedDocs = docs.where((d) => d.isUploaded).length;
    final int verifiedDocs =
        docs.where((d) => d.isUploaded && d.isRequired).length;
    final bool isDocsDone = totalDocs > 0
        ? docs.where((d) => d.isRequired).every((d) => d.isUploaded)
        : true;

    final primaryBranch = branches.isNotEmpty ? branches.first : null;
    final primaryDetails = primaryBranch != null
        ? (detailsMap['${primaryBranch.id}:$catId'] ??
            detailsNotifier.getDetails(catId, catTitle,
                branchId: primaryBranch.id))
        : details;

    result[catId] = ServiceCompletionInfo(
      categoryId: catId,
      categoryTitle: primaryDetails.categoryTitle.isNotEmpty
          ? primaryDetails.categoryTitle
          : catTitle,
      isDetailsComplete: isDetailsDone,
      isServicesComplete: isServicesDone,
      isStaffComplete: isStaffDone,
      isDocsComplete: isDocsDone,
      totalDocs: totalDocs,
      uploadedDocs: uploadedDocs,
      verifiedDocs: verifiedDocs,
    );
  }

  return result;
});

// -----------------------------------------------------------------------------
// BRANCH VALIDATION RESULT & PROVIDER
// -----------------------------------------------------------------------------
class BranchValidationResult {
  const BranchValidationResult({
    required this.isValid,
    this.errors = const [],
  });

  final bool isValid;
  final List<String> errors;

  String? get firstError => errors.isNotEmpty ? errors.first : null;
}

final branchValidationProvider = Provider<BranchValidationResult>((ref) {
  final branches = ref.watch(branchesProvider);
  final selectedTypes = ref.watch(selectedBusinessTypesProvider);
  final activeCategories =
      selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toSet();
  if (activeCategories.isEmpty) {
    activeCategories.add(ServiceIdentifiers.workshop);
  }

  final detailsMap = ref.watch(perServiceBusinessDetailsProvider);
  final detailsNotifier = ref.read(perServiceBusinessDetailsProvider.notifier);
  final List<String> errors = [];

  if (branches.isEmpty) {
    return const BranchValidationResult(
      isValid: false,
      errors: ['At least one branch is required'],
    );
  }

  for (final branch in branches) {
    final branchName = branch.name.trim();
    if (branchName.isEmpty) {
      errors.add('Branch requires a valid name');
    }
    if (branch.address.trim().isEmpty) {
      errors.add('$branchName: Address is required');
    }
    final activeBranchCategories = branch.enabledServiceCategoryIds
        .where((cat) => activeCategories.contains(cat))
        .toList();
    if (branch.isPrimary && branch.enabledServiceCategoryIds.isEmpty) {
      errors.add('$branchName: At least one service category must be enabled');
    }
    if (!branch.isPrimary && activeBranchCategories.isEmpty) {
      // Secondary branch with services turned off: skip service validations
      continue;
    }

    for (final catId in activeBranchCategories) {
      final catTitle = ServiceIdentifiers.getDisplayName(catId);
      final key = '${branch.id}:$catId';
      final details = detailsMap[key] ??
          (branch.isPrimary && detailsMap.containsKey(catId)
              ? detailsMap[catId]!
              : detailsNotifier.getDetails(catId, catTitle,
                  branchId: branch.id));

      if (details.businessName.trim().isEmpty) {
        errors.add('$branchName ($catTitle): Business name is required');
      }
      if (details.contactNumber.trim().isEmpty) {
        errors.add('$branchName ($catTitle): Contact number is required');
      }
      if (details.whatsappNumber.trim().isEmpty) {
        errors.add('$branchName ($catTitle): WhatsApp number is required');
      }

      final normalizedCatId = ServiceIdentifiers.normalize(catId);
      const brandServiceIds = {
        ServiceIdentifiers.workshop,
        ServiceIdentifiers.taxiService,
        ServiceIdentifiers.driver,
        ServiceIdentifiers.vehicleDetailing,
        ServiceIdentifiers.rental,
        ServiceIdentifiers.marketplace,
        ServiceIdentifiers.accessories,
        ServiceIdentifiers.vehicleCare,
        ServiceIdentifiers.doorstepService,
        ServiceIdentifiers.serviceStation,
      };
      if (brandServiceIds.contains(normalizedCatId) && details.brands.isEmpty) {
        errors.add('$branchName ($catTitle): Please select at least one brand');
      }
    }
  }

  return BranchValidationResult(
    isValid: errors.isEmpty,
    errors: errors,
  );
});

// Legacy Staff Availability Notifier & Provider
class StaffAvailabilityNotifier extends Notifier<StaffAvailabilityModel> {
  @override
  StaffAvailabilityModel build() {
    return const StaffAvailabilityModel(
      mechanicCount: 2,
      towingVehicleCount: 2,
      driverCount: 1,
      fuelVanCount: 1,
      is24x7Available: true,
    );
  }

  void setMechanicCount(int count) {
    if (count >= 1) state = state.copyWith(mechanicCount: count);
  }

  void setTowingVehicleCount(int count) {
    if (count >= 1) state = state.copyWith(towingVehicleCount: count);
  }

  void setDriverCount(int count) {
    if (count >= 1) state = state.copyWith(driverCount: count);
  }

  void setFuelVanCount(int count) {
    if (count >= 1) state = state.copyWith(fuelVanCount: count);
  }

  void set24x7Available(bool available) {
    state = state.copyWith(is24x7Available: available);
  }
}

final staffAvailabilityProvider =
    NotifierProvider<StaffAvailabilityNotifier, StaffAvailabilityModel>(() {
  return StaffAvailabilityNotifier();
});

// Legacy Document Verification Notifier & Provider
class DocumentVerificationNotifier extends Notifier<DocumentVerificationModel> {
  @override
  DocumentVerificationModel build() {
    return const DocumentVerificationModel();
  }

  void toggleDocumentUpload(String docId,
      {String? fileName, String? previewPath}) {
    final updatedDocs = state.documents.map((doc) {
      if (doc.id == docId) {
        final bool newUploadedState = !doc.isUploaded;
        return doc.copyWith(
          isUploaded: newUploadedState,
          fileName: newUploadedState ? (fileName ?? '${doc.id}.png') : null,
          previewImagePath:
              newUploadedState ? (previewPath ?? AppImages.workshop) : null,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }
}

final documentVerificationProvider =
    NotifierProvider<DocumentVerificationNotifier, DocumentVerificationModel>(
        () {
  return DocumentVerificationNotifier();
});

// Final Onboarding Submission Notifier & Provider
class OnboardingSubmissionNotifier extends StateNotifier<AsyncValue<void>> {
  OnboardingSubmissionNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final OnboardingRepository _repository;
  final Ref _ref;

  Future<bool> submit() async {
    state = const AsyncValue.loading();
    try {
      final selectedTypes = _ref.read(selectedBusinessTypesProvider);
      final activeCategories =
          selectedTypes.where((b) => !ServiceIdentifiers.isMechanic(b)).toSet();
      if (activeCategories.isEmpty) {
        activeCategories.add(ServiceIdentifiers.workshop);
      }

      final branches = _ref.read(branchesProvider);
      final validBranchIds = branches.map((b) => b.id).toSet();

      final detailsMap = _ref.read(perServiceBusinessDetailsProvider);
      final filteredDetailsMap = <String, ServiceBusinessDetailsModel>{};
      for (final entry in detailsMap.entries) {
        final parts = entry.key.split(':');
        if (parts.length > 1) {
          final bId = parts[0];
          final cId = parts[1];
          if (validBranchIds.contains(bId) && activeCategories.contains(cId)) {
            filteredDetailsMap[entry.key] = entry.value;
          }
        } else {
          final cId = parts[0];
          if (activeCategories.contains(cId)) {
            filteredDetailsMap[entry.key] = entry.value;
          }
        }
      }

      final staffMap = _ref.read(perServiceStaffProvider);
      final filteredStaffMap = Map<String, ServiceStaffModel>.fromEntries(
        staffMap.entries.where((e) => activeCategories.contains(e.key)),
      );

      final docsMap = _ref.read(perServiceDocumentsProvider);
      final filteredDocsMap = Map<String, List<DocumentItemModel>>.fromEntries(
        docsMap.entries.where((e) => activeCategories.contains(e.key)),
      );

      final services = _ref.read(selectedServicesProvider);
      final filteredServices = services
          .where((s) => activeCategories.contains(s.categoryId))
          .toList();

      final mainPhotos = _ref.read(businessMainPhotosProvider);
      final workPhotos = _ref.read(businessWorkPhotosProvider);

      await _repository.saveBusinessDetails(filteredDetailsMap);
      await _repository.saveServicesAndPhotos(
        selectedServices: filteredServices,
        mainPhotos: mainPhotos,
        workPhotos: workPhotos,
      );
      await _repository.saveStaffAvailability(filteredStaffMap);
      await _repository.submitDocumentVerification(filteredDocsMap);
      final success = await _repository.completeOnboarding();

      state = const AsyncValue.data(null);
      return success;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final onboardingSubmissionProvider =
    StateNotifierProvider<OnboardingSubmissionNotifier, AsyncValue<void>>(
        (ref) {
  final repo = ref.watch(onboardingRepositoryProvider);
  return OnboardingSubmissionNotifier(repo, ref);
});

/// Fetches photos and services for a branch via GET /api/onboarding/services-photos?branch_id={branchId}
final branchServicesPhotosProvider =
    FutureProvider.family<ServicesPhotosResponse, String>((ref, branchId) async {
  final cleanBranchId = branchId.trim();
  if (cleanBranchId.isEmpty) {
    return const ServicesPhotosResponse(
      success: false,
      message: 'Branch ID cannot be empty',
    );
  }
  final repo = ref.watch(onboardingRepositoryProvider);
  try {
    return await repo.getServicesPhotos(branchId: cleanBranchId);
  } catch (e) {
    debugPrint('⚠️ [branchServicesPhotosProvider] Error loading photos for $cleanBranchId: $e');
    return ServicesPhotosResponse(
      success: false,
      message: e.toString(),
    );
  }
});

/// Fetches saved onboarding details via GET /api/onboarding/complete
/// Kept alive to prevent duplicate API requests and rate limiting loops.
final onboardingCompleteDetailsProvider =
    FutureProvider<OnboardingCompleteDetailsResponse>((ref) async {
  final repo = ref.watch(onboardingRepositoryProvider);
  try {
    final response = await repo.getOnboardingComplete();
    if (!response.success) {
      final msg = response.message.isNotEmpty
          ? response.message
          : NetworkErrorHandler.noInternetMessage;
      throw Exception(msg);
    }
    return response;
  } catch (e) {
    debugPrint('⚠️ [onboardingCompleteDetailsProvider] Error loading complete data: $e');
    final extracted = NetworkErrorHandler.extractErrorMessage(e);
    throw Exception(extracted);
  }
});

/// Manages PUT / PATCH /api/onboarding/complete update requests.
/// Prevents duplicate submissions while loading.
/// On success, refreshes local onboarding state, syncs branches, and invalidates onboardingCompleteDetailsProvider.
class OnboardingUpdateNotifier
    extends StateNotifier<AsyncValue<OnboardingCompleteDetailsResponse?>> {
  OnboardingUpdateNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final OnboardingRepository _repository;
  final Ref _ref;

  Future<OnboardingCompleteDetailsResponse> updateOnboardingComplete({
    UpdateOnboardingRequestModel? request,
    String method = 'PATCH',
    String? branchId,
    OnboardingRepository? repository,
  }) async {
    if (state.isLoading) {
      return const OnboardingCompleteDetailsResponse(
        success: false,
        message: 'An update is already in progress.',
      );
    }

    state = const AsyncValue.loading();
    final repo = repository ?? _repository;

    try {
      final activeBranch = (branchId != null && branchId.trim().isNotEmpty)
          ? branchId.trim()
          : (request?.branchId != null && request!.branchId!.trim().isNotEmpty
              ? request.branchId!.trim()
              : _ref.read(activeBranchTabProvider).trim());

      final effectiveRequest = request != null
          ? (request.branchId == null && activeBranch.isNotEmpty
              ? request.copyWith(branchId: activeBranch)
              : request)
          : UpdateOnboardingRequestModel.fromCurrentState(
              sharedDetails: _ref.read(sharedBusinessDetailsProvider),
              businessTypes: _ref.read(selectedBusinessTypesProvider).toList(),
              perServiceDetails: _ref.read(perServiceBusinessDetailsProvider),
              selectedServices: _ref.read(selectedServicesProvider),
              perServiceStaff: _ref.read(perServiceStaffProvider),
              branchId: activeBranch.isNotEmpty ? activeBranch : null,
            );

      final response = await repo.updateOnboardingComplete(
        effectiveRequest,
        method: method,
      );

      if (response.success && response.data != null) {
        final data = response.data!;

        // 1. Refresh provider details in sharedBusinessDetailsProvider if present
        if (data.provider != null) {
          final p = data.provider!;
          _ref
              .read(sharedBusinessDetailsProvider.notifier)
              .updateFromCommonFields(
                businessName:
                    p.businessName.isNotEmpty ? p.businessName : null,
                ownerName: p.ownerName.isNotEmpty ? p.ownerName : null,
                email: p.email.isNotEmpty ? p.email : null,
                workingDays: p.workingDays.isNotEmpty ? p.workingDays : null,
                workingHours:
                    p.workingHours.isNotEmpty ? p.workingHours : null,
                contactNumber:
                    p.contactNumber.isNotEmpty ? p.contactNumber : null,
                whatsappNumber:
                    p.whatsappNumber.isNotEmpty ? p.whatsappNumber : null,
              );
        }

        // 2. Synchronize branches safely preserving backend branch IDs
        if (data.branches.isNotEmpty) {
          _ref
              .read(branchesProvider.notifier)
              .syncServerBranches(data.branches);
        }

        // 3. Update business types if returned
        if (data.businessTypes.isNotEmpty) {
          _ref.read(selectedBusinessTypesProvider.notifier).state =
              Set<String>.from(data.businessTypes);
        }

        // 4. Update per-service business details if returned
        if (data.businessDetails.isNotEmpty) {
          data.businessDetails.forEach((key, bDetail) {
            final model = bDetail.toServiceBusinessDetailsModel(
              categoryTitle: ServiceIdentifiers.getDisplayName(bDetail.categoryId),
            );
            _ref.read(perServiceBusinessDetailsProvider.notifier).updateDetails(
                  key,
                  model,
                  branchId: bDetail.branchId ?? (activeBranch.isNotEmpty ? activeBranch : null),
                );
          });
        }

        // 5. Invalidate branch-specific and complete details providers
        if (activeBranch.isNotEmpty) {
          _ref.invalidate(branchDetailsProvider(activeBranch));
          _ref.invalidate(branchServicesPhotosProvider(activeBranch));
        }
        _ref.invalidate(onboardingCompleteDetailsProvider);

        state = AsyncValue.data(response);
      } else {
        state = AsyncValue.data(response);
      }

      return response;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return OnboardingCompleteDetailsResponse(
        success: false,
        message: 'Failed to update onboarding details: $e',
      );
    }
  }
}

final onboardingUpdateProvider = StateNotifierProvider<
    OnboardingUpdateNotifier,
    AsyncValue<OnboardingCompleteDetailsResponse?>>((ref) {
  final repo = ref.watch(onboardingRepositoryProvider);
  return OnboardingUpdateNotifier(repo, ref);
});
