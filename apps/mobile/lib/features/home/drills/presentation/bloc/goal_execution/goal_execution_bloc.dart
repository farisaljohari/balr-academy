import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/features/user_progress/data/repositories/user_progress_repository.dart';
import 'goal_execution_event.dart';
import 'goal_execution_state.dart';

class GoalExecutionBloc extends Bloc<GoalExecutionEvent, GoalExecutionState> {
  final UserProgressRepository userProgressRepository;
  final String? sessionId; // Session context
  final String? planDayId; // Plan day context

  GoalExecutionBloc({
    required this.userProgressRepository,
    this.sessionId,
    this.planDayId,
  }) : super(const GoalDrillInitial()) {
    on<StartGoalDrill>(_onStartGoalDrill);
    on<ZoneTapped>(_onZoneTapped);
    on<ResetCounters>(_onResetCounters);
    on<SubmitPerformance>(_onSubmitPerformance);
  }

  // Helper method to determine which foot based on current attempt and max attempts
  String? _getCurrentFootType(int totalAttempts, int maxAttempts) {
    // Divide shots in half: first half = right foot, second half = left foot
    final halfPoint = maxAttempts ~/ 2;
    return totalAttempts < halfPoint ? 'right' : 'left';
  }

  void _onStartGoalDrill(
    StartGoalDrill event,
    Emitter<GoalExecutionState> emit,
  ) {
    emit(GoalDrillActive(
      drillId: event.drillId,
      goalsScored: 0,
      missedShots: 0,
      totalPoints: 0,
      targetGoals: event.targetGoals,
      totalAttempts: 0,
      maxAttempts: event.maxAttempts,
      footType: _getCurrentFootType(0, event.maxAttempts),
      zoneBreakdown: {
        'left': 0,
        'center': 0,
        'right': 0,
        'missed': 0,
      },
      sessionStartTime: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  void _onZoneTapped(
    ZoneTapped event,
    Emitter<GoalExecutionState> emit,
  ) async {
    if (state is! GoalDrillActive) return;

    final currentState = state as GoalDrillActive;

    // Check if max attempts reached - ignore tap if limit reached
    if (currentState.totalAttempts >= currentState.maxAttempts) {
      return;
    }

    final isGoal = event.zonePoints > 0;

    final newZoneBreakdown = Map<String, int>.from(currentState.zoneBreakdown);
    newZoneBreakdown[event.zoneName] = (newZoneBreakdown[event.zoneName] ?? 0) + 1;

    final newTotalAttempts = currentState.totalAttempts + 1;
    final newState = currentState.copyWith(
      goalsScored: isGoal ? currentState.goalsScored + 1 : currentState.goalsScored,
      missedShots: !isGoal ? currentState.missedShots + 1 : currentState.missedShots,
      totalPoints: currentState.totalPoints + event.zonePoints,
      totalAttempts: newTotalAttempts,
      footType: _getCurrentFootType(newTotalAttempts, currentState.maxAttempts),
      zoneBreakdown: newZoneBreakdown,
    );

    emit(newState);

    // Auto-complete when max attempts reached
    if (newState.totalAttempts >= newState.maxAttempts) {
      await _completeSession(emit, newState);
    }
  }

  void _onResetCounters(
    ResetCounters event,
    Emitter<GoalExecutionState> emit,
  ) {
    if (state is! GoalDrillActive) return;

    final currentState = state as GoalDrillActive;
    emit(GoalDrillActive(
      drillId: currentState.drillId,
      goalsScored: 0,
      missedShots: 0,
      totalPoints: 0,
      targetGoals: currentState.targetGoals,
      totalAttempts: 0,
      maxAttempts: currentState.maxAttempts,
      footType: _getCurrentFootType(0, currentState.maxAttempts),
      zoneBreakdown: {
        'left': 0,
        'center': 0,
        'right': 0,
        'missed': 0,
      },
      sessionStartTime: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  void _onSubmitPerformance(
    SubmitPerformance event,
    Emitter<GoalExecutionState> emit,
  ) async {
    if (state is! GoalDrillActive) return;

    final currentState = state as GoalDrillActive;
    
    // Validate that user has made at least one attempt
    if (currentState.totalAttempts == 0) {
      if (!emit.isDone) {
        // Emit error state to show snackbar
        emit(PerformanceSubmissionError(
          errorMessage: 'Please make at least one attempt before submitting.',
        ));
        // Immediately revert back to active state so user can continue
        // This allows zone taps to work after the error
        if (!emit.isDone) {
          emit(currentState);
        }
      }
      return;
    }
    
    await _completeSession(emit, currentState);
  }

  Future<void> _completeSession(
    Emitter<GoalExecutionState> emit,
    GoalDrillActive currentState,
  ) async {
    if (emit.isDone) return;

    final sessionDurationSeconds =
        (DateTime.now().millisecondsSinceEpoch - currentState.sessionStartTime) ~/ 1000;

    final completedState = GoalDrillCompleted(
      drillId: currentState.drillId,
      goalsScored: currentState.goalsScored,
      missedShots: currentState.missedShots,
      totalPoints: currentState.totalPoints,
      targetGoals: currentState.targetGoals,
      totalAttempts: currentState.totalAttempts,
      zoneBreakdown: currentState.zoneBreakdown,
      sessionDurationSeconds: sessionDurationSeconds,
      accuracy: currentState.accuracy,
    );

    // Go straight to submitting state - don't emit GoalDrillCompleted to prevent flash
    // The completed state will be emitted after successful submission for navigation
    if (!emit.isDone) {
      emit(const SubmittingPerformance());
    }

    try {
      final sessionData = {
        'drillId': completedState.drillId,
        'drillType': 'goal',
        'goalsScored': completedState.goalsScored,
        'missedShots': completedState.missedShots,
        'totalAttempts': completedState.totalAttempts,
        'totalPoints': completedState.totalPoints,
        'accuracy': completedState.accuracy,
        'zoneBreakdown': completedState.zoneBreakdown,
        'sessionDurationSeconds': completedState.sessionDurationSeconds,
        if (sessionId != null) 'sessionId': sessionId,
        if (planDayId != null) 'planDayId': planDayId,
      };

      final response = await userProgressRepository.completeDrillSession(sessionData);
      final alreadyCompleted = response['alreadyCompleted'] ?? false;
      final alreadyCompletedInSession = sessionId != null
          ? (response['alreadyCompletedInSession'] as bool? ?? false)
          : false;

      // Emit submitted with completed state data - no need to emit GoalDrillCompleted separately
      // This prevents the completion message from flashing
      if (!emit.isDone) {
        emit(PerformanceSubmitted(
          alreadyCompleted: alreadyCompleted,
          alreadyCompletedInSession: alreadyCompletedInSession,
          completedState: completedState,
        ));
      }
    } catch (e) {
      // Extract a more user-friendly error message
      String errorMessage = 'Failed to submit performance. Please try again.';
      
      if (e.toString().contains('500')) {
        errorMessage = 'Server error occurred. Please try again later.';
      } else if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        errorMessage = 'Session expired. Please log in again.';
      } else if (e.toString().contains('Network') || e.toString().contains('connection')) {
        errorMessage = 'Network error. Please check your connection and try again.';
      }
      
      if (!emit.isDone) {
        emit(PerformanceSubmissionError(errorMessage: errorMessage));
      }
    }
  }
}
