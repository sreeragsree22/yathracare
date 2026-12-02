import 'package:yathracare_provider/core/constants/app_icons.dart';
import 'package:yathracare_provider/core/constants/app_images.dart';

enum DocumentUploadStatus {
  idle,
  selected,
  processing,
  uploading,
  uploaded,
  failed,
}

class DocumentItemModel {
  const DocumentItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconSvgPath,
    required this.isRequired,
    this.isUploaded = false,
    this.fileName,
    this.previewImagePath,
    this.locationId,
    this.locationName,
    this.localFilePath,
    this.fileSizeBytes,
    this.remoteDocumentId,
    this.remoteFilePath,
    this.remoteFileUrl,
    this.remoteStatus,
    this.branchId,
    this.uploadStatus = DocumentUploadStatus.idle,
    this.errorMessage,
  });

  final String id;
  final String title;
  final String subtitle;
  final String iconSvgPath;
  final bool isRequired;
  final bool isUploaded;
  final String? fileName;
  final String? previewImagePath;
  final String? locationId;
  final String? locationName;
  final String? localFilePath;
  final int? fileSizeBytes;
  final dynamic remoteDocumentId;
  final String? remoteFilePath;
  final String? remoteFileUrl;
  final String? remoteStatus;
  final String? branchId;
  final DocumentUploadStatus uploadStatus;
  final String? errorMessage;

  bool get isPdf {
    final path = (localFilePath ?? remoteFileUrl ?? remoteFilePath ?? fileName ?? '').toLowerCase();
    return path.endsWith('.pdf');
  }

  bool get isImage {
    final path = (localFilePath ?? remoteFileUrl ?? remoteFilePath ?? fileName ?? '').toLowerCase();
    return !isPdf &&
        (path.endsWith('.jpg') ||
            path.endsWith('.jpeg') ||
            path.endsWith('.png') ||
            path.endsWith('.webp') ||
            path.startsWith('http') ||
            path.contains('provider_photos'));
  }

  DocumentItemModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? iconSvgPath,
    bool? isRequired,
    bool? isUploaded,
    String? fileName,
    String? previewImagePath,
    String? locationId,
    String? locationName,
    String? localFilePath,
    int? fileSizeBytes,
    dynamic remoteDocumentId,
    String? remoteFilePath,
    String? remoteFileUrl,
    String? remoteStatus,
    String? branchId,
    DocumentUploadStatus? uploadStatus,
    String? errorMessage,
    bool clearLocalFile = false,
  }) {
    return DocumentItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconSvgPath: iconSvgPath ?? this.iconSvgPath,
      isRequired: isRequired ?? this.isRequired,
      isUploaded: isUploaded ?? this.isUploaded,
      fileName: clearLocalFile ? null : (fileName ?? this.fileName),
      previewImagePath: previewImagePath ?? this.previewImagePath,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      localFilePath:
          clearLocalFile ? null : (localFilePath ?? this.localFilePath),
      fileSizeBytes:
          clearLocalFile ? null : (fileSizeBytes ?? this.fileSizeBytes),
      remoteDocumentId: remoteDocumentId ?? this.remoteDocumentId,
      remoteFilePath: remoteFilePath ?? this.remoteFilePath,
      remoteFileUrl: remoteFileUrl ?? this.remoteFileUrl,
      remoteStatus: remoteStatus ?? this.remoteStatus,
      branchId: branchId ?? this.branchId,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  factory DocumentItemModel.fromJson(Map<String, dynamic> json) {
    return DocumentItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      iconSvgPath: json['icon_svg_path'] as String? ?? AppIcons.aadharSvg,
      isRequired: json['is_required'] as bool? ?? false,
      isUploaded: json['is_uploaded'] as bool? ?? false,
      fileName: json['file_name'] as String?,
      previewImagePath: json['preview_image_path'] as String?,
      locationId: json['location_id'] as String?,
      locationName: json['location_name'] as String?,
      localFilePath: json['local_file_path'] as String?,
      fileSizeBytes: json['file_size_bytes'] as int?,
      remoteDocumentId: json['remote_document_id'],
      remoteFilePath: json['remote_file_path'] as String?,
      remoteFileUrl: json['remote_file_url'] as String? ?? json['file_url'] as String?,
      remoteStatus: json['remote_status'] as String?,
      branchId: json['branch_id'] as String?,
      uploadStatus: json['is_uploaded'] == true
          ? DocumentUploadStatus.uploaded
          : DocumentUploadStatus.idle,
      errorMessage: json['error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon_svg_path': iconSvgPath,
      'is_required': isRequired,
      'is_uploaded': isUploaded,
      'file_name': fileName,
      'preview_image_path': previewImagePath,
      'location_id': locationId,
      'location_name': locationName,
      'local_file_path': localFilePath,
      'file_size_bytes': fileSizeBytes,
      'remote_document_id': remoteDocumentId,
      'remote_file_path': remoteFilePath,
      'remote_status': remoteStatus,
      'branch_id': branchId,
      'upload_status': uploadStatus.name,
      'error_message': errorMessage,
    };
  }
}

