import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/features/driver/data/driver_repository.dart';
import 'package:yathracare_provider/features/driver/data/models/driver_personal_info_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepositoryImpl();
});

// Driver Personal Info Notifier & Provider
class DriverPersonalInfoNotifier extends Notifier<DriverPersonalInfoModel> {
  @override
  DriverPersonalInfoModel build() {
    return const DriverPersonalInfoModel();
  }

  void updateProfileImage(String? path) {
    state = state.copyWith(profileImagePath: path);
  }

  void updateFullName(String name) {
    state = state.copyWith(fullName: name);
  }

  void updateMobileNumber(String number) {
    state = state.copyWith(mobileNumber: number);
  }

  void updateEmailAddress(String email) {
    state = state.copyWith(emailAddress: email);
  }

  void updateGender(String gender) {
    state = state.copyWith(gender: gender);
  }

  void updateAddress(String address) {
    state = state.copyWith(address: address);
  }

  void updateLocationCoordinates(double? lat, double? lng) {
    state = state.copyWith(latitude: lat, longitude: lng);
  }

  void updateIdNumber(String idNumber) {
    state = state.copyWith(idNumber: idNumber);
  }

  void updateYearsOfExperience(String years) {
    state = state.copyWith(yearsOfExperience: years);
  }

  void updateAvailability(String availability) {
    state = state.copyWith(availability: availability);
  }

  void addLanguage(String lang) {
    if (lang.isNotEmpty && !state.languages.contains(lang)) {
      state = state.copyWith(languages: [...state.languages, lang]);
    }
  }

  void removeLanguage(String lang) {
    if (state.languages.length > 1) {
      state = state.copyWith(
        languages: state.languages.where((l) => l != lang).toList(),
      );
    }
  }

  void toggleBrand(String brand) {
    final updated = List<String>.from(state.brandsExperienced);
    if (updated.contains(brand)) {
      updated.remove(brand);
    } else {
      updated.add(brand);
    }
    state = state.copyWith(brandsExperienced: updated);
  }

  void addCustomBrand(String brand) {
    if (brand.isNotEmpty && !state.brandsExperienced.contains(brand)) {
      state = state
          .copyWith(brandsExperienced: [...state.brandsExperienced, brand]);
    }
  }

  void setBrandsExperienced(List<String> brands) {
    state = state.copyWith(brandsExperienced: List<String>.from(brands));
  }

  void updateAboutMe(String bio) {
    state = state.copyWith(aboutMe: bio);
  }

  void updateAge(String age) {
    state = state.copyWith(age: age);
  }

  void toggleServiceOffered(String service) {
    final updated = List<String>.from(state.servicesOffered);
    if (updated.contains(service)) {
      if (updated.length > 1) {
        updated.remove(service);
      }
    } else {
      updated.add(service);
    }
    state = state.copyWith(servicesOffered: updated);
  }

  void addCustomServiceOffered(String service) {
    final trimmed = service.trim();
    if (trimmed.isNotEmpty && !state.servicesOffered.contains(trimmed)) {
      state =
          state.copyWith(servicesOffered: [...state.servicesOffered, trimmed]);
    }
  }

  void toggleSafeAndTrusted(bool val) {
    state = state.copyWith(safeAndTrusted: val);
  }

  void toggleOnTimeService(bool val) {
    state = state.copyWith(onTimeService: val);
  }

  void toggleCleanAndHygiene(bool val) {
    state = state.copyWith(cleanAndHygiene: val);
  }

  void toggleVehicleCategory(String category) {
    final updated = List<String>.from(state.vehicleCategories);
    if (updated.contains(category)) {
      if (updated.length > 1) {
        updated.remove(category);
      }
    } else {
      updated.add(category);
    }
    state = state.copyWith(vehicleCategories: updated);
  }

  void addCustomVehicleCategory(String category) {
    final trimmed = category.trim();
    if (trimmed.isNotEmpty && !state.vehicleCategories.contains(trimmed)) {
      state = state
          .copyWith(vehicleCategories: [...state.vehicleCategories, trimmed]);
    }
  }

  void setFromModel(DriverPersonalInfoModel model) {
    state = model;
  }
}

final driverPersonalInfoProvider =
    NotifierProvider<DriverPersonalInfoNotifier, DriverPersonalInfoModel>(() {
  return DriverPersonalInfoNotifier();
});

