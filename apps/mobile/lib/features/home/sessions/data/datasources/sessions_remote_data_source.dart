import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import '../models/session_plan_model.dart';

abstract class SessionsRemoteDataSource {
  Future<List<SessionPlanModel>> getSessionPlans();
  Future<SessionPlanModel> getSessionPlan(String sessionId);
  Future<Map<String, dynamic>> updateSessionProgress(String sessionId, String drillId);
}

class SessionsRemoteDataSourceImpl implements SessionsRemoteDataSource {
  final HTTPService httpService;

  SessionsRemoteDataSourceImpl({required this.httpService});

  @override
  Future<List<SessionPlanModel>> getSessionPlans() async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getSessionPlans,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final plansData = responseMap['data'] as List;
      return plansData
          .map((plan) => SessionPlanModel.fromJson(plan as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch session plans: $e');
    }
  }

  @override
  Future<SessionPlanModel> getSessionPlan(String sessionId) async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getSessionPlan(sessionId),
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'] as Map<String, dynamic>;
      return SessionPlanModel.fromJson(planData);
    } catch (e) {
      throw Exception('Failed to fetch session plan: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> updateSessionProgress(String sessionId, String drillId) async {
    try {
      final response = await httpService.post(
        path: ApiEndpoints.updateSessionProgress(sessionId),
        body: {'drillId': drillId},
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      return responseMap['data'] as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to update session progress: $e');
    }
  }
}

