import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';
import 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';
import 'package:yathra_care/features/vehicles/data/user_vehicles_repository.dart';

export 'package:yathra_care/features/vehicles/data/models/user_vehicle_model.dart';
export 'package:yathra_care/features/vehicles/data/user_vehicles_repository.dart';

final userVehiclesRepositoryProvider = Provider<UserVehiclesRepository>((ref) {
  return UserVehiclesRepository();
});

class UserVehiclesNotifier extends StateNotifier<List<UserVehicleModel>> {
  final UserVehiclesRepository _repository;
  final Ref? _ref;

  UserVehiclesNotifier(this._repository, [this._ref]) : super([]) {
    loadVehicles();
  }

  void _syncWithProfile(List<UserVehicleModel> list) {
    if (_ref == null) return;
    try {
      final profileVehicles = list.map((v) {
        return ProfileVehicleState(
          id: v.id,
          name: v.displayName,
          regNumber: v.registrationNumber,
          specs: v.specsSummary,
          networkImageUrl: v.effectiveImageUrl,
          assetImagePath: null,
        );
      }).toList();

      _ref!.read(userVehiclesListProvider.notifier).state = profileVehicles;

      if (profileVehicles.isNotEmpty) {
        final active = list.firstWhere((v) => v.isActive, orElse: () => list.first);
        _ref!.read(profileVehicleProvider.notifier).state = ProfileVehicleState(
          id: active.id,
          name: active.displayName,
          regNumber: active.registrationNumber,
          specs: active.specsSummary,
          networkImageUrl: active.effectiveImageUrl,
          assetImagePath: null,
        );
      } else {
        _ref!.read(profileVehicleProvider.notifier).state = const ProfileVehicleState(
          id: '',
          name: '',
          regNumber: '',
          specs: '',
        );
      }
    } catch (e) {
      debugPrint('ℹ️ [_syncWithProfile] error: $e');
    }
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _repository.fetchVehicles();
      state = list;
      _syncWithProfile(list);
    } catch (e) {
      debugPrint('ℹ️ [UserVehiclesNotifier] loadVehicles error: $e');
    }
  }

  Future<UserVehicleModel> addVehicle(
    UserVehicleModel vehicle, {
    File? imageFile,
  }) async {
    try {
      final created = await _repository.addVehicle(vehicle, imageFile: imageFile);
      await loadVehicles();
      return created;
    } catch (e) {
      await loadVehicles();
      rethrow;
    }
  }

  Future<UserVehicleModel> updateVehicle(
    UserVehicleModel vehicle, {
    File? imageFile,
  }) async {
    try {
      final updated = await _repository.updateVehicle(vehicle.id, vehicle, imageFile: imageFile);
      await loadVehicles();
      return updated;
    } catch (e) {
      await loadVehicles();
      rethrow;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      final ok = await _repository.deleteVehicle(id);
      if (ok) {
        state = state.where((v) => v.id != id).toList();
        _syncWithProfile(state);
      }
      return ok;
    } catch (e) {
      state = state.where((v) => v.id != id).toList();
      _syncWithProfile(state);
      rethrow;
    }
  }

  Future<void> setActiveVehicle(String id) async {
    final target = state.firstWhere((v) => v.id == id, orElse: () => state.first);
    final updatedTarget = target.copyWith(isActive: true);
    await updateVehicle(updatedTarget);
  }
}

final userVehiclesProvider =
    StateNotifierProvider<UserVehiclesNotifier, List<UserVehicleModel>>((ref) {
  final repo = ref.watch(userVehiclesRepositoryProvider);
  return UserVehiclesNotifier(repo, ref);
});

final userVehiclesNotifierProvider = userVehiclesProvider;

final activeUserVehicleProvider = Provider<UserVehicleModel?>((ref) {
  final vehicles = ref.watch(userVehiclesProvider);
  if (vehicles.isEmpty) return null;
  return vehicles.firstWhere((v) => v.isActive, orElse: () => vehicles.first);
});

final vehicleBrandsProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(userVehiclesRepositoryProvider);
  return await repo.fetchBrands();
});
