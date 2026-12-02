import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Exception thrown when service photo validation or compression fails.
class PhotoValidationException implements Exception {
  final String message;
  const PhotoValidationException(this.message);

  @override
  String toString() => message;
}

/// Represents the result of validating and processing a service photo.
class ProcessedPhotoFile {
  final File file;
  final String originalPath;
  final int originalSizeBytes;
  final int finalSizeBytes;
  final String extension;
  final bool wasCompressed;

  const ProcessedPhotoFile({
    required this.file,
    required this.originalPath,
    required this.originalSizeBytes,
    required this.finalSizeBytes,
    required this.extension,
    this.wasCompressed = false,
  });
}

/// Helper service for validating and compressing service photos (storefront & work photos).
class ServicePhotoHelper {
  ServicePhotoHelper._();

  /// 5 MB limit in bytes for service photos.
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  /// Compression threshold: files larger than 1.2 MB will be automatically compressed.
  static const int compressionThresholdBytes = 1200 * 1024;

  /// Supported image extensions for service photos.
  static const Set<String> supportedImageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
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

  /// Validates a raw image file against extension and size limits,
  /// and compresses it if above the compression threshold or limit.
  static Future<ProcessedPhotoFile> validateAndProcessPhoto(
    File rawFile, {
    String? originalFilename,
  }) async {
    if (!await rawFile.exists()) {
      debugPrint('[ServicePhotos][Error] Selected file does not exist: ${rawFile.path}');
      throw const PhotoValidationException('Selected image file does not exist or was removed.');
    }

    final filename = originalFilename ?? rawFile.path.split(RegExp(r'[/\\]')).last;
    final ext = filename.contains('.') ? filename.split('.').last.toLowerCase().trim() : '';

    if (!supportedImageExtensions.contains(ext)) {
      debugPrint('[ServicePhotos][Error] Unsupported file format: .$ext (Allowed: ${supportedImageExtensions.join(', ')})');
      throw PhotoValidationException(
        'Unsupported image format (.$ext). Please select a JPG, PNG, or WEBP image.',
      );
    }

    final int rawSizeBytes = await rawFile.length();
    debugPrint('[ServicePhotos] Selected photo: $filename (${formatBytes(rawSizeBytes)})');

    // If file is already smaller than threshold, return without recompressing
    if (rawSizeBytes <= compressionThresholdBytes && (ext == 'jpg' || ext == 'jpeg')) {
      debugPrint('[ServicePhotos] Image is already optimized (${formatBytes(rawSizeBytes)}). Skipping recompression.');
      return ProcessedPhotoFile(
        file: rawFile,
        originalPath: rawFile.path,
        originalSizeBytes: rawSizeBytes,
        finalSizeBytes: rawSizeBytes,
        extension: ext,
        wasCompressed: false,
      );
    }

    // Attempt compression
    File targetFile = rawFile;
    int finalSizeBytes = rawSizeBytes;
    bool wasCompressed = false;

    try {
      final compressed = await _compressImageFile(
        rawFile,
        quality: 80,
        minWidth: 1920,
        minHeight: 1080,
      );

      if (compressed != null && await compressed.exists()) {
        final compressedSize = await compressed.length();
        if (compressedSize > 0 && compressedSize < rawSizeBytes) {
          targetFile = compressed;
          finalSizeBytes = compressedSize;
          wasCompressed = true;
          debugPrint(
            '[ServicePhotos] Successfully compressed photo from ${formatBytes(rawSizeBytes)} -> ${formatBytes(finalSizeBytes)}',
          );
        } else {
          debugPrint(
            '[ServicePhotos] Compressed size (${formatBytes(compressedSize)}) not smaller than original (${formatBytes(rawSizeBytes)}). Retaining original.',
          );
        }
      }
    } catch (e) {
      debugPrint('[ServicePhotos] Compression exception, falling back to original: $e');
    }

    // Secondary compression pass if still over 5 MB
    if (finalSizeBytes > maxFileSizeBytes) {
      debugPrint('[ServicePhotos] Photo still exceeds 5 MB (${formatBytes(finalSizeBytes)}). Running secondary aggressive compression...');
      try {
        final secondary = await _compressImageFile(
          targetFile,
          quality: 60,
          minWidth: 1280,
          minHeight: 720,
        );
        if (secondary != null && await secondary.exists()) {
          final secSize = await secondary.length();
          if (secSize > 0 && secSize < finalSizeBytes) {
            targetFile = secondary;
            finalSizeBytes = secSize;
            wasCompressed = true;
            debugPrint(
              '[ServicePhotos] Secondary compression reduced size to ${formatBytes(finalSizeBytes)}',
            );
          }
        }
      } catch (e) {
        debugPrint('[ServicePhotos] Secondary compression failed: $e');
      }
    }

    // Final size verification
    if (finalSizeBytes > maxFileSizeBytes) {
      debugPrint(
        '[ServicePhotos][Error] Photo exceeds 5 MB limit even after compression (${formatBytes(finalSizeBytes)})',
      );
      throw PhotoValidationException(
        'Photo exceeds the maximum allowed size of 5 MB (${formatBytes(finalSizeBytes)}). Please select a smaller image.',
      );
    }

    return ProcessedPhotoFile(
      file: targetFile,
      originalPath: rawFile.path,
      originalSizeBytes: rawSizeBytes,
      finalSizeBytes: finalSizeBytes,
      extension: ext,
      wasCompressed: wasCompressed,
    );
  }

  /// Internal image compression helper using FlutterImageCompress.
  static Future<File?> _compressImageFile(
    File sourceFile, {
    required int quality,
    required int minWidth,
    required int minHeight,
  }) async {
    final tempDir = Directory.systemTemp;
    final targetPath =
        '${tempDir.path}/photo_comp_${DateTime.now().millisecondsSinceEpoch}_${sourceFile.path.split(RegExp(r"[/\\]")).last}';

    // Ensure target ends with .jpg for uniform format
    final normalizedPath = targetPath.endsWith('.jpg') || targetPath.endsWith('.jpeg')
        ? targetPath
        : '$targetPath.jpg';

    final XFile? result = await FlutterImageCompress.compressAndGetFile(
      sourceFile.absolute.path,
      normalizedPath,
      quality: quality,
      minWidth: minWidth,
      minHeight: minHeight,
      format: CompressFormat.jpeg,
      keepExif: false,
    );

    if (result == null) return null;
    return File(result.path);
  }
}

