import '../../domain/entities/plan_summary.dart';

class PlanSummaryModel {
  final Map<String, dynamic> planData;
  final Map<String, dynamic> completionData;
  final Map<String, dynamic> performanceData;
  final Map<String, dynamic> progressionData;

  const PlanSummaryModel({
    required this.planData,
    required this.completionData,
    required this.performanceData,
    required this.progressionData,
  });

  factory PlanSummaryModel.fromJson(Map<String, dynamic> json) {
    return PlanSummaryModel(
      planData: json['plan'] as Map<String, dynamic>? ?? {},
      completionData: json['completion'] as Map<String, dynamic>? ?? {},
      performanceData: json['performance'] as Map<String, dynamic>? ?? {},
      progressionData: json['progression'] as Map<String, dynamic>? ?? {},
    );
  }

  PlanSummary get entity {
    // Parse missed days
    final missedDaysList = (completionData['missedDays'] as List? ?? [])
        .map((d) => MissedDay(
              dayOrder: d['dayOrder'] as int? ?? 0,
              date: DateTime.tryParse(d['date']?.toString() ?? '') ?? DateTime.now(),
              sessionName: d['sessionName'] as String? ?? 'Training Session',
            ))
        .toList();

    return PlanSummary(
      plan: PlanSummaryMeta(
        uuid: planData['uuid'] as String? ?? '',
        level: planData['level'] as String? ?? 'Beginner',
        durationDays: planData['durationDays'] as int? ?? 0,
        daysPerWeek: planData['daysPerWeek'] as int? ?? 0,
        startDate: DateTime.tryParse(planData['startDate']?.toString() ?? '') ?? DateTime.now(),
        endDate: DateTime.tryParse(planData['endDate']?.toString() ?? '') ?? DateTime.now(),
      ),
      completion: PlanSummaryCompletion(
        totalDays: completionData['totalDays'] as int? ?? 0,
        completedDays: completionData['completedDays'] as int? ?? 0,
        completionPercentage: completionData['completionPercentage'] as int? ?? 0,
        missedDays: missedDaysList,
      ),
      performance: PlanSummaryPerformance(
        totalPointsEarned: performanceData['totalPointsEarned'] as int? ?? 0,
        totalDrillsCompleted: performanceData['totalDrillsCompleted'] as int? ?? 0,
        avgSuccessRate: (performanceData['avgSuccessRate'] as num?)?.toDouble() ?? 0.0,
        bestStreak: performanceData['bestStreak'] as int? ?? 0,
        totalWorkoutTimeSeconds: performanceData['totalWorkoutTimeSeconds'] as int? ?? 0,
        perfectDrillsCount: performanceData['perfectDrillsCount'] as int? ?? 0,
        totalRepsCompleted: performanceData['totalRepsCompleted'] as int? ?? 0,
        totalCorrectReps: performanceData['totalCorrectReps'] as int? ?? 0,
      ),
      progression: PlanSummaryProgression(
        pointsBefore: progressionData['pointsBefore'] as int? ?? 0,
        pointsAfter: progressionData['pointsAfter'] as int? ?? 0,
        levelBefore: progressionData['levelBefore'] as int? ?? 1,
        levelAfter: progressionData['levelAfter'] as int? ?? 1,
        levelsGained: progressionData['levelsGained'] as int? ?? 0,
      ),
    );
  }
}
