import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_service.dart';
import 'better_auth_cookie_interceptor.dart';
import 'cookie_sync_service.dart';

/// Shared cookie jar for storing session cookies
/// This is used by both Better Auth interceptor and Dio
final cookieJarProvider = Provider<CookieJar>((ref) {
  return CookieJar();
});

/// Provider for Dio instance with cookie management
/// Cookies are shared with Better Auth SDK via the cookie jar
final dioProvider = Provider<Dio>((ref) {
  final cookieJar = ref.watch(cookieJarProvider);
  
  final dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.21.134:3000',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  // Add Better Auth cookie interceptor to share cookies
  dio.interceptors.add(BetterAuthCookieInterceptor(cookieJar));

  // Add logging interceptor for debugging
  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
    requestHeader: true,
    logPrint: (obj) => print("Dio Log: $obj"),
  ));

  return dio;
});

/// Provider for API service
final apiServiceProvider = Provider<ApiService>((ref) { 
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

/// Provider for cookie sync service
final cookieSyncServiceProvider = Provider<CookieSyncService>((ref) {
  final cookieJar = ref.watch(cookieJarProvider);
  final dio = ref.watch(dioProvider);
  return CookieSyncService(
    cookieJar: cookieJar,
    dio: dio,
    baseUrl: 'http://192.168.21.134:3000',
  );
});