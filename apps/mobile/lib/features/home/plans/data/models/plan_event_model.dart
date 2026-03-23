import '../../domain/entities/plan_event.dart';

class PlanEventModel {
  final String uuid;
  final String userId;
  final String? planId;
  final String title;
  final String date;
  final String? note;
  final String? color;

  const PlanEventModel({
    required this.uuid,
    required this.userId,
    this.planId,
    required this.title,
    required this.date,
    this.note,
    this.color,
  });

  factory PlanEventModel.fromJson(Map<String, dynamic> json) {
    return PlanEventModel(
      uuid: json['uuid'] as String,
      userId: json['userId'] as String? ?? '',
      planId: json['planId'] as String?,
      title: json['title'] as String,
      date: json['date'] as String? ?? '',
      note: json['note'] as String?,
      color: json['color'] as String?,
    );
  }

  PlanEvent get entity => PlanEvent(
        uuid: uuid,
        userId: userId,
        planId: planId,
        title: title,
        date: DateTime.tryParse(date) ?? DateTime.now(),
        note: note,
        color: color,
      );
}
