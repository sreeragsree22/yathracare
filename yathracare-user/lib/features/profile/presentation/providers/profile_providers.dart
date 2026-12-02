import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/constants/app_images.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/profile/data/models/emergency_contact_model.dart';
import 'package:yathra_care/features/profile/data/models/notification_preferences_model.dart';
import 'package:yathra_care/features/profile/data/models/service_history_summary_model.dart';
import 'package:yathra_care/features/profile/data/models/support_info_model.dart';
import 'package:yathra_care/features/profile/data/models/user_model.dart';
import 'package:yathra_care/features/profile/data/profile_repository.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

class UserProfileNotifier extends StateNotifier<AsyncValue<UserModel>> {
  final ProfileRepository _repository;
  final Ref _ref;

  UserProfileNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile({bool silent = false}) async {
    try {
      if (!silent || state.valueOrNull == null) {
        state = const AsyncValue.loading();
      }
      final fallbackName = await AuthSession.instance.getName();
      final fallbackPhone = await AuthSession.instance.getMobile();
      final fallbackDob = await AuthSession.instance.getDob();
      final fallbackGender = await AuthSession.instance.getGender();
      final profile = await _repository.fetchUserProfile(
        fallbackName: fallbackName,
        fallbackMobile: fallbackPhone,
        fallbackDob: fallbackDob,
        fallbackGender: fallbackGender,
      );
      state = AsyncValue.data(profile);
      _ref.read(personalInfoProvider.notifier).state = {
        'fullName': profile.fullName,
        'email': profile.email,
        'dob': profile.dob.isNotEmpty ? profile.dob : (fallbackDob ?? ''),
        'gender': profile.gender.isNotEmpty ? profile.gender : (fallbackGender ?? ''),
        'phone': profile.phone,
      };
    } catch (e, st) {
      if (state.valueOrNull == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? dob,
    String? gender,
    File? avatar,
  }) async {
    final fallbackPhone = await AuthSession.instance.getMobile();
    if (name != null && name.trim().isNotEmpty) {
      await AuthSession.instance.saveName(name.trim());
    }
    if (dob != null && dob.trim().isNotEmpty) {
      await AuthSession.instance.saveDob(dob.trim());
    }
    if (gender != null && gender.trim().isNotEmpty) {
      await AuthSession.instance.saveGender(gender.trim());
    }
    final fallbackDob = (dob != null && dob.trim().isNotEmpty) ? dob.trim() : await AuthSession.instance.getDob();
    final fallbackGender = (gender != null && gender.trim().isNotEmpty) ? gender.trim() : await AuthSession.instance.getGender();

    final updated = await _repository.updateProfile(
      name: name,
      email: email,
      avatar: avatar,
      currentUser: state.asData?.value,
      fallbackMobile: fallbackPhone,
      fallbackDob: fallbackDob,
      fallbackGender: fallbackGender,
    );
    state = AsyncValue.data(updated);
    _ref.read(personalInfoProvider.notifier).update((current) => {
      ...current,
      'fullName': updated.fullName.isNotEmpty ? updated.fullName : current['fullName'] ?? '',
      'email': updated.email.isNotEmpty ? updated.email : current['email'] ?? '',
      'dob': updated.dob.isNotEmpty ? updated.dob : (fallbackDob ?? current['dob'] ?? ''),
      'gender': updated.gender.isNotEmpty ? updated.gender : (fallbackGender ?? current['gender'] ?? ''),
      'phone': updated.phone.isNotEmpty ? updated.phone : current['phone'] ?? '',
    });
    return updated;
  }
}

final userProfileStateNotifierProvider =
    StateNotifierProvider<UserProfileNotifier, AsyncValue<UserModel>>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return UserProfileNotifier(repo, ref);
});

final userProfileProvider = Provider<UserModel>((ref) {
  final asyncProfile = ref.watch(userProfileStateNotifierProvider);
  return asyncProfile.maybeWhen(
    data: (user) => user,
    orElse: () => ref.watch(profileRepositoryProvider).getEmptyUserProfile(),
  );
});

final profilePromptDismissedProvider = StateProvider<bool>((ref) => false);

final personalInfoProvider = StateProvider<Map<String, String>>((ref) {
  final user = ref.watch(userProfileProvider);
  return {
    'fullName': user.fullName,
    'email': user.email,
    'dob': user.dob,
    'gender': user.gender,
    'phone': user.phone,
  };
});

final profileAvatarFileProvider = StateProvider<File?>((ref) => null);

// ─────────────────────────────────────────────────────────────
// Emergency Contacts
// ─────────────────────────────────────────────────────────────

class EmergencyContactsNotifier extends StateNotifier<AsyncValue<List<UserEmergencyContact>>> {
  final ProfileRepository _repository;

  EmergencyContactsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadContacts();
  }

  Future<void> loadContacts({bool silent = false}) async {
    try {
      if (!silent || state.valueOrNull == null) {
        state = const AsyncValue.loading();
      }
      final contacts = await _repository.fetchEmergencyContacts();
      state = AsyncValue.data(contacts);
    } catch (e, st) {
      if (state.valueOrNull == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<UserEmergencyContact> addContact({
    required String name,
    required String phone,
    required String relation,
    bool isPrimary = false,
  }) async {
    final created = await _repository.createEmergencyContact(
      name: name,
      phone: phone,
      relation: relation,
      isPrimary: isPrimary,
    );
    final currentList = state.asData?.value ?? [];
    if (isPrimary) {
      state = AsyncValue.data([
        created,
        ...currentList.map<UserEmergencyContact>((c) => c.copyWith(isPrimary: false)),
      ]);
    } else {
      state = AsyncValue.data([...currentList, created]);
    }
    return created;
  }

  Future<UserEmergencyContact> updateContact({
    required String id,
    required String name,
    required String phone,
    required String relation,
    bool isPrimary = false,
  }) async {
    final updated = await _repository.updateEmergencyContact(
      id,
      name: name,
      phone: phone,
      relation: relation,
      isPrimary: isPrimary,
    );
    final currentList = state.asData?.value ?? [];
    state = AsyncValue.data(currentList.map<UserEmergencyContact>((c) {
      if (c.id == id) return updated;
      if (isPrimary) return c.copyWith(isPrimary: false);
      return c;
    }).toList());
    return updated;
  }

  Future<bool> deleteContact(String id) async {
    final success = await _repository.deleteEmergencyContact(id);
    if (success) {
      final currentList = state.asData?.value ?? [];
      state = AsyncValue.data(currentList.where((c) => c.id != id).toList());
    }
    return success;
  }
}

final emergencyContactsProvider =
    StateNotifierProvider<EmergencyContactsNotifier, AsyncValue<List<UserEmergencyContact>>>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return EmergencyContactsNotifier(repo);
});

final primaryEmergencyContactProvider = Provider<UserEmergencyContact?>((ref) {
  final asyncContacts = ref.watch(emergencyContactsProvider);
  return asyncContacts.maybeWhen(
    data: (contacts) {
      if (contacts.isEmpty) return null;
      return contacts.firstWhere((c) => c.isPrimary, orElse: () => contacts.first);
    },
    orElse: () => null,
  );
});

final emergencyContactProvider = StateProvider<Map<String, String>>((ref) {
  final primary = ref.watch(primaryEmergencyContactProvider);
  if (primary != null) {
    return {
      'id': primary.id,
      'fullName': primary.name,
      'relationship': primary.relation,
      'phone': primary.phone,
    };
  }
  return {
    'id': '',
    'fullName': '',
    'relationship': '',
    'phone': '',
  };
});

// ─────────────────────────────────────────────────────────────
// Notification Preferences
// ─────────────────────────────────────────────────────────────

class NotificationPreferencesNotifier extends StateNotifier<AsyncValue<NotificationPreferencesModel>> {
  final ProfileRepository _repository;

  NotificationPreferencesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      state = const AsyncValue.loading();
      final prefs = await _repository.fetchNotificationPreferences();
      state = AsyncValue.data(prefs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> togglePush(bool value) async {
    final current = state.asData?.value ?? const NotificationPreferencesModel();
    final updated = current.copyWith(pushEnabled: value);
    state = AsyncValue.data(updated);
    try {
      await _repository.updateNotificationPreferences(updated);
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }

  Future<void> toggleSms(bool value) async {
    final current = state.asData?.value ?? const NotificationPreferencesModel();
    final updated = current.copyWith(smsEnabled: value);
    state = AsyncValue.data(updated);
    try {
      await _repository.updateNotificationPreferences(updated);
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }

  Future<void> toggleEmail(bool value) async {
    final current = state.asData?.value ?? const NotificationPreferencesModel();
    final updated = current.copyWith(emailEnabled: value);
    state = AsyncValue.data(updated);
    try {
      await _repository.updateNotificationPreferences(updated);
    } catch (e) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }
}

final notificationPreferencesProvider =
    StateNotifierProvider<NotificationPreferencesNotifier, AsyncValue<NotificationPreferencesModel>>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return NotificationPreferencesNotifier(repo);
});

final profileNotificationsProvider = StateProvider<Map<String, bool>>((ref) {
  final prefsAsync = ref.watch(notificationPreferencesProvider);
  return prefsAsync.maybeWhen(
    data: (prefs) => {
      'push': prefs.pushEnabled,
      'sms': prefs.smsEnabled,
      'email': prefs.emailEnabled,
    },
    orElse: () => {
      'push': true,
      'sms': true,
      'email': true,
    },
  );
});

// ─────────────────────────────────────────────────────────────
// Service History Summary & Support Info
// ─────────────────────────────────────────────────────────────

final serviceHistorySummaryProvider = FutureProvider<ServiceHistorySummary>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.fetchServiceHistorySummary();
});

