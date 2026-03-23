import 'package:equatable/equatable.dart';

abstract class DrillExecutionEvent extends Equatable {
  const DrillExecutionEvent();

  @override
  List<Object?> get props => [];
}

// Start the workout with drill data
class StartWorkout extends DrillExecutionEvent {
  final String drillId;
  final String drillTitle;
  final int totalReps;
  final int breakTimeBetweenReps;
  final List<Map<String, dynamic>> equipment;
  final String? drillSubtype;
  final int? timerPerRep;

  const StartWorkout({
    required this.drillId,
    required this.drillTitle,
    required this.totalReps,
    required this.breakTimeBetweenReps,
    required this.equipment,
    this.drillSubtype,
    this.timerPerRep,
  });

  @override
  List<Object?> get props => [drillId, drillTitle, totalReps, breakTimeBetweenReps, equipment, drillSubtype, timerPerRep];
}

// Preparation screen complete (after 3 seconds)
class PreparationComplete extends DrillExecutionEvent {
  const PreparationComplete();
}

// Countdown tick (5, 4, 3, 2, 1)
class CountdownTick extends DrillExecutionEvent {
  const CountdownTick();
}

// Start a new rep
class StartRep extends DrillExecutionEvent {
  const StartRep();
}

// Rep timer tick (every second)
class RepTimerTick extends DrillExecutionEvent {
  const RepTimerTick();
}

// Update motivational message (every 30 seconds)
class UpdateMotivation extends DrillExecutionEvent {
  const UpdateMotivation();
}

// User pressed finish rep button
class FinishRepPressed extends DrillExecutionEvent {
  const FinishRepPressed();
}

// User verified if rep was completed correctly
class RepVerified extends DrillExecutionEvent {
  final bool correctlyCompleted;

  const RepVerified({required this.correctlyCompleted});

  @override
  List<Object?> get props => [correctlyCompleted];
}

// Break timer tick (countdown)
class BreakTimerTick extends DrillExecutionEvent {
  const BreakTimerTick();
}

// User wants to skip break (shake gesture)
class SkipBreak extends DrillExecutionEvent {
  const SkipBreak();
}

// User wants to cancel workout
class CancelWorkout extends DrillExecutionEvent {
  const CancelWorkout();
}

// User confirmed cancellation
class ConfirmCancel extends DrillExecutionEvent {
  const ConfirmCancel();
}

// User dismissed cancel dialog
class DismissCancel extends DrillExecutionEvent {
  const DismissCancel();
}
