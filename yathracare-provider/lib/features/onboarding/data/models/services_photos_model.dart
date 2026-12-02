import 'dart:io';
import 'package:dio/dio.dart';
import 'package:yathracare_provider/core/utils/service_photo_helper.dart';
import 'package:yathracare_provider/features/onboarding/data/models/service_catalog_model.dart';

/// Request model for submitting branch-scoped services and photos (POST /api/onboarding/services-photos).
class ServicesPhotosRequestModel {
  final String? branchId;
  final String? categoryId;
  final List<ServiceCatalogItemModel> selectedServices;
  final Map<String, dynamic> mainPhotos;
  final Map<String, dynamic> workPhotos;

  const ServicesPhotosRequestModel({
    this.branchId,
    this.categoryId,
    this.selectedServices = const [],
    this.mainPhotos = const {},
    this.workPhotos = const {},
  });

  /// Encodes the request fields and image files as multipart/form-data.
  Future<FormData> toFormData() async {
    final formData = FormData();

    if (branchId != null && branchId!.isNotEmpty) {
      formData.fields.add(MapEntry('branch_id', branchId!));
    }
    if (categoryId != null && categoryId!.isNotEmpty) {
      formData.fields.add(MapEntry('category_id', categoryId!));
    }

    for (int i = 0; i < selectedServices.length; i++) {
      final s = selectedServices[i];
      formData.fields.add(MapEntry('selected_services[$i][id]', s.id));
      formData.fields.add(MapEntry(
        'selected_services[$i][category_id]',
        s.categoryId.isNotEmpty ? s.categoryId : (categoryId ?? ''),
      ));
      if (s.title.isNotEmpty) {
        formData.fields.add(MapEntry('selected_services[$i][name]', s.title));
      }
    }

    await _attachPhotos(formData, 'main_photos', mainPhotos, branchId);
    await _attachPhotos(formData, 'work_photos', workPhotos, branchId);

    return formData;
  }

  static Future<void> _attachPhotos(
    FormData formData,
    String fieldName,
    Map<String, dynamic> photos,
    String? currentBranchId,
  ) async {
    for (final entry in photos.entries) {
      final key = entry.key;
      final val = entry.value;

      // Ensure photo belongs to current branch if key has a branch prefix
      if (currentBranchId != null &&
          currentBranchId.isNotEmpty &&
          key.contains(':')) {
        final prefix = key.split(':').first;
        if (prefix.startsWith('branch_') && prefix != currentBranchId) {
          // Photo belongs to a different branch, omit
          continue;
        }
      }

      // Format photo key with branch prefix if not already present
      final String photoKey;
      if (currentBranchId != null && currentBranchId.isNotEmpty) {
        if (key.startsWith('$currentBranchId:')) {
          photoKey = key;
        } else if (key.contains(':')) {
          final suffix = key.substring(key.indexOf(':') + 1);
          photoKey = '$currentBranchId:$suffix';
        } else {
          photoKey = '$currentBranchId:$key';
        }
      } else {
        photoKey = key;
      }

      if (val is List) {
        for (int i = 0; i < val.length; i++) {
          final item = val[i];
          final indexedKey = val.length > 1 ? '${photoKey}_$i' : photoKey;
          await _addFileEntry(formData, '$fieldName[$indexedKey]', item);
        }
      } else {
        await _addFileEntry(formData, '$fieldName[$photoKey]', val);
      }
    }
  }

  static Future<void> _addFileEntry(
    FormData formData,
    String fullKey,
    dynamic fileOrPath,
  ) async {
    if (fileOrPath is MultipartFile) {
      formData.files.add(MapEntry(fullKey, fileOrPath));
    } else if (fileOrPath is ProcessedPhotoFile) {
      if (await fileOrPath.file.exists()) {
        final filename = fileOrPath.file.path.split(RegExp(r'[/\\]')).last;
        formData.files.add(MapEntry(
          fullKey,
          await MultipartFile.fromFile(fileOrPath.file.path, filename: filename),
        ));
      }
    } else if (fileOrPath is File) {
      if (await fileOrPath.exists()) {
        final filename = fileOrPath.path.split(RegExp(r'[/\\]')).last;
        formData.files.add(MapEntry(
          fullKey,
          await MultipartFile.fromFile(fileOrPath.path, filename: filename),
        ));
      }
    } else if (fileOrPath is String) {
      final path = fileOrPath.trim();
      if (path.isEmpty ||
          path.startsWith('http://') ||
          path.startsWith('https://') ||
          path.startsWith('Photo ')) {
        // Do not upload placeholder strings, empty paths, or remote URLs
        return;
      }
      final file = File(path);
      if (await file.exists()) {
        final filename = path.split(RegExp(r'[/\\]')).last;
        formData.files.add(MapEntry(
          fullKey,
          await MultipartFile.fromFile(path, filename: filename),
        ));
      }
    }
  }
}

/// Response model for POST /api/onboarding/services-photos.
class ServicesPhotosResponse {
  final bool success;
  final String message;
  final ServicesPhotosData? data;
  final Map<String, dynamic>? errors;

  const ServicesPhotosResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ServicesPhotosResponse.fromJson(Map<String, dynamic> json) {
    return ServicesPhotosResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? ServicesPhotosData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
      if (errors != null) 'errors': errors,
    };
  }
}

/// Payload data returned in successful ServicesPhotosResponse.
class ServicesPhotosData {
  final dynamic providerId;
  final String? branchId;
  final Map<String, dynamic> mainPhotos;
  final Map<String, dynamic> workPhotos;
  final List<dynamic> services;

  const ServicesPhotosData({
    this.providerId,
    this.branchId,
    this.mainPhotos = const {},
    this.workPhotos = const {},
    this.services = const [],
  });

  factory ServicesPhotosData.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> parsePhotoMap(dynamic val) {
      if (val is Map<String, dynamic>) {
        return val;
      } else if (val is Map) {
        return val.map((k, v) => MapEntry(k.toString(), v));
      }
      return const {};
    }

    return ServicesPhotosData(
      providerId: json['provider_id'],
      branchId: json['branch_id']?.toString(),
      mainPhotos: parsePhotoMap(json['main_photos']),
      workPhotos: parsePhotoMap(json['work_photos']),
      services: json['services'] is List ? json['services'] as List : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (providerId != null) 'provider_id': providerId,
      if (branchId != null) 'branch_id': branchId,
      'main_photos': mainPhotos,
      'work_photos': workPhotos,
      'services': services,
    };
  }
}
