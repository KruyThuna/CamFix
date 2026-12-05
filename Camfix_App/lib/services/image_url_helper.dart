import 'api_config.dart';

/// Reusable helper to build full URLs for uploaded assets.
/// Combines relative server paths like `/uploads/posts/abc123.jpg`
/// with the active backend base URL, safely handling full URLs, local dev,
/// emulator, and production HTTPS endpoints.
class ImageUrlHelper {
  ImageUrlHelper._();

  /// Resolves an image path into a fully qualified URL.
  /// If [url] is already absolute (starts with `http://` or `https://`),
  /// it is returned as is.
  static String buildUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return '';
    }
    final trimmed = url.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    String base = ApiConfig.baseUrl.trim();
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }

    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$base$path';
  }
}
