import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// CDN utility class for handling video URLs
class CdnHelper {
  /// Get the CDN base URL from environment variables
  static String get cdnBaseUrl =>
      dotenv.env['CDN_BASE_URL'] ?? 'https://your-distribution.cloudfront.net';

  /// Gets the full CDN URL for a video
  /// If the videoUrl already contains http/https, returns it as-is
  /// Otherwise, prepends the CDN base URL
  static String getVideoUrl(String? videoUrl) {
    if (videoUrl == null || videoUrl.isEmpty) {
      return '';
    }

    // If URL already contains protocol, return as-is
    if (videoUrl.startsWith('http://') || videoUrl.startsWith('https://')) {
      return videoUrl;
    }

    // Remove leading slash if present to avoid double slashes
    final cleanPath = videoUrl.startsWith('/') ? videoUrl.substring(1) : videoUrl;

    // Prepend CDN base URL
    return '$cdnBaseUrl/$cleanPath';
  }

  /// Checks if a URL is a full URL (contains protocol)
  static bool isFullUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  /// Log CDN configuration (debug only)
  static void logConfig() {
    debugPrint('CDN Base URL: $cdnBaseUrl');
  }
}
