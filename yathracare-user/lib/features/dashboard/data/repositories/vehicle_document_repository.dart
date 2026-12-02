import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yathra_care/core/network/api_endpoints.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';

class VehicleDocumentConfig {
  static const int maxDocumentSizeBytes = 5 * 1024 * 1024; // 5 MB limit
  static const List<String> allowedDocumentExtensions = ['pdf', 'jpg', 'jpeg'];

  static String get formattedMaxSize => '5 MB';
}

class VehicleDocumentRepository {
  final DioClient dioClient;

  VehicleDocumentRepository({DioClient? dioClient})
      : dioClient = dioClient ?? DioClient.instance;

  /// Fetch documents for a specific vehicle from GET /api/user/vehicles/{vehicleId}/documents
  Future<List<VehicleDocumentModel>> fetchDocumentsForVehicle(
      String vehicleId) async {
    try {
      final response = await dioClient.client.get(
        ApiEndpoints.vehicleDocuments(vehicleId),
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        List<dynamic>? list;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is List) {
            list = rawData['data'] as List<dynamic>;
          } else if (rawData['documents'] is List) {
            list = rawData['documents'] as List<dynamic>;
          }
        } else if (rawData is List) {
          list = rawData;
        }

        if (list != null) {
          final serverDocs = list
              .whereType<Map<String, dynamic>>()
              .map((json) => VehicleDocumentModel.fromJson(json,
                  defaultVehicleId: vehicleId))
              .toList();

          return _mergeWithStandardCategories(vehicleId, serverDocs);
        }
      }
      return getInitialDocumentsForVehicle(vehicleId);
    } on DioException catch (e) {
      debugPrint(
          'ℹ️ [VehicleDocumentRepository] fetchDocuments DioException: ${e.message}');
      return getInitialDocumentsForVehicle(vehicleId);
    } catch (e) {
      debugPrint('ℹ️ [VehicleDocumentRepository] fetchDocuments error: $e');
      return getInitialDocumentsForVehicle(vehicleId);
    }
  }

  /// Downloads document file bytes from [fileUrl] and writes to local app storage.
  /// Returns the saved [File].
  Future<File> downloadDocumentFile({
    required String fileUrl,
    required String targetFileName,
    void Function(int received, int total)? onProgress,
  }) async {
    final cleanUrl = fileUrl.trim();
    if (cleanUrl.isEmpty) {
      throw Exception('Invalid download URL: URL is empty.');
    }

    try {
      final response = await dioClient.client.get<List<int>>(
        cleanUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 400,
        ),
        onReceiveProgress: onProgress,
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception('Server returned HTTP ${response.statusCode}');
      }

      final dir = await getApplicationDocumentsDirectory();
      final targetDir = Directory('${dir.path}/yathracare_documents');
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final safeName = targetFileName.replaceAll(RegExp(r'[^\w\.\-]'), '_');
      final localFile = File('${targetDir.path}/$safeName');
      await localFile.writeAsBytes(response.data!);
      return localFile;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        throw Exception('The document file is not found on the server (HTTP 404).');
      } else if (status != null) {
        throw Exception('Failed to download document: Server returned HTTP $status.');
      }
      throw Exception(e.message ?? 'Network error occurred while downloading document.');
    } catch (e) {
      debugPrint('❌ [VehicleDocumentRepository] downloadDocumentFile error: $e');
      rethrow;
    }
  }

  /// Upload document via POST /api/user/vehicles/{vehicleId}/documents (supports multipart/form-data when file is attached)
  Future<VehicleDocumentModel> uploadDocument({
    required String vehicleId,
    required String documentType,
    File? file,
    String? title,
    String? documentNumber,
    DateTime? expiryDate,
    String? issuer,
  }) async {
    String? fileName;
    int? fileSize;

    if (file != null) {
      fileSize = await file.length();
      if (fileSize > VehicleDocumentConfig.maxDocumentSizeBytes) {
        throw Exception('File size exceeds the 5 MB maximum limit.');
      }

      final ext = file.path.split('.').last.toLowerCase();
      if (!VehicleDocumentConfig.allowedDocumentExtensions.contains(ext)) {
        throw Exception('Only PDF, JPG, and JPEG files are allowed.');
      }
      fileName = file.path.split(Platform.pathSeparator).last;
    }

    final Map<String, dynamic> formMap = {
      'document_type': documentType,
      'title':
          title ?? VehicleDocumentModel.getDisplayNameForType(documentType),
      if (documentNumber != null && documentNumber.trim().isNotEmpty)
        'document_number': documentNumber.trim(),
      if (expiryDate != null)
        'expiry_date': expiryDate.toIso8601String().split('T').first,
      if (issuer != null && issuer.trim().isNotEmpty) 'issuer': issuer.trim(),
      if (file != null && fileName != null)
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
    };

    try {
      Response response;
      if (file != null) {
        final formData = FormData.fromMap(formMap);
        response = await dioClient.client.post(
          ApiEndpoints.vehicleDocuments(vehicleId),
          data: formData,
        );
      } else {
        response = await dioClient.client.post(
          ApiEndpoints.vehicleDocuments(vehicleId),
          data: formMap,
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final rawData = response.data;
        if (rawData is Map<String, dynamic>) {
          if (rawData['data'] is Map<String, dynamic>) {
            return VehicleDocumentModel.fromJson(
              rawData['data'] as Map<String, dynamic>,
              defaultVehicleId: vehicleId,
            );
          } else if (rawData['document'] is Map<String, dynamic>) {
            return VehicleDocumentModel.fromJson(
              rawData['document'] as Map<String, dynamic>,
              defaultVehicleId: vehicleId,
            );
          } else if (rawData['id'] != null) {
            return VehicleDocumentModel.fromJson(
              rawData,
              defaultVehicleId: vehicleId,
            );
          }
        }
      }

      throw Exception(
        'Server returned HTTP ${response.statusCode} but the uploaded document response was invalid.',
      );
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map &&
              (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to upload document');
      debugPrint(
          '❌ [VehicleDocumentRepository] uploadDocument error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [VehicleDocumentRepository] uploadDocument error: $e');
      rethrow;
    }
  }

  /// Delete document via DELETE /api/user/documents/{documentId}
  Future<bool> deleteDocument(String documentId) async {
    try {
      final response = await dioClient.client.delete(
        ApiEndpoints.userDocumentDetail(documentId),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map &&
              (e.response?.data as Map)['message'] != null
          ? (e.response?.data as Map)['message'].toString()
          : (e.message ?? 'Failed to delete document');
      debugPrint(
          '❌ [VehicleDocumentRepository] deleteDocument error: $errorMsg');
      throw Exception(errorMsg);
    } catch (e) {
      debugPrint('❌ [VehicleDocumentRepository] deleteDocument error: $e');
      rethrow;
    }
  }

  /// Merges server documents with the 3 standard slots (RC, Insurance, Aadhaar)
  List<VehicleDocumentModel> _mergeWithStandardCategories(
    String vehicleId,
    List<VehicleDocumentModel> serverDocs,
  ) {
    // Fitness certificate is removed completely from the displayed list
    final filteredServerDocs = serverDocs
        .where((d) =>
            d.documentType.toLowerCase() != 'fitness' &&
            !d.displayName.toLowerCase().contains('fitness'))
        .toList();

    final standardTypes = ['rc_book', 'insurance', 'aadhaar'];
    final result = <VehicleDocumentModel>[];

    for (final type in standardTypes) {
      final match = filteredServerDocs.firstWhere(
        (d) {
          final dt = d.documentType.toLowerCase();
          if (type == 'aadhaar') {
            return dt == 'aadhaar' ||
                dt == 'pollution' ||
                dt == 'puc' ||
                d.displayName.toLowerCase().contains('aadhaar');
          }
          return dt == type;
        },
        orElse: () => VehicleDocumentModel(
          id: 'placeholder_${type}_$vehicleId',
          vehicleId: vehicleId,
          documentType: type,
          displayName: VehicleDocumentModel.getDisplayNameForType(type),
          status: DocumentStatus.notUploaded,
        ),
      );
      result.add(match);
    }

    // Add any "other" custom documents uploaded
    for (final doc in filteredServerDocs) {
      final dt = doc.documentType.toLowerCase();
      final isStandard = dt == 'rc_book' ||
          dt == 'insurance' ||
          dt == 'aadhaar' ||
          dt == 'pollution' ||
          dt == 'puc';
      if (!isStandard) {
        result.add(doc);
      }
    }

    return result;
  }

  /// Initial fallback document slots
  List<VehicleDocumentModel> getInitialDocumentsForVehicle(String vehicleId) {
    return [
      VehicleDocumentModel(
        id: 'doc_rc_$vehicleId',
        vehicleId: vehicleId,
        documentType: 'rc_book',
        displayName: 'RC Book',
        maskingNumber: '',
        status: DocumentStatus.notUploaded,
      ),
      VehicleDocumentModel(
        id: 'doc_insurance_$vehicleId',
        vehicleId: vehicleId,
        documentType: 'insurance',
        displayName: 'Insurance Policy',
        maskingNumber: '',
        status: DocumentStatus.notUploaded,
      ),
      VehicleDocumentModel(
        id: 'doc_aadhaar_$vehicleId',
        vehicleId: vehicleId,
        documentType: 'aadhaar',
        displayName: 'Aadhaar',
        maskingNumber: '',
        status: DocumentStatus.notUploaded,
      ),
    ];
  }
}
