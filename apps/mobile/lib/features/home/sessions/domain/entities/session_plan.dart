import 'session_drill.dart';

class SessionPlan {
  final String uuid;
  final String name;
  final String image;
  final String level; // 'Beginner' or 'Advanced'
  final List<SessionDrill>? drills;
  final List<String> completedDrillIds;
  final String createdAt;

  const SessionPlan({
    required this.uuid,
    required this.name,
    required this.image,
    required this.level,
    this.drills,
    required this.completedDrillIds,
    required this.createdAt,
  });
}

