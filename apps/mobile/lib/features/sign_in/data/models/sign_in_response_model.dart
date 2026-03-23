
import 'package:flutter/foundation.dart';

import '../../domain/entities/sign_in_result.dart';

class SignInResponseModel extends SignInResult {
  const SignInResponseModel({
    required super.token,
    super.refreshToken,
    super.user,
  });

  factory SignInResponseModel.fromJson(Map<String, dynamic> json) {
    // Handle NestJS response format: {statusCode: 201, data: {accessToken, refreshToken, user}}
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final token = (data['token'] ?? data['accessToken'] ?? '') as String;
    final refresh = data['refreshToken'] as String?;
    final user = data['user'] is Map<String, dynamic> ? data['user'] as Map<String, dynamic> : null;

    if (kDebugMode) {
      print('🔓 Parsing Response Data:');
      print('🔓 Token length: ${token.length}');
      print('🔓 Has Refresh Token: ${refresh != null}');
      print('🔓 Has User Data: ${user != null}');
    }

    return SignInResponseModel(
      token: token,
      refreshToken: refresh,
      user: user,
    );
  }
}
