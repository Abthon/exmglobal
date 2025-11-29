import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

/// Service to manually sync cookies between Better Auth SDK and Dio
/// Since Better Auth SDK uses its own HTTP client, we need to manually
/// extract and inject cookies for Dio to use
class CookieSyncService {
  final CookieJar cookieJar;
  final Dio dio;
  final String baseUrl;

  CookieSyncService({
    required this.cookieJar,
    required this.dio,
    required this.baseUrl,
  });

  /// After successful login with Better Auth, call this to sync cookies
  /// Gets the session from Better Auth client and manually creates cookies for Dio
  Future<void> syncSessionCookies(dynamic client) async {
    try {
      print('CookieSyncService: Syncing session cookies from Better Auth client...');
      
      // Get session from Better Auth client (which has the cookies internally)
      final sessionResult = await client.getSession();
      
      if (sessionResult.data?.session != null) {
        final session = sessionResult.data!.session!;
        print('CookieSyncService: Got session from Better Auth');
        print('CookieSyncService: Session token: ${session.token}');
        print('CookieSyncService: Session expiresAt: ${session.expiresAt}');
        
        // Manually create a session cookie and save it to Dio's cookie jar
        final uri = Uri.parse(baseUrl);
        
        print('CookieSyncService: Saving cookie for URI: $uri');
        print('CookieSyncService: URI host: ${uri.host}, port: ${uri.port}');
        
        // Better Auth uses 'better-auth.session_token' by default
        // In secure mode (HTTPS), it uses '__secure-better-auth.session_token'
        // Since we're using HTTP, use the non-secure version
        final sessionCookie = Cookie('better-auth.session_token', session.token)
          ..path = '/'
          ..httpOnly = true
          ..expires = session.expiresAt;
        // Don't set domain - let it default to the request's host
        
        print('CookieSyncService: Creating cookie: better-auth.session_token=${session.token.substring(0, 20)}...');
        
        await cookieJar.saveFromResponse(uri, [sessionCookie]);
        
        print('CookieSyncService: Session cookie saved to Dio cookie jar');
        
        // Verify cookies were saved
        final savedCookies = await cookieJar.loadForRequest(uri);
        print('CookieSyncService: Stored ${savedCookies.length} cookies for $uri:');
        for (final cookie in savedCookies) {
          print('  - ${cookie.name}=${cookie.value.substring(0, 20)}... (expires: ${cookie.expires})');
        }
      } else {
        print('CookieSyncService: No session data from Better Auth client');
      }
    } catch (e) {
      print('CookieSyncService: Error syncing cookies: $e');
      // Don't throw - this is a best-effort sync
    }
  }

  /// Clear all cookies (for logout)
  Future<void> clearCookies() async {
    try {
      final uri = Uri.parse(baseUrl);
      await cookieJar.delete(uri);
      print('CookieSyncService: Cookies cleared');
    } catch (e) {
      print('CookieSyncService: Error clearing cookies: $e');
    }
  }
}