// Driver Profile Update Notifier & Provider (exposing loading, success, error)
class DriverProfileUpdateNotifier
    extends StateNotifier<AsyncValue<DriverProfileResponse?>> {
  DriverProfileUpdateNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final DriverRepository _repository;
  final Ref _ref;

  Future<DriverProfileResponse?> fetchProfileIfNeeded() async {
    final response = await _repository.getDriverPersonalInfo();
    if (response.success && response.data != null && response.data!.id != null) {
      _ref.read(driverPersonalInfoProvider.notifier).setFromModel(response.data!);
    }
    return response;
  }

  Future<DriverProfileResponse> submitProfile(
      DriverPersonalInfoModel info) async {
    if (state.isLoading) {
      return const DriverProfileResponse(
        success: false,
        message: 'Submission already in progress.',
      );
    }

    state = const AsyncValue.loading();
    try {
      final response = await _repository.updateDriverPersonalInfo(info);
      if (response.success) {
        if (response.data != null) {
          _ref
              .read(driverPersonalInfoProvider.notifier)
              .setFromModel(response.data!);
        }
        state = AsyncValue.data(response);
      } else {
        state = AsyncValue.error(response.message, StackTrace.current);
      }
      return response;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return DriverProfileResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}

final driverProfileUpdateProvider = StateNotifierProvider<
    DriverProfileUpdateNotifier, AsyncValue<DriverProfileResponse?>>((ref) {
  final repo = ref.watch(driverRepositoryProvider);
  return DriverProfileUpdateNotifier(repo, ref);
});

// Initial 4 Driver Documents (Aadhaar, License, Experience, Technical - No workshop_proof)
const List<DocumentItemModel> driverInitialDocuments = [
  DocumentItemModel(
    id: 'aadhar',
    title: 'Aadhaar Card',
    subtitle: 'Upload valid Aadhaar Card (PDF, JPG, PNG)',
    iconSvgPath: AppIcons.aadharSvg,
    isRequired: true,
    isUploaded: false,
  ),
  DocumentItemModel(
    id: 'license',
    title: 'Driving License',
    subtitle: 'Upload valid Driving License (PDF, JPG, PNG)',
    iconSvgPath: AppIcons.aadharSvg,
    isRequired: true,
    isUploaded: false,
  ),
  DocumentItemModel(
    id: 'experience',
    title: 'Experience Certificate',
    subtitle: 'Upload experience certificate (Optional)',
    iconSvgPath: AppIcons.experienceSvg,
    isRequired: false,
    isUploaded: false,
  ),
  DocumentItemModel(
    id: 'technical',
    title: 'Technical Certificate',
    subtitle: 'Upload relevant technical or training certificate (Optional)',
    iconSvgPath: AppIcons.technicalSvg,
    isRequired: false,
    isUploaded: false,
  ),
];

// Driver Documents Provider
class DriverDocumentsNotifier extends Notifier<DocumentVerificationModel> {
  @override
  DocumentVerificationModel build() {
    return const DocumentVerificationModel(
      documents: driverInitialDocuments,
    );
  }

  void selectDocumentFile({
    required String docId,
    required File file,
    required String originalName,
    required int sizeBytes,
  }) {
    final updatedDocs = state.documents.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          fileName: originalName,
          localFilePath: file.path,
          fileSizeBytes: sizeBytes,
          uploadStatus: DocumentUploadStatus.selected,
          isUploaded: false,
          errorMessage: null,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }

  void removeDocument(String docId) {
    final updatedDocs = state.documents.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          clearLocalFile: true,
          isUploaded: false,
          uploadStatus: DocumentUploadStatus.idle,
          errorMessage: null,
          remoteDocumentId: null,
          remoteFilePath: null,
          remoteStatus: null,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }

  void setDocumentStatus(
    String docId,
    DocumentUploadStatus status, {
    String? errorMessage,
    dynamic remoteId,
    String? remoteStatus,
  }) {
    final updatedDocs = state.documents.map((doc) {
      if (doc.id == docId) {
        return doc.copyWith(
          uploadStatus: status,
          isUploaded: status == DocumentUploadStatus.uploaded,
          errorMessage: errorMessage,
          remoteDocumentId: remoteId ?? doc.remoteDocumentId,
          remoteStatus: remoteStatus ?? doc.remoteStatus,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }

  void hydrateUploadedDocuments(List<dynamic> serverDocs) {
    if (serverDocs.isEmpty) return;
    final updatedDocs = state.documents.map((doc) {
      if (doc.isUploaded ||
          doc.uploadStatus == DocumentUploadStatus.selected) {
        return doc;
      }
      for (final sDoc in serverDocs) {
        final docType = (sDoc.documentType?.toString() ?? '').toLowerCase();
        final sTitle = (sDoc.title?.toString() ?? '').toLowerCase();
        final bool matched = docType == doc.id ||
            (doc.id == 'aadhar' &&
                (docType.contains('aadhar') || sTitle.contains('aadhaar'))) ||
            (doc.id == 'license' &&
                (docType.contains('license') || sTitle.contains('driving'))) ||
            (doc.id == 'experience' && docType.contains('experience')) ||
            (doc.id == 'technical' && docType.contains('technical'));
        if (matched) {
          return doc.copyWith(
            isUploaded: true,
            uploadStatus: DocumentUploadStatus.uploaded,
            remoteDocumentId: sDoc.id,
            remoteFilePath: sDoc.filePath,
            remoteStatus: sDoc.status,
            remoteFileUrl: sDoc.fileUrl,
            fileName: sDoc.originalFilename ?? doc.fileName,
          );
        }
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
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
              newUploadedState ? (previewPath ?? AppImages.driver) : null,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }
}

final driverDocumentsProvider =
    NotifierProvider<DriverDocumentsNotifier, DocumentVerificationModel>(() {
  return DriverDocumentsNotifier();
});

class DriverDocumentUploadNotifier
    extends StateNotifier<AsyncValue<DocumentUploadResponse?>> {
  DriverDocumentUploadNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final DriverRepository _repository;
  final Ref _ref;

  /// Uploads all selected driver documents in one multipart request.
  Future<DocumentUploadResponse> uploadSelectedDocuments() async {
    if (state.isLoading) {
      return const DocumentUploadResponse(
        success: false,
        message: 'Document upload is already in progress.',
      );
    }

    final docsModel = _ref.read(driverDocumentsProvider);
    final aadharDoc =
        docsModel.documents.firstWhere((d) => d.id == 'aadhar');
    final licenseDoc =
        docsModel.documents.firstWhere((d) => d.id == 'license');

    // 1. Validate mandatory documents
    final bool hasAadhar = aadharDoc.isUploaded ||
        (aadharDoc.localFilePath != null &&
            File(aadharDoc.localFilePath!).existsSync());
    final bool hasLicense = licenseDoc.isUploaded ||
        (licenseDoc.localFilePath != null &&
            File(licenseDoc.localFilePath!).existsSync());

    if (!hasAadhar || !hasLicense) {
      final missing = <String>[];
      if (!hasAadhar) missing.add('Aadhaar Card');
      if (!hasLicense) missing.add('Driving License');
      final msg = 'Please select required documents: ${missing.join(' and ')}';
      return DocumentUploadResponse(
        success: false,
        message: msg,
      );
    }

    // 2. Collect only newly selected / pending files (skip already uploaded docs on Back + Continue)
    final filesToUpload = <String, File>{};
    for (final doc in docsModel.documents) {
      if (doc.uploadStatus == DocumentUploadStatus.selected &&
          doc.localFilePath != null &&
          doc.localFilePath!.isNotEmpty) {
        final f = File(doc.localFilePath!);
        if (f.existsSync()) {
          filesToUpload[doc.id] = f;
        }
      }
    }

    if (filesToUpload.isEmpty) {
      if (aadharDoc.isUploaded && licenseDoc.isUploaded) {
        return const DocumentUploadResponse(
          success: true,
          message: 'All documents are already uploaded.',
        );
      }
    }

    state = const AsyncValue.loading();
    final docsNotifier = _ref.read(driverDocumentsProvider.notifier);

    for (final docId in filesToUpload.keys) {
      docsNotifier.setDocumentStatus(docId, DocumentUploadStatus.uploading);
    }

    try {
      final response = await _repository.uploadDriverDocuments(filesToUpload);

      if (response.success) {
        for (final item in response.data) {
          final docId = item.documentType?.toLowerCase() ?? '';
          if (filesToUpload.containsKey(docId)) {
            docsNotifier.setDocumentStatus(
              docId,
              DocumentUploadStatus.uploaded,
              remoteId: item.id,
              remoteStatus: item.status,
            );
          }
        }
        for (final docId in filesToUpload.keys) {
          docsNotifier.setDocumentStatus(docId, DocumentUploadStatus.uploaded);
        }
        state = AsyncValue.data(response);
      } else {
        for (final docId in filesToUpload.keys) {
          docsNotifier.setDocumentStatus(
            docId,
            DocumentUploadStatus.failed,
            errorMessage: response.message,
          );
        }
        state = AsyncValue.error(response.message, StackTrace.current);
      }
      return response;
    } catch (e, st) {
      for (final docId in filesToUpload.keys) {
        docsNotifier.setDocumentStatus(
          docId,
          DocumentUploadStatus.failed,
          errorMessage: e.toString(),
        );
      }
      state = AsyncValue.error(e, st);
      return DocumentUploadResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}

final driverDocumentUploadProvider = StateNotifierProvider<
    DriverDocumentUploadNotifier, AsyncValue<DocumentUploadResponse?>>((ref) {
  final repo = ref.watch(driverRepositoryProvider);
  return DriverDocumentUploadNotifier(repo, ref);
});

final isDriverOnlineProvider = StateProvider<bool>((ref) => true);

class DriverSubmissionNotifier extends StateNotifier<AsyncValue<void>> {
  DriverSubmissionNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final DriverRepository _repository;
  final Ref _ref;

  Future<bool> submit() async {
    state = const AsyncValue.loading();
    try {
      final info = _ref.read(driverPersonalInfoProvider);
      final docs = _ref.read(driverDocumentsProvider);
      final success = await _repository.submitDriverProfile(
        personalInfo: info,
        documents: docs,
      );
      state = const AsyncValue.data(null);
      return success;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final driverSubmissionProvider =
    StateNotifierProvider<DriverSubmissionNotifier, AsyncValue<void>>((ref) {
  final repo = ref.watch(driverRepositoryProvider);
  return DriverSubmissionNotifier(repo, ref);
});
