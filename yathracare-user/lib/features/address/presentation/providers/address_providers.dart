import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/address/data/address_repository.dart';
import 'package:yathra_care/features/address/domain/models/address_model.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';

export 'package:yathra_care/features/address/domain/models/address_model.dart';
export 'package:yathra_care/features/address/data/address_repository.dart';

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository();
});

class AddressNotifier extends StateNotifier<List<AddressModel>> {
  final AddressRepository _repository;
  final Ref? _ref;

  AddressNotifier(this._repository, [this._ref]) : super([]) {
    loadAddresses();
  }

  void _syncWithProfile(List<AddressModel> list) {
    if (_ref == null) return;
    try {
      final defaultAddr = list.isNotEmpty
          ? list.firstWhere((a) => a.isDefault, orElse: () => list.first)
          : null;
      if (defaultAddr != null) {
        _ref!.read(personalAddressProvider.notifier).state = UserPersonalAddressState(
          houseName: defaultAddr.addressLine1,
          street: defaultAddr.addressLine2 ?? '',
          city: defaultAddr.city,
          state: defaultAddr.state,
          pincode: defaultAddr.pincode,
        );
      }
    } catch (e) {
      debugPrint('ℹ️ [_syncWithProfile Address] error: $e');
    }
  }

  Future<void> loadAddresses() async {
    try {
      final list = await _repository.fetchAddresses();
      state = list;
      _syncWithProfile(list);
    } catch (e) {
      debugPrint('ℹ️ [AddressNotifier] Error loading addresses: $e');
      state = const [];
      rethrow;
    }
  }

  Future<AddressModel> addAddress(AddressModel newAddress) async {
    try {
      final created = await _repository.createAddress(newAddress);
      if (created.isDefault) {
        state = [
          created,
          ...state.map((a) => a.copyWith(isDefault: false)),
        ];
      } else {
        state = [...state, created];
      }
      _syncWithProfile(state);
      return created;
    } catch (e) {
      debugPrint('❌ [AddressNotifier] addAddress error: $e');
      rethrow;
    }
  }

  Future<AddressModel> updateAddress(AddressModel updatedAddress) async {
    try {
      final updated = await _repository.updateAddress(updatedAddress.id, updatedAddress);
      state = [
        for (final item in state)
          if (item.id == updated.id)
            updated
          else if (updated.isDefault)
            item.copyWith(isDefault: false)
          else
            item,
      ];
      _syncWithProfile(state);
      return updated;
    } catch (e) {
      debugPrint('❌ [AddressNotifier] updateAddress error: $e');
      rethrow;
    }
  }

  Future<bool> deleteAddress(String id) async {
    try {
      final success = await _repository.deleteAddress(id);
      if (success) {
        state = state.where((item) => item.id != id).toList();
        _syncWithProfile(state);
      }
      return success;
    } catch (e) {
      debugPrint('❌ [AddressNotifier] deleteAddress error: $e');
      rethrow;
    }
  }

  Future<void> setDefaultAddress(String id) async {
    final target = state.firstWhere((a) => a.id == id, orElse: () => state.first);
    final updatedTarget = target.copyWith(isDefault: true);
    await updateAddress(updatedTarget);
  }
}

final addressesProvider =
    StateNotifierProvider<AddressNotifier, List<AddressModel>>((ref) {
  final repository = ref.watch(addressRepositoryProvider);
  return AddressNotifier(repository, ref);
});

final defaultAddressProvider = Provider<AddressModel?>((ref) {
  final addresses = ref.watch(addressesProvider);
  if (addresses.isEmpty) return null;
  return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
});

final selectedAddressProvider = StateProvider<String>((ref) => 'Choose a address');

final selectedAddressModelProvider = StateProvider<AddressModel?>((ref) => null);

final userCurrentCityProvider = Provider<String?>((ref) {
  final selectedModel = ref.watch(selectedAddressModelProvider);
  if (selectedModel != null && selectedModel.city.trim().isNotEmpty) {
    return selectedModel.city.trim();
  }

  final defaultAddress = ref.watch(defaultAddressProvider);
  if (defaultAddress != null && defaultAddress.city.trim().isNotEmpty) {
    return defaultAddress.city.trim();
  }

  try {
    final personal = ref.watch(personalAddressProvider);
    if (personal.city.trim().isNotEmpty) {
      return personal.city.trim();
    }
  } catch (_) {}

  final selectedText = ref.watch(selectedAddressProvider);
  if (selectedText.isNotEmpty && selectedText != 'Choose a address') {
    final parts = selectedText.split(',');
    if (parts.length >= 3) {
      final candidate = parts[parts.length - 2].trim();
      if (candidate.isNotEmpty) return candidate;
    }
  }

  return null;
});
