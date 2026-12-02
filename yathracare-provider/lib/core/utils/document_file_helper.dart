import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Exception thrown when document file validation or compression fails.
class DocumentValidationException implements Exception {
  final String message;
  const DocumentValidationException(this.message);

  @override
  String toString() => message;
}

/// Result of document validation and compression processing.
class ProcessedDocumentFile {
  final File file;
  final String originalName;
  final int originalSizeBytes;
  final int finalSizeBytes;
  final String extension;
  final bool wasCompressed;

  const ProcessedDocumentFile({
    required this.file,
    required this.originalName,
    required this.originalSizeBytes,
    required this.finalSizeBytes,
    required this.extension,
    this.wasCompressed = false,
  });
}

/// Helper service for validating and compressing document uploads.
class DocumentFileHelper {
  DocumentFileHelper._();

  /// 5 MB in bytes (documented limit).
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  /// Supported document extensions.
  static const Set<String> supportedExtensions = {
    'pdf',
    'png',
    'jpg',
    'jpeg',
  };

  /// Formats byte count to human-readable string (e.g. 1.2 MB, 450 KB).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Normalizes a document ID to its API document-type field name.
  /// Strips any branch ID prefix (e.g. 'branch_123_trade_license' -> 'trade_license').
  static String normalizeDocumentType(String docId) {
    final lower = docId.toLowerCase().trim();
    if (lower.endsWith('_trade_license') || lower == 'trade_license') {
      return 'trade_license';
    }
    if (lower.endsWith('_lease_agreement') || lower == 'lease_agreement') {
      return 'lease_agreement';
    }
    if (lower.endsWith('_fire_noc') || lower == 'fire_noc') {
      return 'fire_noc';
    }
    if (lower == 'license' || lower == 'driving_license') {
      return 'driving_license';
    }
    if (lower == 'aadhar' || lower == 'aadhar_card') {
      return 'aadhar';
    }
    if (lower == 'experience' || lower == 'experience_certificate') {
      return 'experience_certificate';
    }
    if (lower == 'technical' || lower == 'technical_certificate') {
      return 'technical_certificate';
    }
    if (lower == 'workshop_proof' || lower == 'workshop_association_proof') {
      return 'workshop_association_proof';
    }
    return lower;
  }

  /// Validates a raw document file against format and size constraints.
  /// Automatically compresses oversized JPG/PNG images.
  /// Rejects oversized PDFs (>5MB) with an instructive error message.
  static Future<ProcessedDocumentFile> validateAndProcessFile(
    File rawFile,
    String originalFilename,
  ) async {
    if (!await rawFile.exists()) {
      throw const DocumentValidationException('Selected file does not exist.');
    }

    final ext = originalFilename.contains('.')
        ? originalFilename.split('.').last.toLowerCase().trim()
        : '';

    if (!supportedExtensions.contains(ext)) {
      throw DocumentValidationException(
        'Unsupported file format: .$ext. Supported formats are: PDF, PNG, JPG.',
      );
    }

    final originalSizeBytes = await rawFile.length();
    if (originalSizeBytes <= 0) {
      throw const DocumentValidationException('Selected file is empty (0 bytes).');
    }

    // If file is already at or below 5MB, do not unnecessarily recompress.
    if (originalSizeBytes <= maxFileSizeBytes) {
      return ProcessedDocumentFile(
        file: rawFile,
        originalName: originalFilename,
        originalSizeBytes: originalSizeBytes,
        finalSizeBytes: originalSizeBytes,
        extension: ext,
        wasCompressed: false,
      );
    }

    // File exceeds 5MB:
    if (ext == 'pdf') {
      throw DocumentValidationException(
        'PDF file size (${formatBytes(originalSizeBytes)}) exceeds the 5MB limit. Please select a compressed or optimized PDF.',
      );
    }

    // Image compression for oversized JPG/PNG
    try {
      final tempDir = await Directory.systemTemp.createTemp('yathracare_docs_');
      final targetPath =
          '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

      XFile? compressedXFile;
      try {
        compressedXFile = await FlutterImageCompress.compressAndGetFile(
          rawFile.absolute.path,
          targetPath,
          quality: 80,
          minWidth: 1920,
          minHeight: 1920,
          format: CompressFormat.jpeg,
        );
      } catch (nativeErr) {
        debugPrint(
            '⚠️ [DocumentFileHelper] Native image compression failed or unavailable in test environment: $nativeErr');
      }

      if (compressedXFile != null) {
        final compressedFile = File(compressedXFile.path);
        final compressedSize = await compressedFile.length();

        if (compressedSize <= maxFileSizeBytes) {
          return ProcessedDocumentFile(
            file: compressedFile,
            originalName: originalFilename,
            originalSizeBytes: originalSizeBytes,
            finalSizeBytes: compressedSize,
            extension: 'jpg',
            wasCompressed: true,
          );
        }

        // Secondary pass if still oversized
        final targetPath2 =
            '${tempDir.path}/compressed_pass2_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final pass2XFile = await FlutterImageCompress.compressAndGetFile(
          compressedFile.absolute.path,
          targetPath2,
          quality: 60,
          minWidth: 1280,
          minHeight: 1280,
          format: CompressFormat.jpeg,
        );

        if (pass2XFile != null) {
          final pass2File = File(pass2XFile.path);
          final pass2Size = await pass2File.length();
          if (pass2Size <= maxFileSizeBytes) {
            return ProcessedDocumentFile(
              file: pass2File,
              originalName: originalFilename,
              originalSizeBytes: originalSizeBytes,
              finalSizeBytes: pass2Size,
              extension: 'jpg',
              wasCompressed: true,
            );
          }
        }
      }

      throw DocumentValidationException(
        'Image file size (${formatBytes(originalSizeBytes)}) exceeds the 5MB limit even after compression. Please select a smaller photo.',
      );
    } catch (e) {
      if (e is DocumentValidationException) rethrow;
      throw DocumentValidationException(
        'Failed to compress image: ${e.toString()}',
      );
    }
  }
}