class DocumentVerificationModel {
  const DocumentVerificationModel({
    this.documents = const [
      DocumentItemModel(
        id: 'aadhar',
        title: 'Aadhar Card',
        subtitle: 'Upload front side of the Aadhar Card',
        iconSvgPath: AppIcons.aadharSvg,
        isRequired: true,
        isUploaded: false,
        fileName: null,
        previewImagePath: AppImages.workshop,
      ),
      DocumentItemModel(
        id: 'license',
        title: 'Driving License',
        subtitle: 'Upload valid Driving License',
        iconSvgPath: AppIcons.aadharSvg,
        isRequired: true,
        isUploaded: false,
        fileName: null,
        previewImagePath: AppImages.mechanic,
      ),
      DocumentItemModel(
        id: 'experience',
        title: 'Experience Certificate',
        subtitle: 'Upload experience certificate (Optional)',
        iconSvgPath: AppIcons.experienceSvg,
        isRequired: false,
        isUploaded: false,
        fileName: null,
        previewImagePath: null,
      ),
      DocumentItemModel(
        id: 'technical',
        title: 'Technical Certificate',
        subtitle: 'Upload relevant technical or training certificate.(if any)',
        iconSvgPath: AppIcons.technicalSvg,
        isRequired: false,
        isUploaded: false,
        fileName: null,
        previewImagePath: AppImages.towing,
      ),
      DocumentItemModel(
        id: 'workshop_proof',
        title: 'Workshop Association Proof',
        subtitle: 'Workshop ID Card / Employment Letter',
        iconSvgPath: AppIcons.workshopAssociationSvg,
        isRequired: false,
        isUploaded: false,
        fileName: null,
        previewImagePath: AppImages.doorstepService,
      ),
    ],
  });

  final List<DocumentItemModel> documents;

  DocumentVerificationModel copyWith({
    List<DocumentItemModel>? documents,
  }) {
    return DocumentVerificationModel(
      documents: documents ?? this.documents,
    );
  }

  factory DocumentVerificationModel.fromJson(Map<String, dynamic> json) {
    return DocumentVerificationModel(
      documents: (json['documents'] as List<dynamic>?)
              ?.map(
                  (e) => DocumentItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'documents': documents.map((e) => e.toJson()).toList(),
    };
  }
}

/// Represents an individual document item returned in the upload response.
class DocumentUploadItemResponse {
  final dynamic id;
  final dynamic providerId;
  final String? branchId;
  final String? documentType;
  final String? title;
  final String? filePath;
  final String? originalFilename;
  final String? status;

  const DocumentUploadItemResponse({
    this.id,
    this.providerId,
    this.branchId,
    this.documentType,
    this.title,
    this.filePath,
    this.originalFilename,
    this.status,
  });

  factory DocumentUploadItemResponse.fromJson(Map<String, dynamic> json) {
    return DocumentUploadItemResponse(
      id: json['id'],
      providerId: json['provider_id'],
      branchId: json['branch_id']?.toString(),
      documentType: json['document_type']?.toString(),
      title: json['title']?.toString(),
      filePath: json['file_path']?.toString(),
      originalFilename: json['original_filename']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (branchId != null) 'branch_id': branchId,
      if (documentType != null) 'document_type': documentType,
      if (title != null) 'title': title,
      if (filePath != null) 'file_path': filePath,
      if (originalFilename != null) 'original_filename': originalFilename,
      if (status != null) 'status': status,
    };
  }
}

/// Response payload from POST /api/onboarding/documents.
class DocumentUploadResponse {
  final bool success;
  final String message;
  final List<DocumentUploadItemResponse> data;
  final Map<String, dynamic>? errors;

  const DocumentUploadResponse({
    required this.success,
    required this.message,
    this.data = const [],
    this.errors,
  });

  factory DocumentUploadResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    List<DocumentUploadItemResponse> parsedData = [];
    if (rawData is List) {
      parsedData = rawData
          .whereType<Map<String, dynamic>>()
          .map((e) => DocumentUploadItemResponse.fromJson(e))
          .toList();
    } else if (rawData is Map<String, dynamic>) {
      parsedData = [DocumentUploadItemResponse.fromJson(rawData)];
    }

    return DocumentUploadResponse(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      data: parsedData,
      errors: json['errors'] is Map<String, dynamic>
          ? json['errors'] as Map<String, dynamic>
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
      if (errors != null) 'errors': errors,
    };
  }
}
