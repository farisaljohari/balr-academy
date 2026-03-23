import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/entities/sign_in_request.dart';
import '../../domain/entities/sign_in_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/sign_in_request_model.dart';
import '../../../../services/storage/secure_storage_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;

  AuthRepositoryImpl({required this.remote});

  @override
  Future<SignInResult> signIn(SignInRequest request) async {
    final model = SignInRequestModel.fromEntity(request);
    final resp = await remote.signIn(model);

    // Store tokens securely
    if (resp.token.isNotEmpty) {
      await SecureStorageService.writeAccessToken(resp.token);
      if (kDebugMode) {
        print('✅ Access token saved to secure storage');
      }
    }

    if (resp.refreshToken != null && resp.refreshToken!.isNotEmpty) {
      await SecureStorageService.writeRefreshToken(resp.refreshToken!);
      if (kDebugMode) {
        print('✅ Refresh token saved to secure storage');
      }
    }

    // Extract expiry from JWT exp claim (accurate, no clock drift issues)
    final expiryTime = _getJwtExpiry(resp.token) ??
        DateTime.now().add(const Duration(hours: 1));
    await SecureStorageService.writeTokenExpiry(expiryTime);
    if (kDebugMode) {
      print('✅ Token expiry time saved');
    }

    return resp;
  }

  DateTime? _getJwtExpiry(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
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
}
