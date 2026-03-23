class PlanEvent {
  final String uuid;
  final String userId;
  final String? planId;
  final String title;
  final DateTime date;
  final String? note;
  final String? color;

  const PlanEvent({
    required this.uuid,
    required this.userId,
    this.planId,
    required this.title,
    required this.date,
    this.note,
    this.color,
  });
}
