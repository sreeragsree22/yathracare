import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/dashboard/data/models/vehicle_document_model.dart';
import 'package:yathra_care/features/dashboard/data/repositories/vehicle_document_repository.dart';

final vehicleDocumentRepositoryProvider = Provider<VehicleDocumentRepository>((ref) {
  return VehicleDocumentRepository();
});

class VehicleDocumentsNotifier extends StateNotifier<Map<String, List<VehicleDocumentModel>>> {
  final VehicleDocumentRepository _repository;

  VehicleDocumentsNotifier(this._repository) : super({});

  List<VehicleDocumentModel> getDocumentsForVehicle(String vehicleId) {
    return state[vehicleId] ?? _repository.getInitialDocumentsForVehicle(vehicleId);
  }

  Future<List<VehicleDocumentModel>> loadDocuments(String vehicleId) async {
    try {
      final docs = await _repository.fetchDocumentsForVehicle(vehicleId);
      state = {...state, vehicleId: docs};
      return docs;
    } catch (e) {
      debugPrint('ℹ️ [VehicleDocumentsNotifier] loadDocuments error: $e');
      final fallback = _repository.getInitialDocumentsForVehicle(vehicleId);
      state = {...state, vehicleId: fallback};
      return fallback;
    }
  }

  Future<VehicleDocumentModel> uploadDocumentFile({
    required String vehicleId,
    required String documentType,
    File? file,
    String? title,
    String? documentNumber,
    DateTime? expiryDate,
    String? issuer,
  }) async {
    try {
      final uploaded = await _repository.uploadDocument(
        vehicleId: vehicleId,
        documentType: documentType,
        file: file,
        title: title,
        documentNumber: documentNumber,
        expiryDate: expiryDate,
        issuer: issuer,
      );

      final currentDocs = getDocumentsForVehicle(vehicleId);
      final index = currentDocs.indexWhere((d) {
        if (d.id == uploaded.id) return true;
        if (documentType != 'other' && d.documentType.toLowerCase() == documentType.toLowerCase()) return true;
        return false;
      });

      List<VehicleDocumentModel> updatedList;
      if (index >= 0) {
        updatedList = List<VehicleDocumentModel>.from(currentDocs);
        updatedList[index] = uploaded;
      } else {
        updatedList = [...currentDocs, uploaded];
      }

      state = {...state, vehicleId: updatedList};
      return uploaded;
    } catch (e) {
      debugPrint('❌ [VehicleDocumentsNotifier] uploadDocumentFile error: $e');
      rethrow;
    }
  }

  /// Downloads a document file to device storage and saves local path in state.
  Future<File> downloadDocument({
    required String vehicleId,
    required VehicleDocumentModel document,
    void Function(int received, int total)? onProgress,
  }) async {
    final effectiveUrl = document.effectiveFileUrl ?? document.effectivePreviewUrl;
    if (effectiveUrl == null || effectiveUrl.trim().isEmpty) {
      if (document.localFilePath != null && File(document.localFilePath!).existsSync()) {
        return File(document.localFilePath!);
      }
      throw Exception('No file URL or local file path available for this document.');
    }

    final ext = document.fileExtension.isNotEmpty ? '.${document.fileExtension}' : '.pdf';
    final targetName = document.fileName ?? '${document.documentType}_${document.id}$ext';

    final downloadedFile = await _repository.downloadDocumentFile(
      fileUrl: effectiveUrl,
      targetFileName: targetName,
      onProgress: onProgress,
    );

    // Update document localFilePath in state
    final currentDocs = getDocumentsForVehicle(vehicleId);
    final index = currentDocs.indexWhere((d) => d.id == document.id);
    if (index >= 0) {
      final updatedList = List<VehicleDocumentModel>.from(currentDocs);
      updatedList[index] = currentDocs[index].copyWith(
        localFilePath: downloadedFile.path,
      );
      state = {...state, vehicleId: updatedList};
    }

    return downloadedFile;
  }

  Future<bool> deleteDocumentById({
    required String vehicleId,
    required String docId,
    required String documentType,
  }) async {
    try {
      final success = await _repository.deleteDocument(docId);
      if (success) {
        final currentDocs = getDocumentsForVehicle(vehicleId);
        final updatedDocs = currentDocs.map((doc) {
          if (doc.id == docId || doc.documentType == documentType) {
            return VehicleDocumentModel(
              id: 'placeholder_${documentType}_$vehicleId',
              vehicleId: vehicleId,
              documentType: documentType,
              displayName: VehicleDocumentModel.getDisplayNameForType(documentType),
              status: DocumentStatus.notUploaded,
            );
          }
          return doc;
        }).toList();

        state = {...state, vehicleId: updatedDocs};
      }
      return success;
    } catch (e) {
      debugPrint('❌ [VehicleDocumentsNotifier] deleteDocumentById error: $e');
      rethrow;
    }
  }

  void addDocument(String vehicleId, VehicleDocumentModel doc) {
    final currentDocs = getDocumentsForVehicle(vehicleId);
    state = {...state, vehicleId: [...currentDocs, doc]};
  }

  void removeDocumentPermanently({
    required String vehicleId,
    required String docId,
  }) {
    final currentDocs = getDocumentsForVehicle(vehicleId);
    final updatedDocs = currentDocs.where((doc) => doc.id != docId).toList();
    state = {...state, vehicleId: updatedDocs};
  }

  // Backward compatible helper for existing UI calls
  void uploadDocument({
    required String vehicleId,
    required String documentType,
    String? docId,
    required String fileName,
    required int fileSize,
    required String filePath,
  }) {
    final currentDocs = getDocumentsForVehicle(vehicleId);
    final updatedDocs = currentDocs.map((doc) {
      final matches = docId != null ? doc.id == docId : doc.documentType == documentType;
      if (matches) {
        return doc.copyWith(
          status: DocumentStatus.uploaded,
          fileName: fileName,
          fileSize: fileSize,
          localFilePath: filePath,
          uploadedAt: DateTime.now(),
        );
      }
      return doc;
    }).toList();

    state = {...state, vehicleId: updatedDocs};
  }

  void deleteDocument({
    required String vehicleId,
    required String documentType,
    String? docId,
  }) {
    final currentDocs = getDocumentsForVehicle(vehicleId);
    final updatedDocs = currentDocs.map((doc) {
      if ((docId != null && doc.id == docId) || doc.documentType == documentType) {
        return VehicleDocumentModel(
          id: 'placeholder_${documentType}_$vehicleId',
          vehicleId: vehicleId,
          documentType: documentType,
          displayName: VehicleDocumentModel.getDisplayNameForType(documentType),
          status: DocumentStatus.notUploaded,
        );
      }
      return doc;
    }).toList();

    state = {...state, vehicleId: updatedDocs};
  }
}

final vehicleDocumentsProvider =
    StateNotifierProvider<VehicleDocumentsNotifier, Map<String, List<VehicleDocumentModel>>>((ref) {
  final repo = ref.watch(vehicleDocumentRepositoryProvider);
  return VehicleDocumentsNotifier(repo);
});

final vehicleDocumentsForSelectedProvider =
    Provider.family<List<VehicleDocumentModel>, String>((ref, vehicleId) {
  final notifier = ref.watch(vehicleDocumentsProvider.notifier);
  final map = ref.watch(vehicleDocumentsProvider);
  return map[vehicleId] ?? notifier.getDocumentsForVehicle(vehicleId);
});
