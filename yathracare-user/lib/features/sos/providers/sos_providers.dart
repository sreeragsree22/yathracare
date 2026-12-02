import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/services/location_service.dart';
import 'package:yathra_care/features/sos/data/models/emergency_helpline_model.dart';
import 'package:yathra_care/features/sos/data/models/sos_trigger_response_model.dart';
import 'package:yathra_care/features/sos/data/sos_repository.dart';

export 'package:yathra_care/features/sos/data/models/emergency_helpline_model.dart';
export 'package:yathra_care/features/sos/data/models/sos_trigger_response_model.dart';
export 'package:yathra_care/features/sos/data/sos_repository.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

final sosRepositoryProvider = Provider<SosRepository>((ref) {
  return SosRepository();
});

/// Dynamic emergency helplines provider (GET /api/user/sos/helplines)
final sosHelplinesProvider = FutureProvider<List<EmergencyHelplineModel>>((ref) async {
  final repo = ref.watch(sosRepositoryProvider);
  return repo.fetchHelplines();
});

/// Loading state for SOS trigger action to prevent duplicate submissions
final sosTriggerLoadingProvider = StateProvider<bool>((ref) => false);

/// Last triggered SOS response (for dialog & status tracking)
final lastSosResponseProvider = StateProvider<SosTriggerResponseModel?>((ref) => null);

final sosLocationProvider = StateNotifierProvider.autoDispose<SosLocationNotifier, AsyncValue<UserLocationResult>>((ref) {
  final service = ref.watch(locationServiceProvider);
  return SosLocationNotifier(service);
});

class SosLocationNotifier extends StateNotifier<AsyncValue<UserLocationResult>> {
  final LocationService _locationService;

  SosLocationNotifier(this._locationService) : super(const AsyncValue.loading()) {
    fetchLocation();
  }

  /// Resets state to loading before triggering a fresh fetch or on screen reset.
  void reset() {
    if (mounted) {
      state = const AsyncValue.loading();
    }
  }

  Future<void> fetchLocation() async {
    if (mounted) {
      state = const AsyncValue.loading();
    }
    try {
      final result = await _locationService.fetchCurrentLocationAndAddress();
      if (mounted) {
        state = AsyncValue.data(result);
      }
    } catch (e, stackTrace) {
      if (mounted) {
        state = AsyncValue.error(e, stackTrace);
      }
    }
  }
}
