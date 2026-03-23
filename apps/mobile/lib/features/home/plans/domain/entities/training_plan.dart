import 'training_plan_day.dart';
import 'plan_event.dart';

class TrainingPlan {
  final String uuid;
  final String userId;
  final int durationDays;
  final int daysPerWeek;
  final List<String> preferredDays;
  final String level;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final List<TrainingPlanDay>? days;
  final List<PlanEvent>? events;
  final PlanProgress? progress;

  const TrainingPlan({
    required this.uuid,
    required this.userId,
    required this.durationDays,
    required this.daysPerWeek,
    required this.preferredDays,
    required this.level,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.days,
    this.events,
    this.progress,
  });
}

class PlanProgress {
  final int totalDays;
  final int completedDays;
  final int percentage;

  const PlanProgress({
    required this.totalDays,
    required this.completedDays,
    required this.percentage,
  });
}
