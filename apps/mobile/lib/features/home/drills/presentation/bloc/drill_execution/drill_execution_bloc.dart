import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:balr_mobile_app/core/constants/motivational_messages.dart';
import 'package:balr_mobile_app/core/utils/haptic_helper.dart';
import 'package:balr_mobile_app/core/utils/audio_helper.dart';
import 'package:balr_mobile_app/features/user_progress/data/repositories/user_progress_repository.dart';
import 'drill_execution_event.dart';
import 'drill_execution_state.dart';

class DrillExecutionBloc extends Bloc<DrillExecutionEvent, DrillExecutionState> {
  final UserProgressRepository? userProgressRepository;
  final String? sessionId; // Session context
  final String? planDayId; // Plan day context
  final AudioHelper _audioHelper = AudioHelper();
  Timer? _timer;

  // Workout session data
  String? _drillId;
  String? _drillTitle;
  int? _totalReps;
  int? _breakTime;
  String? _drillSubtype;
  int? _timerPerRep;
  int _currentRep = 0;
  int _elapsedRepSeconds = 0;
  int _breakSecondsLeft = 0;
  int _countdownSeconds = 5;
  int _sessionScore = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  List<RepResult> _repResults = [];
  DateTime? _workoutStartTime;
  DateTime? _currentRepStartTime;
  String _currentMotivation = MotivationalMessages.duringWorkout[0];

  DrillExecutionBloc({
    this.userProgressRepository,
    this.sessionId,
    this.planDayId,
  }) : super(const DrillExecutionInitial()) {
    // Initialize audio helper
    _audioHelper.initialize();

    on<StartWorkout>(_onStartWorkout);
    on<PreparationComplete>(_onPreparationComplete);
    on<CountdownTick>(_onCountdownTick);
    on<StartRep>(_onStartRep);
    on<RepTimerTick>(_onRepTimerTick);
    on<UpdateMotivation>(_onUpdateMotivation);
    on<FinishRepPressed>(_onFinishRepPressed);
    on<RepVerified>(_onRepVerified);
    on<BreakTimerTick>(_onBreakTimerTick);
    on<SkipBreak>(_onSkipBreak);
    on<CancelWorkout>(_onCancelWorkout);
    on<ConfirmCancel>(_onConfirmCancel);
    on<DismissCancel>(_onDismissCancel);
  }

  // Helper method to determine which foot based on current rep and drill subtype
  String? _getCurrentFootType(int repNumber) {
    if (_drillSubtype == null || _drillSubtype == 'normal' || _totalReps == null) {
      return null;
    }

    if (_drillSubtype == 'left_right_feet') {
      // Divide reps into 2 equal parts
      int halfReps = _totalReps! ~/ 2;
      return repNumber <= halfReps ? 'left' : 'right';
    } else if (_drillSubtype == 'left_right_both_feet') {
      // Divide reps into 3 equal parts
      int thirdReps = _totalReps! ~/ 3;
      if (repNumber <= thirdReps) {
        return 'left';
      } else if (repNumber <= thirdReps * 2) {
        return 'right';
      } else {
        return 'both';
      }
    }

    return null;
  }

