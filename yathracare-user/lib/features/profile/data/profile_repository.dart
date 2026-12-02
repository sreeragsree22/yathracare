import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/profile/data/models/emergency_contact_model.dart';
import 'package:yathra_care/features/profile/data/models/notification_preferences_model.dart';
import 'package:yathra_care/features/profile/data/models/service_history_summary_model.dart';
import 'package:yathra_care/features/profile/data/models/support_info_model.dart';
import 'package:yathra_care/features/profile/data/models/user_model.dart';

class ProfileRepository {
  final DioClient dioClient;

  ProfileRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  static const int maxAvatarSizeBytes = 2 * 1024 * 1024; // 2 MB limit

  // ─────────────────────────────────────────────────────────────
  // 1. User Profile (GET / POST)
  // ─────────────────────────────────────────────────────────────

  /// Fetch user profile from GET /api/user/profile
  Future<UserModel> fetchUserProfile({
    String? fallbackName,
    String? fallbackMobile,
    String? fallbackDob,
    String? fallbackGender,
  }) async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.userProfile);
      final effectiveName = fallbackName ?? await AuthSession.instance.getName();
      final effectiveDob = fallbackDob ?? await AuthSession.instance.getDob();
      final effectiveGender = fallbackGender ?? await AuthSession.instance.getGender();

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        final Map<String, dynamic> dataMap = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});

        if (dataMap.isNotEmpty) {
          final mobileVal = dataMap['mobile']?.toString().trim();
          final effectiveFallback = (mobileVal != null && mobileVal.isNotEmpty) ? mobileVal : fallbackMobile;
          if (effectiveFallback != null && effectiveFallback.isNotEmpty) {
            await AuthSession.instance.saveMobile(effectiveFallback);
          }
          final nameVal = dataMap['name']?.toString().trim();
          final effectiveNameFallback = (nameVal != null && nameVal.isNotEmpty && nameVal != 'Provider User')
              ? nameVal
              : (effectiveName ?? nameVal);
          if (effectiveNameFallback != null && effectiveNameFallback.isNotEmpty && effectiveNameFallback != 'Provider User') {
            await AuthSession.instance.saveName(effectiveNameFallback);
          }
          final backendDob = dataMap['dob']?.toString().trim() ?? dataMap['date_of_birth']?.toString().trim();
          if (backendDob != null && backendDob.isNotEmpty) {
            await AuthSession.instance.saveDob(backendDob);
          }
          final backendGender = dataMap['gender']?.toString().trim();
          if (backendGender != null && backendGender.isNotEmpty) {
            await AuthSession.instance.saveGender(backendGender);
          }

          return UserModel.fromJson(
            dataMap,
            fallbackName: effectiveNameFallback,
            fallbackPhone: effectiveFallback,
            fallbackDob: (backendDob != null && backendDob.isNotEmpty) ? backendDob : effectiveDob,
            fallbackGender: (backendGender != null && backendGender.isNotEmpty) ? backendGender : effectiveGender,
          );
        }
      }
      return getEmptyUserProfile(
        fallbackMobile: fallbackMobile,
        fallbackDob: effectiveDob,
        fallbackGender: effectiveGender,
      );
    } on DioException catch (e) {
      debugPrint('❌ [ProfileRepository] fetchUserProfile DioException: ${e.message} (status: ${e.response?.statusCode})');
      rethrow;
    } catch (e) {
      debugPrint('❌ [ProfileRepository] fetchUserProfile error: $e');
      rethrow;
    }
  }

  /// Update user profile via POST /api/user/profile (multipart/form-data)
  /// Only submits optional name, email, and avatar file (max 2 MB).
  /// Preserves existing verified mobile, DOB, and Gender and avoids overwriting with empty/null backend response values.
  Future<UserModel> updateProfile({
    String? name,
    String? email,
    File? avatar,
    UserModel? currentUser,
    String? fallbackMobile,
    String? fallbackDob,
    String? fallbackGender,
  }) async {
    try {
      final Map<String, dynamic> formMap = {};

      if (name != null && name.trim().isNotEmpty) {
        formMap['name'] = name.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        formMap['email'] = email.trim();
      }

      if (avatar != null) {
        final fileSize = await avatar.length();
        if (fileSize > maxAvatarSizeBytes) {
          throw Exception('Profile avatar exceeds the 2 MB maximum file limit.');
        }

        final fileName = avatar.path.split(Platform.pathSeparator).last;
        formMap['avatar'] = await MultipartFile.fromFile(
          avatar.path,
          filename: fileName,
        );
      }

      final formData = FormData.fromMap(formMap);

      final response = await dioClient.client.post(
        ApiEndpoints.userProfile,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        final Map<String, dynamic> dataMap = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});

        if (dataMap.isNotEmpty) {
          // If response returned empty mobile, preserve current user's mobile or the authenticated fallback!
          final String phoneFallback = (currentUser != null && currentUser.phone.trim().isNotEmpty)
              ? currentUser.phone.trim()
              : (fallbackMobile ?? '');

          final String dobFallback = (currentUser != null && currentUser.dob.trim().isNotEmpty)
              ? currentUser.dob.trim()
              : (fallbackDob ?? await AuthSession.instance.getDob() ?? '');

          final String genderFallback = (currentUser != null && currentUser.gender.trim().isNotEmpty)
              ? currentUser.gender.trim()
              : (fallbackGender ?? await AuthSession.instance.getGender() ?? '');

          return UserModel.fromJson(
            dataMap,
            fallbackPhone: phoneFallback,
            fallbackDob: dobFallback,
            fallbackGender: genderFallback,
          );
        }
      }

      // Re-fetch fresh profile if response didn't include full data payload
      return await fetchUserProfile(
        fallbackMobile: currentUser?.phone ?? fallbackMobile,
        fallbackDob: currentUser?.dob ?? fallbackDob,
        fallbackGender: currentUser?.gender ?? fallbackGender,
      );
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to update profile');
      debugPrint('❌ [ProfileRepository] updateProfile DioException: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] updateProfile error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 2. Emergency Contacts (GET, POST, PUT, DELETE)
  // ─────────────────────────────────────────────────────────────

  /// Fetch emergency contacts from GET /api/user/emergency-contacts
  Future<List<UserEmergencyContact>> fetchEmergencyContacts() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.emergencyContacts);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;

        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['contacts'] is List) {
            list = rawData['contacts'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          return list
              .whereType<Map<String, dynamic>>()
              .map((json) => UserEmergencyContact.fromJson(json))
              .toList();
        }
      }
      return const [];
    } on DioException catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchEmergencyContacts DioException: ${e.message}');
      return const [];
    } catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchEmergencyContacts error: $e');
      return const [];
    }
  }

  /// Create emergency contact via POST /api/user/emergency-contacts
  Future<UserEmergencyContact> createEmergencyContact({
    required String name,
    required String phone,
    required String relation,
    bool isPrimary = true,
  }) async {
    try {
      final response = await dioClient.client.post(
        ApiEndpoints.emergencyContacts,
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'relation': relation.trim(),
          'is_primary': isPrimary,
        },
      );

      if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>) {
          return UserEmergencyContact.fromJson(rawData['data'] as Map<String, dynamic>);
        }
      }

      return UserEmergencyContact(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        phone: phone,
        relation: relation,
        isPrimary: isPrimary,
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to save emergency contact');
      debugPrint('❌ [ProfileRepository] createEmergencyContact error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] createEmergencyContact error: $e');
      rethrow;
    }
  }

  /// Update emergency contact via PUT /api/user/emergency-contacts/{id}
  Future<UserEmergencyContact> updateEmergencyContact(
    String id, {
    required String name,
    required String phone,
    required String relation,
    bool isPrimary = true,
  }) async {
    try {
      final response = await dioClient.client.put(
        ApiEndpoints.emergencyContactDetail(id),
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'relation': relation.trim(),
          'is_primary': isPrimary,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>) {
          return UserEmergencyContact.fromJson(rawData['data'] as Map<String, dynamic>);
        }
      }

      return UserEmergencyContact(
        id: id,
        name: name,
        phone: phone,
        relation: relation,
        isPrimary: isPrimary,
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to update emergency contact');
      debugPrint('❌ [ProfileRepository] updateEmergencyContact error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] updateEmergencyContact error: $e');
      rethrow;
    }
  }

  /// Delete emergency contact via DELETE /api/user/emergency-contacts/{id}
  Future<bool> deleteEmergencyContact(String id) async {
    try {
      final response = await dioClient.client.delete(
        ApiEndpoints.emergencyContactDetail(id),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to delete emergency contact');
      debugPrint('❌ [ProfileRepository] deleteEmergencyContact error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] deleteEmergencyContact error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 3. Notification Preferences (GET, PUT, POST)
  // ─────────────────────────────────────────────────────────────

  /// Fetch saved preferences from GET /api/user/preferences/notifications
  Future<NotificationPreferencesModel> fetchNotificationPreferences() async {
    try {
      final response = await dioClient.client.get(ApiEndpoints.notificationPreferences);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        final map = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});
        return NotificationPreferencesModel.fromJson(map);
      }
      return const NotificationPreferencesModel();
    } on DioException catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchNotificationPreferences DioException: ${e.message}');
      return const NotificationPreferencesModel();
    } catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchNotificationPreferences error: $e');
      return const NotificationPreferencesModel();
    }
  }

  /// Update preferences via PUT /api/user/preferences/notifications (with POST fallback)
  Future<NotificationPreferencesModel> updateNotificationPreferences(
    NotificationPreferencesModel prefs,
  ) async {
    try {
      Response response;
      try {
        response = await dioClient.client.put(
          ApiEndpoints.notificationPreferences,
          data: prefs.toJson(),
        );
      } on DioException catch (e) {
        // If method not allowed, try POST as per backend spec
        if (e.response?.statusCode == 405) {
          response = await dioClient.client.post(
            ApiEndpoints.notificationPreferences,
            data: prefs.toJson(),
          );
        } else {
          rethrow;
        }
      }

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        final map = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});
        return NotificationPreferencesModel.fromJson(map);
      }

      return prefs;
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to update preferences');
      debugPrint('❌ [ProfileRepository] updateNotificationPreferences error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] updateNotificationPreferences error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 4. Service History Summary (GET /api/user/service-history?status=all)
  // ─────────────────────────────────────────────────────────────

  Future<ServiceHistorySummary> fetchServiceHistorySummary() async {
    try {
      Response response;
      try {
        response = await dioClient.client.get(
          ApiEndpoints.serviceHistory,
          queryParameters: {'status': 'all'},
        );
      } on DioException catch (e) {
        // Fallback to bookings endpoint if service-history returns 404
        if (e.response?.statusCode == 404) {
          response = await dioClient.client.get(
            ApiEndpoints.bookings,
            queryParameters: {'status': 'all'},
          );
        } else {
          rethrow;
        }
      }

      if (response.statusCode == 200 && response.data != null) {
        return ServiceHistorySummary.fromData(response.data);
      }
      return const ServiceHistorySummary();
    } on DioException catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchServiceHistorySummary DioException: ${e.message}');
      return const ServiceHistorySummary();
    } catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchServiceHistorySummary error: $e');
      return const ServiceHistorySummary();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 5. Support / Help Centre / FAQ
  // ─────────────────────────────────────────────────────────────

  Future<SupportInfoModel> fetchSupportInfo() async {
    try {
      Response response;
      try {
        response = await dioClient.client.get(ApiEndpoints.helpCentre);
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          response = await dioClient.client.get(ApiEndpoints.support);
        } else {
          rethrow;
        }
      }

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        final map = (rawData is Map<String, dynamic> && rawData['data'] is Map<String, dynamic>)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map<String, dynamic> ? rawData : <String, dynamic>{});
        return SupportInfoModel.fromJson(map);
      }
      return const SupportInfoModel();
    } catch (e) {
      debugPrint('ℹ️ [ProfileRepository] fetchSupportInfo error: $e');
      return const SupportInfoModel();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 6. Delete Account (DELETE /api/user/account)
  // ─────────────────────────────────────────────────────────────

  Future<bool> deleteAccount() async {
    try {
      Response response;
      try {
        response = await dioClient.client.delete(ApiEndpoints.deleteAccount);
      } on DioException catch (e) {
        if (e.response?.statusCode == 405) {
          response = await dioClient.client.post(ApiEndpoints.deleteAccountPost);
        } else {
          rethrow;
        }
      }

      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to delete account');
      debugPrint('❌ [ProfileRepository] deleteAccount error: $msg');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [ProfileRepository] deleteAccount error: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 7. Logout (POST /api/user/auth/logout)
  // ─────────────────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      await dioClient.client.post(ApiEndpoints.logout);
    } catch (e) {
      debugPrint('ℹ️ [ProfileRepository] Remote logout failed or token already invalid: $e');
    } finally {
      await AuthSession.instance.clearSession();
    }
  }

  UserModel getEmptyUserProfile({
    String? fallbackMobile,
    String? fallbackDob,
    String? fallbackGender,
  }) {
    return UserModel(
      id: '',
      fullName: '',
      email: '',
      dob: fallbackDob ?? '',
      gender: fallbackGender ?? '',
      phone: fallbackMobile ?? '',
      isPhoneVerified: fallbackMobile != null && fallbackMobile.isNotEmpty,
      isEmailVerified: false,
    );
  }
}
