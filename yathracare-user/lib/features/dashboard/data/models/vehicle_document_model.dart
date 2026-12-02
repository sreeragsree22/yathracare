import 'package:yathra_care/core/utils/image_url_normalizer.dart';

enum DocumentStatus {
  notUploaded,
  uploading,
  uploaded,
  uploadFailed,
}

class VehicleDocumentModel {
  final String id;
  final String vehicleId;
  final String documentType; // 'rc_book', 'insurance', 'pollution', 'fitness', 'aadhaar', 'driving_license', 'other'
  final String displayName;
  final String maskingNumber;
  final String? documentNumber;
  final String? policyNumber;
  final String issuerText;
  final DocumentStatus status;
  final String? fileName;
  final int? fileSize;
  final String? fileUrl;
  final String? previewUrl;
  final String? localFilePath;
  final DateTime? uploadedAt;
  final DateTime? startDate;
  final DateTime? expiryDate;

  const VehicleDocumentModel({
    required this.id,
    required this.vehicleId,
    required this.documentType,
    required this.displayName,
    this.maskingNumber = '',
    this.documentNumber,
    this.policyNumber,
    this.issuerText = '',
    this.status = DocumentStatus.notUploaded,
    this.fileName,
    this.fileSize,
    this.fileUrl,
    this.previewUrl,
    this.localFilePath,
    this.uploadedAt,
    this.startDate,
    this.expiryDate,
  });

  bool get isUploaded => status == DocumentStatus.uploaded;

  bool get hasFile =>
      (fileUrl != null && fileUrl!.trim().isNotEmpty) ||
      (previewUrl != null && previewUrl!.trim().isNotEmpty) ||
      (localFilePath != null && localFilePath!.trim().isNotEmpty);

  String? get effectiveFileUrl {
    final raw = (fileUrl != null && fileUrl!.trim().isNotEmpty)
        ? fileUrl!.trim()
        : ((previewUrl != null && previewUrl!.trim().isNotEmpty) ? previewUrl!.trim() : null);
    return normalizeImageUrl(raw);
  }

  String? get effectivePreviewUrl {
    final raw = (previewUrl != null && previewUrl!.trim().isNotEmpty)
        ? previewUrl!.trim()
        : ((fileUrl != null && fileUrl!.trim().isNotEmpty) ? fileUrl!.trim() : null);
    return normalizeImageUrl(raw);
  }

  String get fileExtension {
    final raw = (fileName ?? fileUrl ?? previewUrl ?? localFilePath ?? '').toLowerCase();
    final clean = raw.split('?').first.split('#').first;
    if (clean.contains('.')) {
      return clean.split('.').last;
    }
    return '';
  }

  bool get isPdf {
    final ext = fileExtension;
    if (ext == 'pdf') return true;
    final raw = (fileName ?? fileUrl ?? previewUrl ?? localFilePath ?? '').toLowerCase();
    return raw.contains('.pdf');
  }

