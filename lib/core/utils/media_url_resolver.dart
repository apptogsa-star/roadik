import 'package:roadik/core/constants/end_points.dart';

/// Resolves relative media paths returned by the Roadik API into absolute URLs
/// while preserving already-qualified HTTP(S) URLs and local `assets/` paths.
class MediaUrlResolver {
  const MediaUrlResolver._();

  static final String origin = _deriveOrigin(AppEndPoints.baseUrl);

  static String _deriveOrigin(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.scheme.isEmpty || uri.host.isEmpty) {
      return 'https://www.goroadik.com';
    }
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$port';
  }

  /// Normalizes [rawUrl] for safe loading by `Image.network` or `Image.asset`.
  ///
  /// - `null` or empty -> `null`
  /// - `assets/...` -> returned unchanged for `Image.asset`
  /// - `http://...` / `https://...` -> returned unchanged (after duplicate-scheme cleanup)
  /// - `//...` -> prefixed with `https:`
  /// - `/storage/...` -> prefixed with [origin] (`https://www.goroadik.com`)
  /// - `storage/...` -> prefixed with `[origin]/`
  /// - `/user/...` -> prefixed with `[origin]/storage`
  /// - `user/...` -> prefixed with `[origin]/storage/`
  /// - Other root-relative `/...` paths -> prefixed with [origin]
  static String? resolve(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    var cleaned = trimmed;
    if (cleaned.startsWith('https:https://')) {
      cleaned = cleaned.substring('https:'.length);
    } else if (cleaned.startsWith('http:http://')) {
      cleaned = cleaned.substring('http:'.length);
    }

    if (cleaned.startsWith('assets/')) {
      return cleaned;
    }

    if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
      return cleaned;
    }

    if (cleaned.startsWith('//')) {
      return 'https:$cleaned';
    }

    if (cleaned.startsWith('/storage/')) {
      return '$origin$cleaned';
    }

    if (cleaned.startsWith('storage/')) {
      return '$origin/$cleaned';
    }

    if (cleaned.startsWith('/user/')) {
      return '$origin/storage$cleaned';
    }

    if (cleaned.startsWith('user/')) {
      return '$origin/storage/$cleaned';
    }

    if (cleaned.startsWith('/')) {
      return '$origin$cleaned';
    }

    return cleaned;
  }

  static bool isRemoteUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  static bool isLocalAsset(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('assets/');
  }

  /// Returns true when [url] is a Google-hosted profile picture URL
  /// (e.g. `https://lh3.googleusercontent.com/...`).
  static bool isGoogleAvatarUrl(String? url) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return false;
    }
    final host = uri.host.toLowerCase();
    return host == 'googleusercontent.com' ||
        host.endsWith('.googleusercontent.com') ||
        host == 'ggpht.com' ||
        host.endsWith('.ggpht.com');
  }
}
