import 'package:equatable/equatable.dart';

abstract class GoalExecutionEvent extends Equatable {
  const GoalExecutionEvent();

  @override
  List<Object?> get props => [];
}

class StartGoalDrill extends GoalExecutionEvent {
  final String drillId;
  final int targetGoals;
  final int maxAttempts; // Maximum number of shots allowed

  const StartGoalDrill({
    required this.drillId,
    required this.targetGoals,
    required this.maxAttempts,
  });

  @override
  List<Object?> get props => [drillId, targetGoals, maxAttempts];
}

class ZoneTapped extends GoalExecutionEvent {
  final int zonePoints;
  final String zoneName;

  const ZoneTapped({
    required this.zonePoints,
    required this.zoneName,
  });

  @override
  List<Object?> get props => [zonePoints, zoneName];
}

class ResetCounters extends GoalExecutionEvent {
  const ResetCounters();
}

class SubmitPerformance extends GoalExecutionEvent {
  const SubmitPerformance();
}