  void _onStartWorkout(StartWorkout event, Emitter<DrillExecutionState> emit) {
    // Initialize workout data
    _drillId = event.drillId;
    _drillTitle = event.drillTitle;
    _totalReps = event.totalReps;
    _breakTime = event.breakTimeBetweenReps;
    _drillSubtype = event.drillSubtype;
    _timerPerRep = event.timerPerRep;
    _currentRep = 0;
    _sessionScore = 0;
    _currentStreak = 0;
    _bestStreak = 0;
    _repResults = [];
    _workoutStartTime = DateTime.now();

    // Start countdown directly (skip preparation screen)
    _countdownSeconds = 5;
    emit(CountdownInProgress(secondsLeft: _countdownSeconds));

    // Play initial countdown sound for 5
    HapticHelper.countdownTick();
    _audioHelper.playCountdownForSeconds(_countdownSeconds);

    // Start countdown timer
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const CountdownTick());
    });
  }

  void _onPreparationComplete(PreparationComplete event, Emitter<DrillExecutionState> emit) {
    _timer?.cancel();
    _countdownSeconds = 5;

    emit(CountdownInProgress(secondsLeft: _countdownSeconds));

    // Play initial countdown sound for 5
    HapticHelper.countdownTick();
    _audioHelper.playCountdownForSeconds(_countdownSeconds);

    // Start countdown timer
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const CountdownTick());
    });
  }

  void _onCountdownTick(CountdownTick event, Emitter<DrillExecutionState> emit) {
    _countdownSeconds--;

    if (_countdownSeconds > 0) {
      HapticHelper.countdownTick();
      // Play voice countdown for all 5 seconds (5, 4, 3, 2, 1)
      _audioHelper.playCountdownForSeconds(_countdownSeconds);
      emit(CountdownInProgress(secondsLeft: _countdownSeconds));
    } else {
      _timer?.cancel();
      HapticHelper.countdownGo();
      // Play "GO" sound
      _audioHelper.playCountdownGo();

      // Show "GO" for 1 second before starting rep
      emit(CountdownInProgress(secondsLeft: 0));
      Future.delayed(const Duration(seconds: 1), () {
        add(const StartRep());
      });
    }
  }

  void _onStartRep(StartRep event, Emitter<DrillExecutionState> emit) {
    _currentRep++;
    // Initialize timer: if timerPerRep is set (countdown mode), start from that value; otherwise start from 0 (count up mode)
    _elapsedRepSeconds = _timerPerRep ?? 0;
    _currentRepStartTime = DateTime.now();
    _currentMotivation = MotivationalMessages.getRandomDuringWorkout();

    emit(RepActive(
      currentRep: _currentRep,
      totalReps: _totalReps!,
      elapsedSeconds: _elapsedRepSeconds,
      canFinish: false, // Start disabled, will enable after 10 seconds
      motivationalMessage: _currentMotivation,
      currentStreak: _currentStreak,
      sessionScore: _sessionScore,
      footType: _getCurrentFootType(_currentRep),
      timerPerRep: _timerPerRep,
    ));

    // Start rep timer
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const RepTimerTick());
    });

    // Update motivation every 30 seconds
    Timer.periodic(const Duration(seconds: 30), (_) {
      if (state is RepActive) {
        add(const UpdateMotivation());
      }
    });
  }

  void _onRepTimerTick(RepTimerTick event, Emitter<DrillExecutionState> emit) {
    if (state is! RepActive) return;

    // If countdown timer mode, decrement; otherwise increment
    if (_timerPerRep != null) {
      _elapsedRepSeconds--;

      // Button can only be clicked when timer reaches 0 (timer finished)
      final canFinish = _elapsedRepSeconds <= 0;

      // Haptic feedback when button becomes enabled (timer finishes)
      if (_elapsedRepSeconds == 0) {
        HapticHelper.light();
      }

      // Play "10 seconds left" voice at exactly 10 seconds, then beep for remaining time
      if (_elapsedRepSeconds == 10) {
        _audioHelper.playTenSecondsLeft();
      } else if (_elapsedRepSeconds < 10 && _elapsedRepSeconds > 0) {
        HapticHelper.warning();
        _audioHelper.playBeep();
      }

      // Auto-complete rep 2 seconds after countdown reaches 0 (gives user time to click)
      if (_elapsedRepSeconds <= -2) {
        _timer?.cancel();
        final repTime = _timerPerRep!; // Use the full timer duration as rep time

        emit(RepVerification(
          repNumber: _currentRep,
          repTime: repTime,
          currentStreak: _currentStreak,
          sessionScore: _sessionScore,
        ));
        return;
      }

      emit(RepActive(
        currentRep: _currentRep,
        totalReps: _totalReps!,
        elapsedSeconds: _elapsedRepSeconds > 0 ? _elapsedRepSeconds : 0,
        canFinish: canFinish, // Enable only when timer finishes (reaches 0)
        motivationalMessage: _currentMotivation,
        currentStreak: _currentStreak,
        sessionScore: _sessionScore,
        footType: _getCurrentFootType(_currentRep),
        timerPerRep: _timerPerRep,
      ));
    } else {
      // Original incrementing timer behavior
      _elapsedRepSeconds++;
      final canFinish = _elapsedRepSeconds >= 10;

      // Haptic feedback when button becomes enabled
      if (_elapsedRepSeconds == 10) {
        HapticHelper.light();
      }

      emit(RepActive(
        currentRep: _currentRep,
        totalReps: _totalReps!,
        elapsedSeconds: _elapsedRepSeconds,
        canFinish: canFinish,
        motivationalMessage: _currentMotivation,
        currentStreak: _currentStreak,
        sessionScore: _sessionScore,
        footType: _getCurrentFootType(_currentRep),
        timerPerRep: _timerPerRep,
      ));
    }
  }

  void _onUpdateMotivation(UpdateMotivation event, Emitter<DrillExecutionState> emit) {
    if (state is! RepActive) return;

    _currentMotivation = MotivationalMessages.getRandomDuringWorkout();

    // Calculate canFinish based on mode
    final bool canFinish;
    if (_timerPerRep != null) {
      // Countdown mode: enable only when timer finishes (reaches 0)
      canFinish = _elapsedRepSeconds <= 0;
    } else {
      // Count up mode: enable after 10 seconds elapsed
      canFinish = _elapsedRepSeconds >= 10;
    }

    emit(RepActive(
      currentRep: _currentRep,
      totalReps: _totalReps!,
      elapsedSeconds: _elapsedRepSeconds,
      canFinish: canFinish,
      motivationalMessage: _currentMotivation,
      currentStreak: _currentStreak,
      sessionScore: _sessionScore,
      footType: _getCurrentFootType(_currentRep),
      timerPerRep: _timerPerRep,
    ));
  }

  void _onFinishRepPressed(FinishRepPressed event, Emitter<DrillExecutionState> emit) {
    _timer?.cancel();

    // Calculate rep time
    // For countdown timer: repTime = timerPerRep - remaining seconds
    // For count up timer: repTime = elapsed seconds
    final repTime = _timerPerRep != null
        ? (_timerPerRep! - _elapsedRepSeconds)
        : _elapsedRepSeconds;

    emit(RepVerification(
      repNumber: _currentRep,
      repTime: repTime,
      currentStreak: _currentStreak,
      sessionScore: _sessionScore,
    ));
  }

  Future<void> _onRepVerified(RepVerified event, Emitter<DrillExecutionState> emit) async {
    final repTime = (state as RepVerification).repTime;
    final pointsEarned = event.correctlyCompleted ? 50 : 0;

    // Update score
    _sessionScore += pointsEarned;

    // Update streak
    if (event.correctlyCompleted) {
      _currentStreak++;
      if (_currentStreak > _bestStreak) {
        _bestStreak = _currentStreak;
      }
      HapticHelper.success();
    } else {
      _currentStreak = 0;
      HapticHelper.warning();
    }

    // Save rep result
    _repResults.add(RepResult(
      repNumber: _currentRep,
      completedCorrectly: event.correctlyCompleted,
      repTime: repTime,
      pointsEarned: pointsEarned,
      footType: _getCurrentFootType(_currentRep),
    ));

    // Check if workout is complete
    if (_currentRep >= _totalReps!) {
      await _completeWorkout(emit);
    } else {
      // Start break
      _startBreak(emit);
    }
  }

  void _startBreak(Emitter<DrillExecutionState> emit) {
    _breakSecondsLeft = _breakTime!;

    emit(BreakInProgress(
      currentRep: _currentRep,
      totalReps: _totalReps!,
      breakSecondsLeft: _breakSecondsLeft,
      nextRepInfo: 'Rep ${_currentRep + 1} of $_totalReps',
      currentStreak: _currentStreak,
      sessionScore: _sessionScore,
      nextFootType: _getCurrentFootType(_currentRep + 1),
    ));

    // Start break timer
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(const BreakTimerTick());
    });
  }

  void _onBreakTimerTick(BreakTimerTick event, Emitter<DrillExecutionState> emit) {
    if (state is! BreakInProgress) return;

    _breakSecondsLeft--;
    print('🔔 Break timer tick: $_breakSecondsLeft seconds left');

    // Warning haptic and voice countdown with beep for last 3 seconds
    if (_breakSecondsLeft <= 3 && _breakSecondsLeft > 0) {
      print('🔊 Playing countdown with beep for: $_breakSecondsLeft');
      HapticHelper.warning();
      // Play voice countdown + beep sound (e.g., "3" + beep, "2" + beep, "1" + beep)
      _audioHelper.playCountdownWithBeep(_breakSecondsLeft);
    }

    if (_breakSecondsLeft > 0) {
      emit(BreakInProgress(
        currentRep: _currentRep,
        totalReps: _totalReps!,
        breakSecondsLeft: _breakSecondsLeft,
        nextRepInfo: 'Rep ${_currentRep + 1} of $_totalReps',
        currentStreak: _currentStreak,
        sessionScore: _sessionScore,
        nextFootType: _getCurrentFootType(_currentRep + 1),
      ));
    } else {
      print('🔊 Playing GO sound');
      _timer?.cancel();
      HapticHelper.countdownGo();
      // Play "GO" sound (no beep after GO)
      _audioHelper.playCountdownGo();

      // Show "GO!" for 1 second before starting next rep
      emit(BreakInProgress(
        currentRep: _currentRep,
        totalReps: _totalReps!,
        breakSecondsLeft: 0,
        nextRepInfo: 'Rep ${_currentRep + 1} of $_totalReps',
        currentStreak: _currentStreak,
        sessionScore: _sessionScore,
        nextFootType: _getCurrentFootType(_currentRep + 1),
      ));

      Future.delayed(const Duration(seconds: 1), () {
        add(const StartRep());
      });
    }
  }

  void _onSkipBreak(SkipBreak event, Emitter<DrillExecutionState> emit) {
    _timer?.cancel();
    HapticHelper.medium();
    add(const StartRep());
  }

  Future<void> _completeWorkout(Emitter<DrillExecutionState> emit) async {
    _timer?.cancel();

    final totalWorkoutTime = DateTime.now().difference(_workoutStartTime!).inSeconds;
    final correctReps = _repResults.where((r) => r.completedCorrectly).length;
    final successRate = (correctReps / _totalReps!) * 100;

    // Calculate rep time statistics
    final repTimes = _repResults.map((r) => r.repTime.toDouble()).toList();
    final avgRepTime = repTimes.reduce((a, b) => a + b) / repTimes.length;
    final fastestRepTime = repTimes.reduce((a, b) => a < b ? a : b);
    final slowestRepTime = repTimes.reduce((a, b) => a > b ? a : b);

    // No perfect drill bonus - just 50 points per correct rep
    int perfectDrillBonus = 0;

    // Submit drill completion to backend first to check if already completed
    bool alreadyCompleted = false;
    bool alreadyCompletedInSession = false;
    print('🔄 Attempting to submit drill completion...');
    print('   Repository available: ${userProgressRepository != null}');
    print('   Session ID: $sessionId');

    if (userProgressRepository != null) {
      try {
        final sessionData = {
          'drillId': _drillId!,
          'totalReps': _totalReps!,
          'repsCompleted': _currentRep,
          'repResults': _repResults.map((r) => r.toJson()).toList(),
          'totalWorkoutTime': totalWorkoutTime,
          if (sessionId != null) 'sessionId': sessionId,
          if (planDayId != null) 'planDayId': planDayId,
        };

        print('📤 Submitting session data: $sessionData');
        final response = await userProgressRepository!.completeDrillSession(sessionData);
        print('✅ Drill completion submitted successfully');
        print('📥 Response: $response');

        // Check if drill was already completed (global)
        alreadyCompleted = response['alreadyCompleted'] as bool? ?? false;
        if (alreadyCompleted) {
          print('⚠️ Drill was already completed - no points awarded');
        }

        // Check if drill was already completed in session
        if (sessionId != null) {
          alreadyCompletedInSession = response['alreadyCompletedInSession'] as bool? ?? false;
          if (alreadyCompletedInSession) {
            print('⚠️ Drill was already completed in this session - no points awarded');
          }
        }
      } catch (e) {
        // Log error but don't block UI - user can still see summary
        print('⚠️ Failed to submit drill completion: $e');
      }
    } else {
      print('⚠️ UserProgressRepository is null - cannot submit drill completion');
    }

    final summary = WorkoutSummary(
      drillId: _drillId!,
      totalReps: _totalReps!,
      repsCompleted: _currentRep,
      repResults: _repResults,
      totalScore: _sessionScore,
      perfectDrillBonus: perfectDrillBonus,
      avgRepTime: avgRepTime,
      fastestRepTime: fastestRepTime,
      slowestRepTime: slowestRepTime,
      totalWorkoutTime: totalWorkoutTime,
      bestStreak: _bestStreak,
      successRate: successRate,
      alreadyCompleted: alreadyCompleted,
      alreadyCompletedInSession: alreadyCompletedInSession,
    );

    emit(WorkoutCompleted(summary: summary));
  }

  void _onCancelWorkout(CancelWorkout event, Emitter<DrillExecutionState> emit) {
    emit(ShowingCancelDialog(previousState: state));
  }

  void _onConfirmCancel(ConfirmCancel event, Emitter<DrillExecutionState> emit) {
    _timer?.cancel();
    emit(WorkoutCancelled(
      repsCompleted: _currentRep,
      totalReps: _totalReps ?? 0,
    ));
  }

  void _onDismissCancel(DismissCancel event, Emitter<DrillExecutionState> emit) {
    final previousState = (state as ShowingCancelDialog).previousState;
    emit(previousState);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