final supportInfoProvider = FutureProvider<SupportInfoModel>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.fetchSupportInfo();
});

// ─────────────────────────────────────────────────────────────
// Personal Address State
// ─────────────────────────────────────────────────────────────

class UserPersonalAddressState {
  final String houseName;
  final String street;
  final String city;
  final String state;
  final String pincode;

  const UserPersonalAddressState({
    required this.houseName,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
  });

  String get homeAddressString {
    if (houseName.isNotEmpty && street.isNotEmpty) {
      return '$houseName, $street';
    }
    return houseName.isNotEmpty ? houseName : street;
  }

  bool get isEmpty =>
      houseName.isEmpty && street.isEmpty && city.isEmpty && pincode.isEmpty;

  UserPersonalAddressState copyWith({
    String? houseName,
    String? street,
    String? city,
    String? state,
    String? pincode,
  }) {
    return UserPersonalAddressState(
      houseName: houseName ?? this.houseName,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
    );
  }
}

final personalAddressProvider = StateProvider<UserPersonalAddressState>(
  (ref) {
    final addresses = ref.watch(addressesProvider);
    final defaultAddr = addresses.isNotEmpty
        ? addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first)
        : null;
    if (defaultAddr != null) {
      return UserPersonalAddressState(
        houseName: defaultAddr.addressLine1,
        street: defaultAddr.addressLine2 ?? '',
        city: defaultAddr.city,
        state: defaultAddr.state,
        pincode: defaultAddr.pincode,
      );
    }
    return const UserPersonalAddressState(
      houseName: '',
      street: '',
      city: '',
      state: '',
      pincode: '',
    );
  },
);

// ─────────────────────────────────────────────────────────────
// Vehicle States & Docs
// ─────────────────────────────────────────────────────────────

class ProfileVehicleState {
  final String id;
  final String name;
  final String regNumber;
  final String specs;
  final String? assetImagePath;
  final File? customImageFile;
  final String? networkImageUrl;

  const ProfileVehicleState({
    required this.id,
    required this.name,
    required this.regNumber,
    required this.specs,
    this.assetImagePath,
    this.customImageFile,
    this.networkImageUrl,
  });

  bool get hasImage =>
      customImageFile != null ||
      (networkImageUrl != null && networkImageUrl!.trim().isNotEmpty);

  ProfileVehicleState copyWith({
    String? id,
    String? name,
    String? regNumber,
    String? specs,
    String? assetImagePath,
    File? customImageFile,
    String? networkImageUrl,
    bool clearImage = false,
  }) {
    return ProfileVehicleState(
      id: id ?? this.id,
      name: name ?? this.name,
      regNumber: regNumber ?? this.regNumber,
      specs: specs ?? this.specs,
      assetImagePath: clearImage ? null : (assetImagePath ?? this.assetImagePath),
      customImageFile: clearImage ? null : (customImageFile ?? this.customImageFile),
      networkImageUrl: clearImage ? null : (networkImageUrl ?? this.networkImageUrl),
    );
  }
}

final userVehiclesListProvider = StateProvider<List<ProfileVehicleState>>(
  (ref) {
    final vehicles = ref.watch(userVehiclesProvider);
    return vehicles.map((v) {
      return ProfileVehicleState(
        id: v.id,
        name: v.displayName,
        regNumber: v.registrationNumber,
        specs: v.specsSummary,
        networkImageUrl: v.effectiveImageUrl,
        assetImagePath: v.vehicleType.toLowerCase() == 'bike' ? AppImages.bike : AppImages.car,
      );
    }).toList();
  },
);

final profileVehicleProvider = StateProvider<ProfileVehicleState>(
  (ref) {
    final vehicles = ref.watch(userVehiclesProvider);
    if (vehicles.isEmpty) {
      return const ProfileVehicleState(
        id: '',
        name: '',
        regNumber: '',
        specs: '',
      );
    }
    final active = vehicles.firstWhere((v) => v.isActive, orElse: () => vehicles.first);
    return ProfileVehicleState(
      id: active.id,
      name: active.displayName,
      regNumber: active.registrationNumber,
      specs: active.specsSummary,
      networkImageUrl: active.effectiveImageUrl,
      assetImagePath: active.vehicleType.toLowerCase() == 'bike' ? AppImages.bike : AppImages.car,
    );
  },
);

final profileDocsProvider = StateProvider<Map<String, bool>>((ref) => {
      'Driving License': true,
      'RC Book': true,
      'Insurance Copy': true,
      'PUC Certificate': false,
    });

final uploadedDocFilesProvider = StateProvider<Map<String, File?>>((ref) => {
      'Driving License': null,
      'RC Book': null,
      'Insurance Copy': null,
      'PUC Certificate': null,
    });
