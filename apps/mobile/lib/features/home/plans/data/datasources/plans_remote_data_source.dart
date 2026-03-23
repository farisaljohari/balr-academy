import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:dio/dio.dart';
import '../models/training_plan_model.dart';
import '../models/training_plan_day_model.dart';
import '../models/plan_event_model.dart';
import '../models/plan_summary_model.dart';

abstract class PlansRemoteDataSource {
  Future<TrainingPlanModel?> getActivePlan();
  Future<TrainingPlanModel> getTrainingPlan(String planId);
  Future<TrainingPlanModel> createTrainingPlan(Map<String, dynamic> body);
  Future<void> deleteTrainingPlan(String planId);
  Future<TrainingPlanDayModel> markDayComplete(String planId, String dayId);
  Future<PlanEventModel> addEvent(Map<String, dynamic> body);
  Future<void> deleteEvent(String eventId);
  Future<TrainingPlanDayModel> updatePlanDayDrillProgress(String planId, String dayId, String drillId);
  Future<TrainingPlanModel?> getLastCompletedPlan();
  Future<PlanSummaryModel> getPlanSummary(String planId);
  Future<void> finalizePlan(String planId);
  Future<void> cancelTrainingPlan(String planId);
  Future<void> dismissCompletedPlan(String planId);
  Future<TrainingPlanModel> editTrainingPlan(String planId, Map<String, dynamic> body);
}

class PlansRemoteDataSourceImpl implements PlansRemoteDataSource {
  final HTTPService httpService;

  PlansRemoteDataSourceImpl({required this.httpService});

  @override
  Future<TrainingPlanModel?> getActivePlan() async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getActivePlan,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'];
      if (planData == null) return null;
      return TrainingPlanModel.fromJson(planData as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch active plan: $e');
    }
  }

  @override
  Future<TrainingPlanModel> getTrainingPlan(String planId) async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getTrainingPlan(planId),
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'] as Map<String, dynamic>;
      return TrainingPlanModel.fromJson(planData);
    } catch (e) {
      throw Exception('Failed to fetch training plan: $e');
    }
  }

  @override
  Future<TrainingPlanModel> createTrainingPlan(Map<String, dynamic> body) async {
    try {
      final response = await httpService.post(
        path: ApiEndpoints.createTrainingPlan,
        body: body,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'] as Map<String, dynamic>;
      return TrainingPlanModel.fromJson(planData);
    } on DioException catch (e) {
      final message = e.response?.data?['message'];
      if (message != null) {
        throw Exception(message is List ? message.first : message.toString());
      }
      throw Exception('Failed to create training plan. Please try again.');
    } catch (e) {
      throw Exception('Failed to create training plan. Please try again.');
    }
  }

  @override
  Future<void> deleteTrainingPlan(String planId) async {
    try {
      await httpService.delete(
        path: ApiEndpoints.deleteTrainingPlan(planId),
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      throw Exception('Failed to delete training plan: $e');
    }
  }

  @override
  Future<TrainingPlanDayModel> markDayComplete(String planId, String dayId) async {
    try {
      final response = await httpService.patch(
        path: ApiEndpoints.markDayComplete(planId, dayId),
        body: {},
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final dayData = responseMap['data'] as Map<String, dynamic>;
      return TrainingPlanDayModel.fromJson(dayData);
    } catch (e) {
      throw Exception('Failed to mark day complete: $e');
    }
  }

  @override
  Future<PlanEventModel> addEvent(Map<String, dynamic> body) async {
    try {
      final response = await httpService.post(
        path: ApiEndpoints.addPlanEvent,
        body: body,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final eventData = responseMap['data'] as Map<String, dynamic>;
      return PlanEventModel.fromJson(eventData);
    } catch (e) {
      throw Exception('Failed to add event: $e');
    }
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    try {
      await httpService.delete(
        path: ApiEndpoints.deletePlanEvent(eventId),
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  @override
  Future<TrainingPlanDayModel> updatePlanDayDrillProgress(String planId, String dayId, String drillId) async {
    try {
      final response = await httpService.post(
        path: ApiEndpoints.updatePlanDayDrillProgress(planId, dayId),
        body: {'drillId': drillId},
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final dayData = responseMap['data'] as Map<String, dynamic>;
      return TrainingPlanDayModel.fromJson(dayData);
    } catch (e) {
      throw Exception('Failed to update plan day drill progress: $e');
    }
  }

  @override
  Future<TrainingPlanModel?> getLastCompletedPlan() async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getLastCompletedPlan,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'];
      if (planData == null) return null;
      return TrainingPlanModel.fromJson(planData as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch last completed plan: $e');
    }
  }

  @override
  Future<PlanSummaryModel> getPlanSummary(String planId) async {
    try {
      final response = await httpService.get(
        path: ApiEndpoints.getPlanSummary(planId),
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final summaryData = responseMap['data'] as Map<String, dynamic>;
      return PlanSummaryModel.fromJson(summaryData);
    } catch (e) {
      throw Exception('Failed to fetch plan summary: $e');
    }
  }

  @override
  Future<void> finalizePlan(String planId) async {
    try {
      await httpService.patch(
        path: ApiEndpoints.finalizePlan(planId),
        body: {},
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      throw Exception('Failed to finalize plan: $e');
    }
  }

  @override
  Future<void> cancelTrainingPlan(String planId) async {
    try {
      await httpService.patch(
        path: ApiEndpoints.cancelTrainingPlan(planId),
        body: {},
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      throw Exception('Failed to cancel training plan: $e');
    }
  }

  @override
  Future<void> dismissCompletedPlan(String planId) async {
    try {
      await httpService.patch(
        path: ApiEndpoints.dismissTrainingPlan(planId),
        body: {},
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      throw Exception('Failed to dismiss completed plan: $e');
    }
  }

  @override
  Future<TrainingPlanModel> editTrainingPlan(String planId, Map<String, dynamic> body) async {
    try {
      final response = await httpService.patch(
        path: ApiEndpoints.editTrainingPlan(planId),
        body: body,
        expectedResponseModel: (data) => data,
      );

      final responseMap = response as Map<String, dynamic>;
      final planData = responseMap['data'] as Map<String, dynamic>;
      return TrainingPlanModel.fromJson(planData);
    } catch (e) {
      throw Exception('Failed to edit training plan: $e');
    }
  }
}
