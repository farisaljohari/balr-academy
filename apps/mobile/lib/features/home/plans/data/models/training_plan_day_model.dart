import '../../domain/entities/training_plan_day.dart';

class TrainingPlanDayModel {
  final String uuid;
  final String planId;
  final String? sessionId;
  final String date;
  final int dayOrder;
  final List<String> completedDrillIds;
  final bool isCompleted;
  final String? completedAt;
  final Map<String, dynamic>? session;

  const TrainingPlanDayModel({
    required this.uuid,
    required this.planId,
    this.sessionId,
    required this.date,
    required this.dayOrder,
    this.completedDrillIds = const [],
    required this.isCompleted,
    this.completedAt,
    this.session,
  });

  factory TrainingPlanDayModel.fromJson(Map<String, dynamic> json) {
    return TrainingPlanDayModel(
      uuid: json['uuid'] as String,
      planId: json['planId'] as String? ?? '',
      sessionId: json['sessionId'] as String?,
      date: json['date'] as String? ?? '',
      dayOrder: json['dayOrder'] as int? ?? 0,
      completedDrillIds: (json['completedDrillIds'] as List?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] as String?,
      session: json['session'] as Map<String, dynamic>?,
    );
  }

  TrainingPlanDay get entity => TrainingPlanDay(
        uuid: uuid,
        planId: planId,
        sessionId: sessionId,
        date: DateTime.tryParse(date) ?? DateTime.now(),
        dayOrder: dayOrder,
        completedDrillIds: completedDrillIds,
        isCompleted: isCompleted,
        completedAt: completedAt != null ? DateTime.tryParse(completedAt!) : null,
        session: session,
      );
}
