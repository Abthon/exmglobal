class AppConstants {
  // API Base URL
  static const String apiBaseUrl = 'http://192.168.21.134:3000';
  
  // CDN URL for images/assets
  static const String cdnBaseUrl = 'https://teat-pull.b-cdn.net/';
  
  // Helper to get full CDN URL
  static String getCdnUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    // If path already starts with http, return as is
    if (path.startsWith('http')) return path;
    // Otherwise prepend CDN base URL
    return '$cdnBaseUrl$path';
  }
}
