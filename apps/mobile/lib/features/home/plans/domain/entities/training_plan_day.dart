class TrainingPlanDay {
  final String uuid;
  final String planId;
  final String? sessionId;
  final DateTime date;
  final int dayOrder;
  final List<String> completedDrillIds;
  final bool isCompleted;
  final DateTime? completedAt;
  final Map<String, dynamic>? session;

  const TrainingPlanDay({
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
}
