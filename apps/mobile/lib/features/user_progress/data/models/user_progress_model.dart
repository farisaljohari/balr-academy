class UserProgressModel {
  final String userId;
  final int totalPoints;
  final int currentLevel;
  final int drillsCompleted;
  final int perfectDrills;
  final int currentStreak;
  final int bestStreak;
  final int totalRepsCompleted;
  final int totalCorrectReps;
  final DateTime? lastWorkoutAt;
  final List<String> completedDrillIds;
  final int pointsToNextLevel;
  final double levelProgress;
  final double successRate;

  const UserProgressModel({
    required this.userId,
    required this.totalPoints,
    required this.currentLevel,
    required this.drillsCompleted,
    required this.perfectDrills,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalRepsCompleted,
    required this.totalCorrectReps,
    this.lastWorkoutAt,
    required this.completedDrillIds,
    required this.pointsToNextLevel,
    required this.levelProgress,
    required this.successRate,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) {
    return UserProgressModel(
      userId: json['userId'] as String,
      totalPoints: json['totalPoints'] as int? ?? 0,
      currentLevel: json['currentLevel'] as int? ?? 1,
      drillsCompleted: json['drillsCompleted'] as int? ?? 0,
      perfectDrills: json['perfectDrills'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      totalRepsCompleted: json['totalRepsCompleted'] as int? ?? 0,
      totalCorrectReps: json['totalCorrectReps'] as int? ?? 0,
      lastWorkoutAt: json['lastWorkoutAt'] != null
          ? DateTime.parse(json['lastWorkoutAt'] as String)
          : null,
      completedDrillIds: json['completedDrillIds'] != null
          ? List<String>.from(json['completedDrillIds'] as List)
          : [],
      pointsToNextLevel: json['pointsToNextLevel'] as int? ?? 500,
      levelProgress: (json['levelProgress'] as num?)?.toDouble() ?? 0.0,
      successRate: (json['successRate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'totalPoints': totalPoints,
      'currentLevel': currentLevel,
      'drillsCompleted': drillsCompleted,
      'perfectDrills': perfectDrills,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'totalRepsCompleted': totalRepsCompleted,
      'totalCorrectReps': totalCorrectReps,
      'lastWorkoutAt': lastWorkoutAt?.toIso8601String(),
      'completedDrillIds': completedDrillIds,
      'pointsToNextLevel': pointsToNextLevel,
      'levelProgress': levelProgress,
      'successRate': successRate,
    };
  }

  UserProgressModel copyWith({
    String? userId,
    int? totalPoints,
    int? currentLevel,
    int? drillsCompleted,
    int? perfectDrills,
    int? currentStreak,
    int? bestStreak,
    int? totalRepsCompleted,
    int? totalCorrectReps,
    DateTime? lastWorkoutAt,
    List<String>? completedDrillIds,
    int? pointsToNextLevel,
    double? levelProgress,
    double? successRate,
  }) {
    return UserProgressModel(
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      currentLevel: currentLevel ?? this.currentLevel,
      drillsCompleted: drillsCompleted ?? this.drillsCompleted,
      perfectDrills: perfectDrills ?? this.perfectDrills,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalRepsCompleted: totalRepsCompleted ?? this.totalRepsCompleted,
      totalCorrectReps: totalCorrectReps ?? this.totalCorrectReps,
      lastWorkoutAt: lastWorkoutAt ?? this.lastWorkoutAt,
      completedDrillIds: completedDrillIds ?? this.completedDrillIds,
      pointsToNextLevel: pointsToNextLevel ?? this.pointsToNextLevel,
      levelProgress: levelProgress ?? this.levelProgress,
      successRate: successRate ?? this.successRate,
    );
  }
}
