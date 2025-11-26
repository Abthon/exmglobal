import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for securely storing sensitive data like session tokens
class SecureStorageService {
  final FlutterSecureStorage _storage;
  
  static const String _sessionTokenKey = 'better_auth_session_token';
  static const String _sessionDataKey = 'better_auth_session_data';

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Save the session token
  Future<void> saveSessionToken(String token) async {
    await _storage.write(key: _sessionTokenKey, value: token);
  }

  /// Get the session token
  Future<String?> getSessionToken() async {
    return await _storage.read(key: _sessionTokenKey);
  }

  /// Delete the session token
  Future<void> deleteSessionToken() async {
    await _storage.delete(key: _sessionTokenKey);
  }

  /// Save the session data cookie (better-auth.session_data=...)
  Future<void> saveSessionData(String sessionCookie) async {
    await _storage.write(key: _sessionDataKey, value: sessionCookie);
  }

  /// Get the session data cookie
  Future<String?> getSessionData() async {
    return await _storage.read(key: _sessionDataKey);
  }

  /// Delete the session data cookie
  Future<void> deleteSessionData() async {
    await _storage.delete(key: _sessionDataKey);
  }

  /// Clear all stored data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
