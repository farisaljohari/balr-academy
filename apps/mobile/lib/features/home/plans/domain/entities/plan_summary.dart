class PlanSummary {
  final PlanSummaryMeta plan;
  final PlanSummaryCompletion completion;
  final PlanSummaryPerformance performance;
  final PlanSummaryProgression progression;

  const PlanSummary({
    required this.plan,
    required this.completion,
    required this.performance,
    required this.progression,
  });
}

class PlanSummaryMeta {
  final String uuid;
  final String level;
  final int durationDays;
  final int daysPerWeek;
  final DateTime startDate;
  final DateTime endDate;

  const PlanSummaryMeta({
    required this.uuid,
    required this.level,
    required this.durationDays,
    required this.daysPerWeek,
    required this.startDate,
    required this.endDate,
  });
}

class PlanSummaryCompletion {
  final int totalDays;
  final int completedDays;
  final int completionPercentage;
  final List<MissedDay> missedDays;

  const PlanSummaryCompletion({
    required this.totalDays,
    required this.completedDays,
    required this.completionPercentage,
    required this.missedDays,
  });
}

class MissedDay {
  final int dayOrder;
  final DateTime date;
  final String sessionName;

  const MissedDay({
    required this.dayOrder,
    required this.date,
    required this.sessionName,
  });
}

class PlanSummaryPerformance {
  final int totalPointsEarned;
  final int totalDrillsCompleted;
  final double avgSuccessRate;
  final int bestStreak;
  final int totalWorkoutTimeSeconds;
  final int perfectDrillsCount;
  final int totalRepsCompleted;
  final int totalCorrectReps;

  const PlanSummaryPerformance({
    required this.totalPointsEarned,
    required this.totalDrillsCompleted,
    required this.avgSuccessRate,
    required this.bestStreak,
    required this.totalWorkoutTimeSeconds,
    required this.perfectDrillsCount,
    required this.totalRepsCompleted,
    required this.totalCorrectReps,
  });
}

class PlanSummaryProgression {
  final int pointsBefore;
  final int pointsAfter;
  final int levelBefore;
  final int levelAfter;
  final int levelsGained;

  const PlanSummaryProgression({
    required this.pointsBefore,
    required this.pointsAfter,
    required this.levelBefore,
    required this.levelAfter,
    required this.levelsGained,
  });
}
