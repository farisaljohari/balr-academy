import 'package:balr_mobile_app/services/api/http_service.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/entities/training_plan_day.dart';
import '../../domain/entities/plan_event.dart';
import '../../domain/entities/plan_summary.dart';
import '../../domain/repositories/plans_repository.dart';
import '../datasources/plans_remote_data_source.dart';

class PlansRepositoryImpl implements PlansRepository {
  final PlansRemoteDataSource remote;

  PlansRepositoryImpl({PlansRemoteDataSource? remote})
      : remote = remote ?? PlansRemoteDataSourceImpl(httpService: HTTPService());

  @override
  Future<TrainingPlan?> getActivePlan() async {
    final model = await remote.getActivePlan();
    return model?.entity;
  }

  @override
  Future<TrainingPlan> getTrainingPlan(String planId) async {
    final model = await remote.getTrainingPlan(planId);
    return model.entity;
  }

  @override
  Future<TrainingPlan> createTrainingPlan({
    required int durationDays,
    required int daysPerWeek,
    required List<String> preferredDays,
    required String level,
    String? startDate,
  }) async {
    final body = <String, dynamic>{
      'durationDays': durationDays,
      'daysPerWeek': daysPerWeek,
      'preferredDays': preferredDays,
      'level': level,
    };
    if (startDate != null) {
      body['startDate'] = startDate;
    }
    final model = await remote.createTrainingPlan(body);
    return model.entity;
  }

  @override
  Future<void> deleteTrainingPlan(String planId) async {
    await remote.deleteTrainingPlan(planId);
  }

  @override
  Future<TrainingPlanDay> markDayComplete(String planId, String dayId) async {
    final model = await remote.markDayComplete(planId, dayId);
    return model.entity;
  }

  @override
  Future<PlanEvent> addEvent({
    required String title,
    required String date,
    String? note,
    String? color,
  }) async {
    final body = <String, dynamic>{
      'title': title,
      'date': date,
    };
    if (note != null) body['note'] = note;
    if (color != null) body['color'] = color;
    final model = await remote.addEvent(body);
    return model.entity;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    await remote.deleteEvent(eventId);
  }

  @override
  Future<TrainingPlanDay> updatePlanDayDrillProgress(String planId, String dayId, String drillId) async {
    final model = await remote.updatePlanDayDrillProgress(planId, dayId, drillId);
    return model.entity;
  }

  @override
  Future<TrainingPlan?> getLastCompletedPlan() async {
    final model = await remote.getLastCompletedPlan();
    return model?.entity;
  }

  @override
  Future<PlanSummary> getPlanSummary(String planId) async {
    final model = await remote.getPlanSummary(planId);
    return model.entity;
  }

  @override
  Future<void> finalizePlan(String planId) async {
    await remote.finalizePlan(planId);
  }

  @override
  Future<void> cancelTrainingPlan(String planId) async {
    await remote.cancelTrainingPlan(planId);
  }

  @override
  Future<void> dismissCompletedPlan(String planId) async {
    await remote.dismissCompletedPlan(planId);
  }

  @override
  Future<TrainingPlan> editTrainingPlan({
    required String planId,
    int? durationDays,
    int? daysPerWeek,
    List<String>? preferredDays,
  }) async {
    final body = <String, dynamic>{};
    if (durationDays != null) body['durationDays'] = durationDays;
    if (daysPerWeek != null) body['daysPerWeek'] = daysPerWeek;
    if (preferredDays != null) body['preferredDays'] = preferredDays;
    final model = await remote.editTrainingPlan(planId, body);
    return model.entity;
  }
}