  bool get isImage {
    final ext = fileExtension;
    if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp' || ext == 'gif' || ext == 'bmp') {
      return true;
    }
    final raw = (fileName ?? fileUrl ?? previewUrl ?? localFilePath ?? '').toLowerCase();
    return raw.contains('.jpg') || raw.contains('.jpeg') || raw.contains('.png') || raw.contains('.webp');
  }

  String? get formattedDateRange {
    if (startDate != null && expiryDate != null) {
      return '${formatDate(startDate!)} - ${formatDate(expiryDate!)}';
    } else if (expiryDate != null) {
      return 'Expires: ${formatDate(expiryDate!)}';
    } else if (startDate != null) {
      return 'Starts: ${formatDate(startDate!)}';
    }
    return null;
  }

  static String formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String get displayMaskedNumber {
    if (status != DocumentStatus.uploaded) {
      return 'Not Uploaded';
    }

    final numToCheck = documentNumber ?? policyNumber;
    if (numToCheck != null && numToCheck.trim().isNotEmpty) {
      final digitsOnly = numToCheck.replaceAll(RegExp(r'\s+'), '');
      if (digitsOnly.length >= 4) {
        final last4 = digitsOnly.substring(digitsOnly.length - 4);
        return '•••• •••• $last4';
      }
      return numToCheck;
    }
    return 'Uploaded';
  }

  static String getDisplayNameForType(String type) {
    switch (type.toLowerCase()) {
      case 'rc_book':
      case 'rc':
        return 'RC Book';
      case 'insurance':
      case 'insurance_policy':
      case 'insurance_card':
        return 'Insurance Policy';
      case 'aadhaar':
      case 'aadhaar_card':
      case 'aadhar':
      case 'pollution':
      case 'puc':
        return 'Aadhaar';
      case 'driving_license':
      case 'dl':
        return 'Driving License';
      case 'other':
      default:
        return 'Other Document';
    }
  }

  VehicleDocumentModel copyWith({
    String? id,
    String? vehicleId,
    String? documentType,
    String? displayName,
    String? maskingNumber,
    String? documentNumber,
    String? policyNumber,
    String? issuerText,
    DocumentStatus? status,
    String? fileName,
    int? fileSize,
    String? fileUrl,
    String? previewUrl,
    String? localFilePath,
    DateTime? uploadedAt,
    DateTime? startDate,
    DateTime? expiryDate,
  }) {
    return VehicleDocumentModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      documentType: documentType ?? this.documentType,
      displayName: displayName ?? this.displayName,
      maskingNumber: maskingNumber ?? this.maskingNumber,
      documentNumber: documentNumber ?? this.documentNumber,
      policyNumber: policyNumber ?? this.policyNumber,
      issuerText: issuerText ?? this.issuerText,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      fileUrl: fileUrl ?? this.fileUrl,
      previewUrl: previewUrl ?? this.previewUrl,
      localFilePath: localFilePath ?? this.localFilePath,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  factory VehicleDocumentModel.fromJson(Map<String, dynamic> json, {String? defaultVehicleId}) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString());
    }

    final id = json['id']?.toString() ?? '';
    final vehicleId = json['vehicle_id']?.toString() ?? defaultVehicleId ?? '';
    final docType = json['document_type']?.toString().toLowerCase() ?? 'other';
    String title = json['title']?.toString() ??
        json['document_title']?.toString() ??
        getDisplayNameForType(docType);
    if (docType == 'pollution' || docType == 'puc' || title.toLowerCase().contains('pollution')) {
      title = 'Aadhaar';
    }
    final docNumber = json['document_number']?.toString() ?? json['number']?.toString();
    final fileUrl = json['file_url']?.toString() ?? json['document_url']?.toString();
    final previewUrl = json['preview_url']?.toString();

    final effectiveRawUrl = fileUrl ?? previewUrl;
    final fileName = json['file_name']?.toString() ??
        (effectiveRawUrl != null && effectiveRawUrl.contains('/')
            ? effectiveRawUrl.split('/').last.split('?').first
            : null);
    final fileSize = json['file_size'] is int
        ? json['file_size'] as int
        : int.tryParse(json['file_size']?.toString() ?? '0');
    final expiryDate = parseDate(json['expiry_date'] ?? json['expires_at']);
    final uploadedAt = parseDate(json['created_at'] ?? json['uploaded_at']);

    // Check status: approved, active, uploaded, or has valid fileUrl/previewUrl
    final rawStatus = json['status']?.toString().toLowerCase();
    final isUploadedDoc = rawStatus == 'approved' ||
        rawStatus == 'active' ||
        rawStatus == 'uploaded' ||
        rawStatus == 'verified' ||
        (effectiveRawUrl != null && effectiveRawUrl.trim().isNotEmpty);

    return VehicleDocumentModel(
      id: id,
      vehicleId: vehicleId,
      documentType: docType,
      displayName: title,
      documentNumber: docNumber,
      issuerText: json['issuer']?.toString() ?? '',
      status: isUploadedDoc ? DocumentStatus.uploaded : DocumentStatus.notUploaded,
      fileName: fileName,
      fileSize: fileSize,
      fileUrl: fileUrl,
      previewUrl: previewUrl,
      uploadedAt: uploadedAt,
      expiryDate: expiryDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'vehicle_id': vehicleId,
    'document_type': documentType,
    'title': displayName,
    if (documentNumber != null) 'document_number': documentNumber,
    if (expiryDate != null) 'expiry_date': expiryDate!.toIso8601String().split('T').first,
    if (fileUrl != null) 'file_url': fileUrl,
    if (previewUrl != null) 'preview_url': previewUrl,
  };
}
