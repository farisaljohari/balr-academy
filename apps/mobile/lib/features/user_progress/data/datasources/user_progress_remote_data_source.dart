import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import '../models/user_progress_model.dart';

abstract class UserProgressRemoteDataSource {
  Future<UserProgressModel> getUserProgress();
  Future<Map<String, dynamic>> completeDrillSession(Map<String, dynamic> sessionData);
  Future<List<Map<String, dynamic>>> getDrillHistory(int limit);
}

class UserProgressRemoteDataSourceImpl implements UserProgressRemoteDataSource {
  final HTTPService httpService;

  UserProgressRemoteDataSourceImpl({required this.httpService});

  @override
  Future<UserProgressModel> getUserProgress() async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getUserProgress,
        expectedResponseModel: (data) => data,
      );

      // API returns {statusCode: 200, data: {...}, message: "..."}
      // Extract the actual data from the response
      final responseMap = response as Map<String, dynamic>;
      final progressData = responseMap['data'] as Map<String, dynamic>;

      return UserProgressModel.fromJson(progressData);
    } catch (e) {
      throw Exception('Failed to fetch user progress: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> completeDrillSession(Map<String, dynamic> sessionData) async {
    try {
      final response = await httpService.post(
        path: ApiEndpoints.completeDrillSession,
        body: sessionData,
        expectedResponseModel: (data) => data,
      );

      // API returns {statusCode: 201, data: {session: {...}, progress: {...}}}
      final responseMap = response as Map<String, dynamic>;
      return responseMap['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to submit drill session: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getDrillHistory(int limit) async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getDrillHistory(limit),
        expectedResponseModel: (data) => data,
      );

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Failed to fetch drill history: $e');
    }
  }
}
