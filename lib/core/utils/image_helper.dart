
class ImageHelper {
  static const String _storageBaseUrl = "https://drralbayan.com/";
  static const String _fallbackImageUrl = "https://drralbayan.com/favicon.ico";

  /// Sanitizes a URL by removing any duplicate scheme prefix like "https:https://"
  static String sanitizeUrl(String url) {
    // Fix double scheme: "https:https://" → "https://"
    if (url.startsWith('https:https://')) {
      return url.substring('https:'.length);
    }
    if (url.startsWith('http:http://')) {
      return url.substring('http:'.length);
    }
    return url;
  }

  static String checkImage(String? path) {
    if (path == null || path.isEmpty) {
      return _fallbackImageUrl;
    }
    // Sanitize first to fix any duplicate scheme
    final sanitized = sanitizeUrl(path);
    if (sanitized.startsWith("http")) {
      return sanitized;
    }
    // Remove leading slash if present to avoid double slashes
    final cleanPath = sanitized.startsWith('/') ? sanitized.substring(1) : sanitized;
    return "$_storageBaseUrl$cleanPath";
  }
}
