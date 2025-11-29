import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';

/// Interceptor to share cookies between Better Auth SDK and Dio
/// This ensures that session cookies from Better Auth are available to Dio requests
class BetterAuthCookieInterceptor extends Interceptor {
  final CookieJar cookieJar;
  
  BetterAuthCookieInterceptor(this.cookieJar);
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Get cookies from the cookie jar for this request
    final uri = options.uri;
    final cookies = await cookieJar.loadForRequest(uri);
    
    if (cookies.isNotEmpty) {
      // Add cookies to the request
      final cookieHeader = cookies.map((c) => '${c.name}=${c.value}').join('; ');
      options.headers['Cookie'] = cookieHeader;
      print('BetterAuthCookieInterceptor: Adding cookies to request: $cookieHeader');
    } else {
      print('BetterAuthCookieInterceptor: No cookies found for ${uri.host}');
    }
    
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Save any Set-Cookie headers to the cookie jar
    final setCookieHeaders = response.headers['set-cookie'];
    
    if (setCookieHeaders != null && setCookieHeaders.isNotEmpty) {
      final uri = response.requestOptions.uri;
      final cookies = setCookieHeaders.map((str) => Cookie.fromSetCookieValue(str)).toList();
      await cookieJar.saveFromResponse(uri, cookies);
      print('BetterAuthCookieInterceptor: Saved ${cookies.length} cookies from response');
    }
    
    handler.next(response);
  }
}
