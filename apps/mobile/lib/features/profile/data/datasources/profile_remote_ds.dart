import 'dart:io';

import 'package:balr_mobile_app/features/profile/data/models/profile_model.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:balr_mobile_app/services/locator.dart';
import 'package:dio/dio.dart';

class ProfileRemoteDataSource {
  final HTTPService _httpService = HTTPService();

  Future<ProfileModel> getProfile() async {
    return _httpService.get<ProfileModel>(
      path: ApiEndpoints.getProfile,
      expectedResponseModel: (data) {
        return ProfileModel.fromJson(data['data']);
      },
    );
  }

  Future<ProfileModel> updateProfile(Map<String, dynamic> fields) async {
    return _httpService.patch<ProfileModel>(
      path: ApiEndpoints.updateProfile,
      body: fields,
      expectedResponseModel: (data) {
        return ProfileModel.fromJson(data['data']);
      },
    );
  }

  Future<String> uploadProfilePicture(File imageFile) async {
    final dio = serviceLocator.get<Dio>();
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
    });

    final response = await dio.post(
      ApiEndpoints.uploadProfilePicture,
      data: formData,
    );

    return response.data['data']['profilePicture'] as String;
  }

  Future<void> removeProfilePicture() async {
    await _httpService.delete(
      path: ApiEndpoints.removeProfilePicture,
      expectedResponseModel: (data) => data,
    );
  }

  Future<void> sendDeleteAccountOtp(String password) async {
    await _httpService.post(
      path: ApiEndpoints.deleteAccountSendOtp,
      body: {'password': password},
      expectedResponseModel: (data) => data,
    );
  }

  Future<void> deleteAccount(String password, String otpCode) async {
    await _httpService.post(
      path: ApiEndpoints.deleteAccount,
      body: {'password': password, 'otpCode': otpCode},
      expectedResponseModel: (data) => data,
    );
  }

  Future<Map<String, dynamic>> submitRating({
    required int rating,
    String? review,
  }) async {
    return _httpService.post<Map<String, dynamic>>(
      path: ApiEndpoints.submitRating,
      body: {
        'rating': rating,
        if (review != null && review.isNotEmpty) 'review': review,
        'platform': Platform.isIOS ? 'iOS' : 'Android',
      },
      expectedResponseModel: (data) => data['data'] as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>?> getUserRating() async {
    return _httpService.get<Map<String, dynamic>?>(
      path: ApiEndpoints.getUserRating,
      expectedResponseModel: (data) => data['data'] as Map<String, dynamic>?,
    );
  }
}
