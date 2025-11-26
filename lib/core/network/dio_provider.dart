import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_service.dart';

/// Provider for Dio instance
/// NOTE: For authenticated requests, use BetterAuth client instead to ensure session cookies are included
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.1.6:3000',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  // Add logging interceptor for debugging
  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
    logPrint: (obj) => print("Dio Log: $obj"),
  ));

  return dio;
});

/// Provider for API service
final apiServiceProvider = Provider<ApiService>((ref) { 
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});