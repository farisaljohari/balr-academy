import 'dart:convert';
import 'package:balr_mobile_app/features/sign_in/data/models/sign_in_response_model.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/sign_in_request_model.dart';

abstract class AuthRemoteDataSource {
  Future<SignInResponseModel> signIn(SignInRequestModel model);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({http.Client? client})
    : _client = client ?? http.Client();

  static const String _loginPath = 'authentication/user/login';

  final http.Client _client;

  @override
  Future<SignInResponseModel> signIn(SignInRequestModel model) async {
    try {
      final uri = Uri.parse('${ApiEndpoints.baseUrl}$_loginPath');

      if (kDebugMode) {
        print('📤 SIGNIN REQUEST: POST $uri');
      }

      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(model.toJson()),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw AuthRemoteException('Request timed out. Please check your connection.');
            },
          );

      if (kDebugMode) {
        print('✅ SIGNIN RESPONSE: ${response.statusCode}');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return SignInResponseModel.fromJson(json);
      } else {
        String msg = 'Login failed';
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          msg = (json['message'] ?? json['error'] ?? 'Login failed') as String;
        } catch (_) {}
        throw AuthRemoteException(msg, statusCode: response.statusCode);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SIGNIN ERROR: ${e.runtimeType}');
      }
      rethrow;
    }
  }
}

class AuthRemoteException implements Exception {
  final String message;
  final int? statusCode;

  AuthRemoteException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
