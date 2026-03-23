import 'dart:async';
import 'dart:convert';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../storage/secure_storage_service.dart';

class TokenRefreshService {
  static const String _refreshPath = 'authentication/refresh-token';

  // Mutex to prevent concurrent refresh attempts
  static Completer<Map<String, String>?>? _refreshCompleter;

  static Future<Map<String, String>?> refreshTokens() async {
    // If a refresh is already in progress, wait for it instead of starting another
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      if (kDebugMode) {
        print('🔄 Token refresh already in progress, waiting...');
      }
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<Map<String, String>?>();

    try {
      final result = await _doRefresh();
      _refreshCompleter!.complete(result);
      return result;
    } catch (e) {
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      // Reset mutex so future requests can retry a fresh refresh
      _refreshCompleter = null;
    }
  }

  static Future<Map<String, String>?> _doRefresh() async {
    try {
      final refreshToken = await SecureStorageService.readRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        if (kDebugMode) {
          print('❌ No refresh token found in storage');
        }
        return null;
      }

      if (kDebugMode) {
        print('🔄 Attempting to refresh tokens...');
      }
      final uri = Uri.parse('${ApiEndpoints.baseUrl}$_refreshPath');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      );

      if (kDebugMode) {
        print('🔄 Refresh token response: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final data = json['data'] as Map<String, dynamic>;

        final newAccessToken = (data['accessToken'] ?? '') as String;
        final newRefreshToken = (data['refreshToken'] ?? '') as String;

        if (newAccessToken.isNotEmpty) {
          await SecureStorageService.writeAccessToken(newAccessToken);
          if (kDebugMode) {
            print('✅ New access token saved');
          }
        }

        if (newRefreshToken.isNotEmpty) {
          await SecureStorageService.writeRefreshToken(newRefreshToken);
          if (kDebugMode) {
            print('✅ New refresh token saved');
          }
        }

        // Extract expiry from JWT exp claim (accurate, no clock drift issues)
        final expiryTime = _getJwtExpiry(newAccessToken) ??
            DateTime.now().add(const Duration(hours: 1));
        await SecureStorageService.writeTokenExpiry(expiryTime);
        if (kDebugMode) {
          print('✅ Token expiry updated: $expiryTime');
        }

        return {
          'accessToken': newAccessToken,
          'refreshToken': newRefreshToken,
        };
      } else {
        if (kDebugMode) {
          print('❌ Token refresh failed: ${response.statusCode}');
        }

        // Clear tokens on refresh failure
        await clearTokens();
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Token refresh error: $e');
      }
      await clearTokens();
      return null;
    }
  }

  /// Decode the `exp` claim from a JWT without verifying the signature.
  static DateTime? _getJwtExpiry(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      // Base64-decode the payload (part[1]), adding padding if needed
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final exp = map['exp'];
      if (exp is int) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hasValidToken() async {
    final accessToken = await SecureStorageService.readAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  static Future<void> clearTokens() async {
    await SecureStorageService.deleteAccessToken();
    await SecureStorageService.deleteRefreshToken();
    if (kDebugMode) {
      print('🗑️ Tokens cleared from secure storage');
    }
  }
}
