import 'package:equatable/equatable.dart';

abstract class GoalExecutionState extends Equatable {
  const GoalExecutionState();

  @override
  List<Object?> get props => [];
}

class GoalDrillInitial extends GoalExecutionState {
  const GoalDrillInitial();
}

class GoalDrillActive extends GoalExecutionState {
  final String drillId;
  final int goalsScored;
  final int missedShots;
  final int totalPoints;
  final int targetGoals;
  final int totalAttempts;
  final int maxAttempts; // Maximum number of shots allowed
  final String? footType; // "left", "right", or null
  final Map<String, int> zoneBreakdown;
  final int sessionStartTime;

  const GoalDrillActive({
    required this.drillId,
    required this.goalsScored,
    required this.missedShots,
    required this.totalPoints,
    required this.targetGoals,
    required this.totalAttempts,
    required this.maxAttempts,
    this.footType,
    required this.zoneBreakdown,
    required this.sessionStartTime,
  });

  double get accuracy =>
      totalAttempts > 0 ? (goalsScored / totalAttempts * 100) : 0.0;

  int get sessionDuration =>
      DateTime.now().millisecondsSinceEpoch - sessionStartTime;

  GoalDrillActive copyWith({
    String? drillId,
    int? goalsScored,
    int? missedShots,
    int? totalPoints,
    int? targetGoals,
    int? totalAttempts,
    int? maxAttempts,
    String? footType,
    Map<String, int>? zoneBreakdown,
    int? sessionStartTime,
  }) {
    return GoalDrillActive(
      drillId: drillId ?? this.drillId,
      goalsScored: goalsScored ?? this.goalsScored,
      missedShots: missedShots ?? this.missedShots,
      totalPoints: totalPoints ?? this.totalPoints,
      targetGoals: targetGoals ?? this.targetGoals,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      footType: footType ?? this.footType,
      zoneBreakdown: zoneBreakdown ?? this.zoneBreakdown,
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
    );
  }

  @override
  List<Object?> get props => [
        drillId,
        goalsScored,
        missedShots,
        totalPoints,
        targetGoals,
        totalAttempts,
        maxAttempts,
        footType,
        zoneBreakdown,
        sessionStartTime,
      ];
}

class GoalDrillCompleted extends GoalExecutionState {
  final String drillId;
  final int goalsScored;
  final int missedShots;
  final int totalPoints;
  final int targetGoals;
  final int totalAttempts;
  final Map<String, int> zoneBreakdown;
  final int sessionDurationSeconds;
  final double accuracy;

  const GoalDrillCompleted({
    required this.drillId,
    required this.goalsScored,
    required this.missedShots,
    required this.totalPoints,
    required this.targetGoals,
    required this.totalAttempts,
    required this.zoneBreakdown,
    required this.sessionDurationSeconds,
    required this.accuracy,
  });

  @override
  List<Object?> get props => [
        drillId,
        goalsScored,
        missedShots,
        totalPoints,
        targetGoals,
        totalAttempts,
        zoneBreakdown,
        sessionDurationSeconds,
        accuracy,
      ];
}

class SubmittingPerformance extends GoalExecutionState {
  const SubmittingPerformance();
}

class PerformanceSubmitted extends GoalExecutionState {
  final bool alreadyCompleted;
  final bool alreadyCompletedInSession;
  final GoalDrillCompleted? completedState;

  const PerformanceSubmitted({
    required this.alreadyCompleted,
    this.alreadyCompletedInSession = false,
    this.completedState,
  });

  @override
  List<Object?> get props => [alreadyCompleted, alreadyCompletedInSession, completedState];
}

class PerformanceSubmissionError extends GoalExecutionState {
  final String errorMessage;

  const PerformanceSubmissionError({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
