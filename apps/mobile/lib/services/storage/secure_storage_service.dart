import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageKeys {
  static const String loginAccessTokenKey = 'Token.loginAccessTokenKey';
  static const String refreshTokenKey = 'Token.refreshTokenKey';
  static const String tokenExpiryKey = 'Token.expiryTimeKey';
}

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Access token
  static Future<void> writeAccessToken(String token) {
    return _storage.write(key: StorageKeys.loginAccessTokenKey, value: token);
  }

  static Future<String?> readAccessToken() {
    return _storage.read(key: StorageKeys.loginAccessTokenKey);
  }

  static Future<void> deleteAccessToken() {
    return _storage.delete(key: StorageKeys.loginAccessTokenKey);
  }

  // Refresh token
  static Future<void> writeRefreshToken(String token) {
    return _storage.write(key: StorageKeys.refreshTokenKey, value: token);
  }

  static Future<String?> readRefreshToken() {
    return _storage.read(key: StorageKeys.refreshTokenKey);
  }

  static Future<void> deleteRefreshToken() {
    return _storage.delete(key: StorageKeys.refreshTokenKey);
  }

  // Token expiry time
  static Future<void> writeTokenExpiry(DateTime expiryTime) {
    return _storage.write(
      key: StorageKeys.tokenExpiryKey,
      value: expiryTime.toIso8601String(),
    );
  }

  static Future<DateTime?> readTokenExpiry() async {
    final expiryString = await _storage.read(key: StorageKeys.tokenExpiryKey);
    if (expiryString == null) return null;
    try {
      return DateTime.parse(expiryString);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error parsing token expiry: $e');
      }
      return null;
    }
  }

  static Future<void> deleteTokenExpiry() {
    return _storage.delete(key: StorageKeys.tokenExpiryKey);
  }

  // Check if token is expired or will expire soon (within 10 minutes)
  static Future<bool> isTokenExpiringSoon() async {
    final expiry = await readTokenExpiry();
    if (expiry == null) return true; // No expiry means expired

    final now = DateTime.now();
    final threshold = now.add(const Duration(minutes: 10));

    return expiry.isBefore(threshold);
  }

  // Clear all tokens (logout)
  static Future<void> clearAll() async {
    await deleteAccessToken();
    await deleteRefreshToken();
    await deleteTokenExpiry();
    if (kDebugMode) {
      print('🗑️ All tokens cleared from secure storage');
    }
  }
}
