import '../entities/training_plan.dart';
import '../entities/plan_event.dart';
import '../entities/training_plan_day.dart';
import '../entities/plan_summary.dart';

abstract class PlansRepository {
  Future<TrainingPlan?> getActivePlan();
  Future<TrainingPlan> getTrainingPlan(String planId);
  Future<TrainingPlan> createTrainingPlan({
    required int durationDays,
    required int daysPerWeek,
    required List<String> preferredDays,
    required String level,
    String? startDate,
  });
  Future<void> deleteTrainingPlan(String planId);
  Future<TrainingPlanDay> markDayComplete(String planId, String dayId);
  Future<PlanEvent> addEvent({
    required String title,
    required String date,
    String? note,
    String? color,
  });
  Future<void> deleteEvent(String eventId);
  Future<TrainingPlanDay> updatePlanDayDrillProgress(String planId, String dayId, String drillId);
  Future<TrainingPlan?> getLastCompletedPlan();
  Future<PlanSummary> getPlanSummary(String planId);
  Future<void> finalizePlan(String planId);
  Future<void> cancelTrainingPlan(String planId);
  Future<void> dismissCompletedPlan(String planId);
  Future<TrainingPlan> editTrainingPlan({
    required String planId,
    int? durationDays,
    int? daysPerWeek,
    List<String>? preferredDays,
  });
}
