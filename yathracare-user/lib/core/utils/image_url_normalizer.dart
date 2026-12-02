import 'package:yathra_care/core/network/api_constants.dart';

/// Normalizes raw server/network image paths into fully-qualified network URLs.
///
/// Rules:
/// 1. Null, empty, whitespace-only, 'null', or 'undefined' -> returns `null`.
/// 2. Absolute HTTP/HTTPS URLs -> returned as-is.
/// 3. Protocol-relative URLs starting with '//' -> prepends 'https:'.
/// 4. Local Flutter bundle assets (e.g. starting with 'assets/') -> returned as-is.
/// 5. Server-relative paths:
///    - If starting with '/storage/' or 'storage/' -> resolves against server host without double storage:
///      e.g. '/storage/photos/1.jpg' -> 'https://relaxplzz.com/yatracare/storage/photos/1.jpg'
///    - If starting with '/superadmin_assets/' or 'superadmin_assets/' -> resolves against server host:
///      e.g. 'superadmin_assets/img/logo.png' -> 'https://relaxplzz.com/yatracare/superadmin_assets/img/logo.png'
///    - If starting with other leading slash (e.g. '/uploads/abc.png') -> 'https://relaxplzz.com/yatracare/uploads/abc.png'
///    - If relative path without leading slash (e.g. 'provider_photos/work/abc.jpg' or 'vehicles/car.jpg') ->
///      resolves to Laravel public storage: 'https://relaxplzz.com/yatracare/storage/$cleanPath'
String? normalizeImageUrl(String? rawUrl) {
  if (rawUrl == null) return null;
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty ||
      trimmed.toLowerCase() == 'null' ||
      trimmed.toLowerCase() == 'undefined') {
    return null;
  }

  // Already a full absolute network URL
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }

  // Protocol-relative URL
  if (trimmed.startsWith('//')) {
    return 'https:$trimmed';
  }

  // Local Flutter bundle asset path (do not prepend server host)
  if (trimmed.startsWith('assets/')) {
    return trimmed;
  }

  // Derive the server base host from ApiConstants.baseUrl (strip /api and trailing slashes)
  final serverBase = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/?$'), '');

  // Handle paths already containing storage
  if (trimmed.startsWith('/storage/')) {
    return '$serverBase$trimmed';
  }
  if (trimmed.startsWith('storage/')) {
    return '$serverBase/$trimmed';
  }

  // Handle other known public directories on the server
  if (trimmed.startsWith('/superadmin_assets/') || trimmed.startsWith('/assets/')) {
    return '$serverBase$trimmed';
  }
  if (trimmed.startsWith('superadmin_assets/') || trimmed.startsWith('assets/')) {
    return '$serverBase/$trimmed';
  }

  // If path starts with a slash, resolve directly against server base
  if (trimmed.startsWith('/')) {
    return '$serverBase$trimmed';
  }

  // Otherwise, default to public storage in Laravel
  return '$serverBase/storage/$trimmed';
}

/// Helper class for normalizing image URLs in model factories
class ImageUrlNormalizer {
  static String normalize(String? url) => normalizeImageUrl(url) ?? '';
}
