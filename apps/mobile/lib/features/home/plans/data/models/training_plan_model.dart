import '../../domain/entities/training_plan.dart';
import 'training_plan_day_model.dart';
import 'plan_event_model.dart';

class TrainingPlanModel {
  final String uuid;
  final String userId;
  final int durationDays;
  final int daysPerWeek;
  final List<String> preferredDays;
  final String level;
  final String startDate;
  final String endDate;
  final String status;
  final List<TrainingPlanDayModel>? days;
  final List<PlanEventModel>? events;
  final Map<String, dynamic>? progress;

  const TrainingPlanModel({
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

  factory TrainingPlanModel.fromJson(Map<String, dynamic> json) {
    List<TrainingPlanDayModel>? daysList;
    if (json['days'] != null) {
      daysList = (json['days'] as List)
          .map((d) => TrainingPlanDayModel.fromJson(d as Map<String, dynamic>))
          .toList();
    }

    List<PlanEventModel>? eventsList;
    if (json['events'] != null) {
      eventsList = (json['events'] as List)
          .map((e) => PlanEventModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return TrainingPlanModel(
      uuid: json['uuid'] as String,
      userId: json['userId'] as String? ?? '',
      durationDays: json['durationDays'] as int,
      daysPerWeek: json['daysPerWeek'] as int,
      preferredDays: List<String>.from(json['preferredDays'] as List? ?? []),
      level: json['level'] as String? ?? 'Beginner',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      days: daysList,
      events: eventsList,
      progress: json['progress'] as Map<String, dynamic>?,
    );
  }

  TrainingPlan get entity => TrainingPlan(
        uuid: uuid,
        userId: userId,
        durationDays: durationDays,
        daysPerWeek: daysPerWeek,
        preferredDays: preferredDays,
        level: level,
        startDate: DateTime.tryParse(startDate) ?? DateTime.now(),
        endDate: DateTime.tryParse(endDate) ?? DateTime.now(),
        status: status,
        days: days?.map((d) => d.entity).toList(),
        events: events?.map((e) => e.entity).toList(),
        progress: progress != null
            ? PlanProgress(
                totalDays: progress!['totalDays'] as int? ?? 0,
                completedDays: progress!['completedDays'] as int? ?? 0,
                percentage: progress!['percentage'] as int? ?? 0,
              )
            : null,
      );
}
