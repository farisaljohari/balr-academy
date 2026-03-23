import 'dart:io';

import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:balr_mobile_app/services/auth/token_refresh_service.dart';
import 'package:dio/dio.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:balr_mobile_app/services/storage/secure_storage_service.dart';
import 'package:balr_mobile_app/main.dart';
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/features/auth/screens/intro_screen.dart';

class HTTPInterceptor extends InterceptorsWrapper {
  List<String> headerExclusionList = [];

  List<String> headerExclusionListOfAddedParameters = [
    ApiEndpoints.login,
    ApiEndpoints.signUp,
    ApiEndpoints.sendOtp,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.reactivateAccount,
    ApiEndpoints.resetPassword,
  ];

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    if (kDebugMode) {
      print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
    }

    if (await validateResponse(response)) {
      super.onResponse(response, handler);
    } else {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
        ),
      );
    }
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      print('📤 REQUEST: ${options.method} ${options.uri}');
    }

    // Check if token is expiring soon (within 10 minutes) and refresh if needed
    final isExpiring = await SecureStorageService.isTokenExpiringSoon();
    if (isExpiring && !options.path.contains('refresh-token') && !options.path.contains('login')) {
      final newTokens = await TokenRefreshService.refreshTokens();
      if (kDebugMode && newTokens != null) {
        print('✅ Proactive token refresh successful');
      }
    }

    final token = await SecureStorageService.readAccessToken();
    if (checkHeaderExclusionListOfAddedParameters(options.path) &&
        token != null &&
        token.isNotEmpty) {
      options.headers.putIfAbsent(
        HttpHeaders.authorizationHeader,
        () => "Bearer $token",
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (kDebugMode) {
      print('❌ ERROR: ${err.type} ${err.requestOptions.uri} ${err.response?.statusCode}');
    }

    // Handle 401 Unauthorized - try to refresh token
    if (err.response?.statusCode == 401) {
      // Don't refresh if this is already a refresh token request
      if (err.requestOptions.path.contains('refresh-token') ||
          err.requestOptions.path.contains('login') ||
          err.requestOptions.path.contains('signup')) {
        await TokenRefreshService.clearTokens();
        super.onError(err, handler);
        return;
      }

      // Try to refresh the token
      final newTokens = await TokenRefreshService.refreshTokens();

      if (newTokens != null && newTokens['accessToken']!.isNotEmpty) {
        // Update the request with new token
        err.requestOptions.headers['Authorization'] =
            'Bearer ${newTokens['accessToken']}';

        // Retry the original request
        try {
          final response = await Dio().fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          return super.onError(err, handler);
        }
      } else {
        await TokenRefreshService.clearTokens();

        // Navigate to intro screen (logout)
        if (navigatorKey.currentState != null) {
          navigatorKey.currentState!.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const IntroScreen()),
            (route) => false,
          );
        }
      }
    }

    super.onError(err, handler);
  }

  /// Validates the response and returns true if it is successful (status code 2xx).
  Future<bool> validateResponse(Response response) async {
    if (response.statusCode != null) {
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  checkHeaderExclusionListOfAddedParameters(String path) {
    bool shouldAddHeader = true;

    for (var urlConstant in headerExclusionListOfAddedParameters) {
      if (path.contains(urlConstant)) {
        shouldAddHeader = false;
      }
    }
    return shouldAddHeader;
  }
}
