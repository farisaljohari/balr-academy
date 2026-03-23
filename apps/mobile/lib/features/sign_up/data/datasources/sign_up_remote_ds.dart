import 'dart:async';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:balr_mobile_app/services/locator.dart';
import 'package:dio/dio.dart';
import 'package:balr_mobile_app/services/api/api_exception.dart';

import '../../domain/entities/signup_data.dart';

class SignUpRemoteDataSource {
  final Dio _client;

  SignUpRemoteDataSource({Dio? client})
    : _client = client ?? serviceLocator.get<Dio>();

  Future<void> sendOtp(String email) async {
    try {
      final resp = await _client.post(
        ApiEndpoints.sendOtp,
        data: {"email": email, "type": "VERIFICATION"},
        options: Options(contentType: Headers.jsonContentType),
      );

      // Accept 200/201 as success; otherwise treat as failure
      if (resp.statusCode != 200 && resp.statusCode != 201) {
        throw APIException('Failed to send OTP');
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Network error';
      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      } else if (e.message != null) {
        message = e.message!;
      }
      throw APIException(message);
    }
  }

  Future<bool> verifyOtp(String email, String code) async {
    try {
      final resp = await _client.post(
        ApiEndpoints.verifyOtp,
        data: {"email": email, "type": 'VERIFICATION', "otpCode": code},
        options: Options(contentType: Headers.jsonContentType),
      );
      return resp.statusCode == 200 || resp.statusCode == 201;
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Verification failed. Please try again.';
      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      } else if (e.message != null) {
        message = e.message!;
      }
      throw APIException(message);
    }
  }

  Future createAccount(SignupData data) async {
    try {
      final resp = await _client.post(
        ApiEndpoints.signUp,
        data: data.toJson(),
        options: Options(contentType: Headers.jsonContentType),
      );

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final body =
            resp.data is Map<String, dynamic>
                ? resp.data as Map<String, dynamic>
                : <String, dynamic>{};
        final payload =
            (body['data'] is Map<String, dynamic>)
                ? body['data'] as Map<String, dynamic>
                : body;
        return payload;
      }

      throw APIException('Failed to create account');
    } on DioException catch (e) {
      final data = e.response?.data;
      String message = 'Failed to create account. Please try again.';
      if (data is Map && data['message'] is String) {
        message = data['message'] as String;
      } else if (e.message != null) {
        message = e.message!;
      }
      throw APIException(message);
    }
  }
}
