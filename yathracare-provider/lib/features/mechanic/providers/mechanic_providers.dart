import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';
import 'package:yathracare_provider/features/mechanic/data/mechanic_repository.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_dashboard_model.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_personal_info_model.dart';
import 'package:yathracare_provider/features/mechanic/data/models/mechanic_specialization_model.dart';
import 'package:yathracare_provider/features/onboarding/data/models/document_verification_model.dart';

final mechanicRepositoryProvider = Provider<MechanicRepository>((ref) {
  return MechanicRepositoryImpl();
});

// Step 1: Personal Info Notifier & Provider
class MechanicPersonalInfoNotifier extends Notifier<MechanicPersonalInfoModel> {
  @override
  MechanicPersonalInfoModel build() {
    return const MechanicPersonalInfoModel();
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

  void updateContactNumber(String number) {
    state = state.copyWith(contactNumber: number);
  }

  void updateWhatsappNumber(String number) {
    state = state.copyWith(whatsappNumber: number);
  }

  void updateWorkAreaName(String name) {
    state = state.copyWith(workAreaName: name);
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

  void updateIdType(String idType) {
    state = state.copyWith(idType: idType);
  }

  void updateIdNumber(String idNumber) {
    state = state.copyWith(idNumber: idNumber);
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

  void updateOwnsVehicle(bool owns) {
    state = state.copyWith(ownsVehicle: owns);
  }

  void updateAboutMe(String bio) {
    state = state.copyWith(aboutMe: bio);
  }

  void setFromModel(MechanicPersonalInfoModel model) {
    state = model;
  }

  void updateFromProfileData(MechanicProfileData data) {
    state = state.copyWith(
      id: data.id,
      fullName: (data.fullName != null && data.fullName!.isNotEmpty)
          ? data.fullName
          : state.fullName,
      workAreaName: (data.workAreaName != null && data.workAreaName!.isNotEmpty)
          ? data.workAreaName
          : state.workAreaName,
      isOnline: data.isOnline,
      status: data.status ?? state.status,
    );
  }
}

final mechanicPersonalInfoProvider =
    NotifierProvider<MechanicPersonalInfoNotifier, MechanicPersonalInfoModel>(
        () {
  return MechanicPersonalInfoNotifier();
});

// Mechanic Profile Update Notifier & Provider (exposing loading, success, error)
class MechanicProfileUpdateNotifier
    extends StateNotifier<AsyncValue<MechanicProfileResponse?>> {
  MechanicProfileUpdateNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final MechanicRepository _repository;
  final Ref _ref;

  Future<MechanicProfileResponse?> fetchProfileIfNeeded() async {
    final response = await _repository.getMechanicPersonalInfo();
    if (response.success) {
      if (response.profileModel != null && response.profileModel!.id != null) {
        _ref
            .read(mechanicPersonalInfoProvider.notifier)
            .setFromModel(response.profileModel!);
      } else if (response.data != null && response.data!.id != null) {
        _ref
            .read(mechanicPersonalInfoProvider.notifier)
            .updateFromProfileData(response.data!);
      }
      if (response.specializationData != null) {
        _ref
            .read(mechanicSpecializationProvider.notifier)
            .setFromModel(response.specializationData!);
      }
    }
    return response;
  }

  Future<MechanicProfileResponse> submitProfile(
      MechanicPersonalInfoModel info) async {
    if (state.isLoading) {
      return const MechanicProfileResponse(
        success: false,
        message: 'Submission already in progress.',
      );
    }

    state = const AsyncValue.loading();
    try {
      final response = await _repository.updateMechanicPersonalInfo(info);
      if (response.success) {
        if (response.profileModel != null) {
          _ref
              .read(mechanicPersonalInfoProvider.notifier)
              .setFromModel(response.profileModel!);
        } else if (response.data != null) {
          _ref
              .read(mechanicPersonalInfoProvider.notifier)
              .updateFromProfileData(response.data!);
        }
        state = AsyncValue.data(response);
      } else {
        state = AsyncValue.error(response.message, StackTrace.current);
      }
      return response;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return MechanicProfileResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}

final mechanicProfileUpdateProvider = StateNotifierProvider<
    MechanicProfileUpdateNotifier, AsyncValue<MechanicProfileResponse?>>((ref) {
  final repo = ref.watch(mechanicRepositoryProvider);
  return MechanicProfileUpdateNotifier(repo, ref);
});

// Step 2: Specialization Notifier & Provider
class MechanicSpecializationNotifier
    extends Notifier<MechanicSpecializationModel> {
  @override
  MechanicSpecializationModel build() {
    return const MechanicSpecializationModel();
  }

  void togglePrimarySpecialization(String item) {
    final updated = Set<String>.from(state.primarySpecializations);
    if (updated.contains(item)) {
      if (updated.length > 1) updated.remove(item);
    } else {
      updated.add(item);
    }
    state = state.copyWith(primarySpecializations: updated);
  }

  void addCustomPrimarySpecialization(String item) {
    final updated = Set<String>.from(state.primarySpecializations)..add(item);
    state = state.copyWith(primarySpecializations: updated);
  }

  void toggleVehicleCategory(String item) {
    final updated = Set<String>.from(state.vehicleCategories);
    if (updated.contains(item)) {
      if (updated.length > 1) updated.remove(item);
    } else {
      updated.add(item);
    }
    state = state.copyWith(vehicleCategories: updated);
  }

  void addCustomVehicleCategory(String item) {
    final updated = Set<String>.from(state.vehicleCategories)..add(item);
    state = state.copyWith(vehicleCategories: updated);
  }

  void toggleVehicleType(String item) {
    final updated = Set<String>.from(state.vehicleTypes);
    if (updated.contains(item)) {
      if (updated.length > 1) updated.remove(item);
    } else {
      updated.add(item);
    }
    state = state.copyWith(vehicleTypes: updated);
  }

  void addCustomVehicleType(String item) {
    final updated = Set<String>.from(state.vehicleTypes)..add(item);
    state = state.copyWith(vehicleTypes: updated);
  }

  void updateYearsOfExperience(String years) {
    state = state.copyWith(yearsOfExperience: years);
  }

  void updateJobsCompleted(int count) {
    state = state.copyWith(jobsCompleted: count);
  }

  void updateAvailability(String availability) {
    state = state.copyWith(availability: availability);
  }

  void toggleBrand(String brand) {
    final updated = Set<String>.from(state.brandsExperienced);
    if (updated.contains(brand)) {
      updated.remove(brand);
    } else {
      updated.add(brand);
    }
    state = state.copyWith(brandsExperienced: updated);
  }

  void addCustomBrand(String brand) {
    final updated = Set<String>.from(state.brandsExperienced)..add(brand);
    state = state.copyWith(brandsExperienced: updated);
  }

  void setBrandsExperienced(List<String> brands) {
    state = state.copyWith(brandsExperienced: Set<String>.from(brands));
  }

  void toggleServiceType(String type) {
    final updated = Set<String>.from(state.serviceTypes);
    if (updated.contains(type)) {
      if (updated.length > 1) updated.remove(type);
    } else {
      updated.add(type);
    }
    state = state.copyWith(serviceTypes: updated);
  }

  void toggleWorkingDay(String day) {
    final updated = Set<String>.from(state.workingDays);
    if (updated.contains(day)) {
      if (updated.length > 1) updated.remove(day);
    } else {
      updated.add(day);
    }
    state = state.copyWith(workingDays: updated);
  }

  void updateWorkingHours({String? start, String? end}) {
    state = state.copyWith(
      startTime: start ?? state.startTime,
      endTime: end ?? state.endTime,
    );
  }

  void updateWorkingDistance(String distance) {
    state = state.copyWith(workingDistance: distance);
  }

  void toggleCertification(String cert) {
    final updated = Set<String>.from(state.certifications);
    if (updated.contains(cert)) {
      updated.remove(cert);
    } else {
      updated.add(cert);
    }
    state = state.copyWith(certifications: updated);
  }

  void addCustomCertification(String cert) {
    final updated = Set<String>.from(state.certifications)..add(cert);
    state = state.copyWith(certifications: updated);
  }

  void setFromModel(MechanicSpecializationModel model) {
    state = model;
  }
}

final mechanicSpecializationProvider = NotifierProvider<
    MechanicSpecializationNotifier, MechanicSpecializationModel>(() {
  return MechanicSpecializationNotifier();
});

// Step 2: Specialization Update Notifier & Provider (exposing loading, success, error)
class MechanicSpecializationUpdateNotifier
    extends StateNotifier<AsyncValue<MechanicSpecializationResponse?>> {
  MechanicSpecializationUpdateNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final MechanicRepository _repository;
  final Ref _ref;

  Future<MechanicSpecializationResponse> submitSpecialization(
      MechanicSpecializationModel specialization) async {
    if (state.isLoading) {
      return const MechanicSpecializationResponse(
        success: false,
        message: 'Submission already in progress.',
      );
    }

    state = const AsyncValue.loading();
    try {
      final response =
          await _repository.saveMechanicSpecialization(specialization);
      if (response.success) {
        if (response.data?.specializationData != null) {
          _ref
              .read(mechanicSpecializationProvider.notifier)
              .setFromModel(response.data!.specializationData!);
        }
        state = AsyncValue.data(response);
      } else {
        state = AsyncValue.error(response.message, StackTrace.current);
      }
      return response;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return MechanicSpecializationResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}

final mechanicSpecializationUpdateProvider = StateNotifierProvider<
    MechanicSpecializationUpdateNotifier,
    AsyncValue<MechanicSpecializationResponse?>>((ref) {
  final repo = ref.watch(mechanicRepositoryProvider);
  return MechanicSpecializationUpdateNotifier(repo, ref);
});

// Step 3: Mechanic Documents Provider

/// Exactly 5 Mechanic Verification Documents:
/// 1. Aadhaar Card (Mandatory)
/// 2. Driving License (Conditional on owns_vehicle)
/// 3. Experience Certificate (Optional)
/// 4. Technical Diploma / Certificate (Optional)
/// 5. Workshop ID / Proof (Optional)
const List<DocumentItemModel> mechanicInitialDocuments = [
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
    subtitle: 'Upload valid Driving License (Required if you own a vehicle)',
    iconSvgPath: AppIcons.aadharSvg,
    isRequired: true, // Evaluated dynamically against owns_vehicle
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
    title: 'Technical Diploma / Certificate',
    subtitle: 'Upload relevant technical or training certificate (Optional)',
    iconSvgPath: AppIcons.technicalSvg,
    isRequired: false,
    isUploaded: false,
  ),
  DocumentItemModel(
    id: 'workshop_proof',
    title: 'Workshop ID / Proof',
    subtitle: 'Workshop ID Card / Employment Letter (Optional)',
    iconSvgPath: AppIcons.workshopAssociationSvg,
    isRequired: false,
    isUploaded: false,
  ),
];

class MechanicDocumentsNotifier extends Notifier<DocumentVerificationModel> {
  @override
  DocumentVerificationModel build() {
    return const DocumentVerificationModel(
      documents: mechanicInitialDocuments,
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
            (doc.id == 'technical' && docType.contains('technical')) ||
            (doc.id == 'workshop_proof' && docType.contains('workshop'));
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
              newUploadedState ? (previewPath ?? AppImages.workshop) : null,
        );
      }
      return doc;
    }).toList();
    state = state.copyWith(documents: updatedDocs);
  }
}

final mechanicDocumentsProvider =
    NotifierProvider<MechanicDocumentsNotifier, DocumentVerificationModel>(() {
  return MechanicDocumentsNotifier();
});

class MechanicDocumentUploadNotifier
    extends StateNotifier<AsyncValue<DocumentUploadResponse?>> {
  MechanicDocumentUploadNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final MechanicRepository _repository;
  final Ref _ref;

  /// Uploads all selected mechanic documents in one multipart request.
  Future<DocumentUploadResponse> uploadSelectedDocuments() async {
    if (state.isLoading) {
      return const DocumentUploadResponse(
        success: false,
        message: 'Document upload is already in progress.',
      );
    }

    final docsModel = _ref.read(mechanicDocumentsProvider);
    final personalInfo = _ref.read(mechanicPersonalInfoProvider);

    final aadharDoc = docsModel.documents.firstWhere(
      (d) => d.id == 'aadhar',
      orElse: () => const DocumentItemModel(
        id: 'aadhar',
        title: 'Aadhaar Card',
        subtitle: '',
        iconSvgPath: '',
        isRequired: true,
      ),
    );

    final licenseDoc = docsModel.documents.firstWhere(
      (d) => d.id == 'license',
      orElse: () => const DocumentItemModel(
        id: 'license',
        title: 'Driving License',
        subtitle: '',
        iconSvgPath: '',
        isRequired: false,
      ),
    );

    // 1. Validate mandatory Aadhaar document
    final bool hasAadhar = aadharDoc.isUploaded ||
        (aadharDoc.localFilePath != null &&
            File(aadharDoc.localFilePath!).existsSync());

    // 2. Validate Driving License conditionally: required only when owns_vehicle = true
    final bool ownsVehicle = personalInfo.ownsVehicle;
    final bool hasLicense = licenseDoc.isUploaded ||
        (licenseDoc.localFilePath != null &&
            File(licenseDoc.localFilePath!).existsSync());

    if (!hasAadhar || (ownsVehicle && !hasLicense)) {
      final missing = <String>[];
      if (!hasAadhar) missing.add('Aadhaar Card');
      if (ownsVehicle && !hasLicense) missing.add('Driving License');
      final msg = 'Please select required documents: ${missing.join(' and ')}';
      return DocumentUploadResponse(
        success: false,
        message: msg,
      );
    }

    // 3. Collect only newly selected / pending files (skip already uploaded docs on Back + Continue)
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
      final mandatorySatisfied =
          aadharDoc.isUploaded && (!ownsVehicle || licenseDoc.isUploaded);
      if (mandatorySatisfied) {
        return const DocumentUploadResponse(
          success: true,
          message: 'All documents are already uploaded.',
        );
      }
    }

    state = const AsyncValue.loading();
    final docsNotifier = _ref.read(mechanicDocumentsProvider.notifier);

    for (final docId in filesToUpload.keys) {
      docsNotifier.setDocumentStatus(docId, DocumentUploadStatus.uploading);
    }

    try {
      final response =
          await _repository.uploadMechanicDocuments(filesToUpload);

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

final mechanicDocumentUploadProvider = StateNotifierProvider<
    MechanicDocumentUploadNotifier, AsyncValue<DocumentUploadResponse?>>((ref) {
  final repo = ref.watch(mechanicRepositoryProvider);
  return MechanicDocumentUploadNotifier(repo, ref);
});

// Step 4: Submission State & Provider
class MechanicSubmissionNotifier extends StateNotifier<AsyncValue<void>> {
  MechanicSubmissionNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  final MechanicRepository _repository;
  final Ref _ref;

  Future<bool> submit() async {
    state = const AsyncValue.loading();
    try {
      final personalInfo = _ref.read(mechanicPersonalInfoProvider);
      final specialization = _ref.read(mechanicSpecializationProvider);
      final documents = _ref.read(mechanicDocumentsProvider);
      final success = await _repository.submitMechanicProfile(
        personalInfo: personalInfo,
        specialization: specialization,
        documents: documents,
      );
      state = const AsyncValue.data(null);
      return success;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final mechanicSubmissionProvider =
    StateNotifierProvider<MechanicSubmissionNotifier, AsyncValue<void>>((ref) {
  final repo = ref.watch(mechanicRepositoryProvider);
  return MechanicSubmissionNotifier(repo, ref);
});

// Step 5: Dashboard State & Providers
class MechanicDashboardNotifier
    extends StateNotifier<AsyncValue<MechanicDashboardModel>> {
  MechanicDashboardNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    loadDashboard();
  }

  final MechanicRepository _repository;

  Future<void> loadDashboard() async {
    state = const AsyncValue.loading();
    try {
      final data = await _repository.getDashboardData();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> acceptRequest(ServiceRequestModel request) async {
    final current = state.value;
    if (current == null) return;
    try {
      await _repository.acceptServiceRequest(request.id);
      final updatedRequests =
          current.newServiceRequests.where((r) => r.id != request.id).toList();
      state = AsyncValue.data(
        current.copyWith(
          newServiceRequests: updatedRequests,
          acceptedJobsCount: current.acceptedJobsCount + 1,
          newJobsCount: current.newJobsCount > 0 ? current.newJobsCount - 1 : 0,
        ),
      );
    } catch (_) {}
  }

  Future<void> declineRequest(ServiceRequestModel request) async {
    final current = state.value;
    if (current == null) return;
    try {
      await _repository.declineServiceRequest(request.id);
      final updatedRequests =
          current.newServiceRequests.where((r) => r.id != request.id).toList();
      state = AsyncValue.data(
        current.copyWith(
          newServiceRequests: updatedRequests,
          newJobsCount: current.newJobsCount > 0 ? current.newJobsCount - 1 : 0,
        ),
      );
    } catch (_) {}
  }

  Future<void> completeCurrentJob(String jobId) async {
    final current = state.value;
    if (current == null) return;
    try {
      await _repository.completeCurrentJob(jobId);
      state = AsyncValue.data(
        current.copyWith(
          currentJob: null,
          completedRequestsCount: current.completedRequestsCount + 1,
        ),
      );
    } catch (_) {}
  }
}

final mechanicDashboardStateProvider = StateNotifierProvider<
    MechanicDashboardNotifier, AsyncValue<MechanicDashboardModel>>((ref) {
  final repo = ref.watch(mechanicRepositoryProvider);
  return MechanicDashboardNotifier(repo);
});

final mechanicDashboardProvider =
    FutureProvider<MechanicDashboardModel>((ref) async {
  final repository = ref.watch(mechanicRepositoryProvider);
  return repository.getDashboardData();
});

final isMechanicOnlineProvider = StateProvider<bool>((ref) => true);
