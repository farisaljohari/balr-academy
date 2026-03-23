import 'package:equatable/equatable.dart';

abstract class DrillExecutionState extends Equatable {
  const DrillExecutionState();

  @override
  List<Object?> get props => [];
}

// Initial state
class DrillExecutionInitial extends DrillExecutionState {
  const DrillExecutionInitial();
}

// Showing equipment/preparation screen (3 seconds)
class PreparationScreen extends DrillExecutionState {
  final String drillTitle;
  final List<Map<String, dynamic>> equipment;

  const PreparationScreen({
    required this.drillTitle,
    required this.equipment,
  });

  @override
  List<Object?> get props => [drillTitle, equipment];
}

// Countdown in progress (5, 4, 3, 2, 1)
class CountdownInProgress extends DrillExecutionState {
  final int secondsLeft;

  const CountdownInProgress({required this.secondsLeft});

  @override
  List<Object?> get props => [secondsLeft];
}

// Rep is active, timer counting up or down
class RepActive extends DrillExecutionState {
  final int currentRep;
  final int totalReps;
  final int elapsedSeconds;
  final bool canFinish; // true after 10 seconds
  final String motivationalMessage;
  final int currentStreak;
  final int sessionScore;
  final String? footType; // "left", "right", "both", or null
  final int? timerPerRep; // If set, countdown mode

  const RepActive({
    required this.currentRep,
    required this.totalReps,
    required this.elapsedSeconds,
    required this.canFinish,
    required this.motivationalMessage,
    required this.currentStreak,
    required this.sessionScore,
    this.footType,
    this.timerPerRep,
  });

  @override
  List<Object?> get props => [
        currentRep,
        totalReps,
        elapsedSeconds,
        canFinish,
        motivationalMessage,
        currentStreak,
        sessionScore,
        footType,
        timerPerRep,
      ];
}

// Asking user if rep was completed correctly
class RepVerification extends DrillExecutionState {
  final int repNumber;
  final int repTime; // seconds
  final int currentStreak;
  final int sessionScore;

  const RepVerification({
    required this.repNumber,
    required this.repTime,
    required this.currentStreak,
    required this.sessionScore,
  });

  @override
  List<Object?> get props => [repNumber, repTime, currentStreak, sessionScore];
}

// Break time between reps
class BreakInProgress extends DrillExecutionState {
  final int currentRep; // Rep that was just completed
  final int totalReps;
  final int breakSecondsLeft;
  final String nextRepInfo;
  final int currentStreak;
  final int sessionScore;
  final String? nextFootType; // Foot type for next rep

  const BreakInProgress({
    required this.currentRep,
    required this.totalReps,
    required this.breakSecondsLeft,
    required this.nextRepInfo,
    required this.currentStreak,
    required this.sessionScore,
    this.nextFootType,
  });

  @override
  List<Object?> get props => [
        currentRep,
        totalReps,
        breakSecondsLeft,
        nextRepInfo,
        currentStreak,
        sessionScore,
        nextFootType,
      ];
}

// Workout completed successfully
class WorkoutCompleted extends DrillExecutionState {
  final WorkoutSummary summary;

  const WorkoutCompleted({required this.summary});

  @override
  List<Object?> get props => [summary];
}

// Workout was cancelled
class WorkoutCancelled extends DrillExecutionState {
  final int repsCompleted;
  final int totalReps;

  const WorkoutCancelled({
    required this.repsCompleted,
    required this.totalReps,
  });

  @override
  List<Object?> get props => [repsCompleted, totalReps];
}

// Showing cancel confirmation dialog
class ShowingCancelDialog extends DrillExecutionState {
  final DrillExecutionState previousState;

  const ShowingCancelDialog({required this.previousState});

  @override
  List<Object?> get props => [previousState];
}

// Data classes
class WorkoutSummary extends Equatable {
  final String drillId;
  final int totalReps;
  final int repsCompleted;
  final List<RepResult> repResults;
  final int totalScore;
  final int perfectDrillBonus;
  final double avgRepTime;
  final double fastestRepTime;
  final double slowestRepTime;
  final int totalWorkoutTime; // seconds
  final int bestStreak;
  final double successRate;
  final bool alreadyCompleted; // True if drill was already completed before
  final bool alreadyCompletedInSession; // True if drill was already completed in this session

  const WorkoutSummary({
    required this.drillId,
    required this.totalReps,
    required this.repsCompleted,
    required this.repResults,
    required this.totalScore,
    required this.perfectDrillBonus,
    required this.avgRepTime,
    required this.fastestRepTime,
    required this.slowestRepTime,
    required this.totalWorkoutTime,
    required this.bestStreak,
    required this.successRate,
    this.alreadyCompleted = false,
    this.alreadyCompletedInSession = false,
  });

  // Helper methods for foot distribution
  int get leftFootReps => repResults.where((r) => r.footType == 'left').length;
  int get rightFootReps => repResults.where((r) => r.footType == 'right').length;
  int get bothFeetReps => repResults.where((r) => r.footType == 'both').length;

  @override
  List<Object?> get props => [
        drillId,
        totalReps,
        repsCompleted,
        repResults,
        totalScore,
        perfectDrillBonus,
        avgRepTime,
        fastestRepTime,
        slowestRepTime,
        totalWorkoutTime,
        bestStreak,
        successRate,
        alreadyCompleted,
        alreadyCompletedInSession,
      ];
}

class RepResult extends Equatable {
  final int repNumber;
  final bool completedCorrectly;
  final int repTime; // seconds
  final int pointsEarned; // +50 or -50
  final String? footType; // "left", "right", "both", or null

  const RepResult({
    required this.repNumber,
    required this.completedCorrectly,
    required this.repTime,
    required this.pointsEarned,
    this.footType,
  });

  Map<String, dynamic> toJson() {
    return {
      'repNumber': repNumber,
      'completedCorrectly': completedCorrectly,
      'repTime': repTime,
      'pointsEarned': pointsEarned,
      'footType': footType,
    };
  }

  @override
  List<Object?> get props => [repNumber, completedCorrectly, repTime, pointsEarned, footType];
}
