import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/utils/haptic_helper.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/features/user_progress/data/datasources/user_progress_remote_data_source.dart';
import 'package:balr_mobile_app/features/user_progress/data/repositories/user_progress_repository.dart';
import '../bloc/drill_execution/drill_execution_bloc.dart';
import '../bloc/drill_execution/drill_execution_event.dart';
import '../bloc/drill_execution/drill_execution_state.dart';
import '../widgets/countdown_widget.dart';
import '../widgets/rep_timer_widget.dart';
import '../widgets/rep_verification_widget.dart';
import '../widgets/break_timer_widget.dart';
import '../widgets/workout_progress_widget.dart';
import 'drill_summary_screen.dart';

class DrillExecutionScreen extends StatelessWidget {
  final String drillId;
  final String drillTitle;
  final int totalReps;
  final int breakTimeBetweenReps;
  final List<Map<String, dynamic>> equipment;
  final String? drillSubtype;
  final int? timerPerRep;
  final String? sessionId; // Session context
  final String? sessionDrillId; // Session drill ID
  final bool isLastDrill; // Whether this is the last drill in the session
  final String? planId; // Plan context
  final String? planDayId; // Plan day context

  const DrillExecutionScreen({
    super.key,
    required this.drillId,
    required this.drillTitle,
    required this.totalReps,
    required this.breakTimeBetweenReps,
    required this.equipment,
    this.drillSubtype,
    this.timerPerRep,
    this.sessionId,
    this.sessionDrillId,
    this.isLastDrill = true,
    this.planId,
    this.planDayId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DrillExecutionBloc(
        userProgressRepository: UserProgressRepositoryImpl(
          remoteDataSource: UserProgressRemoteDataSourceImpl(
            httpService: HTTPService(),
          ),
        ),
        sessionId: sessionId,
        planDayId: planDayId,
      )..add(StartWorkout(
          drillId: drillId,
          drillTitle: drillTitle,
          totalReps: totalReps,
          breakTimeBetweenReps: breakTimeBetweenReps,
          equipment: equipment,
          drillSubtype: drillSubtype,
          timerPerRep: timerPerRep,
        )),
      child: BlocConsumer<DrillExecutionBloc, DrillExecutionState>(
        listener: (context, state) async {
          // Navigate to summary when workout completes
          if (state is WorkoutCompleted) {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DrillSummaryScreen(
                  summary: state.summary,
                  drillTitle: drillTitle,
                  totalReps: totalReps,
                  breakTimeBetweenReps: breakTimeBetweenReps,
                  equipment: equipment,
                  sessionId: sessionId,
                  sessionDrillId: sessionDrillId,
                  isLastDrill: isLastDrill,
                  planId: planId,
                  planDayId: planDayId,
                ),
              ),
            );

            // Pop execution screen with the result from summary
            // Forwards 'back_to_drills', 'next_drill', or true to the detail screen.
            if (context.mounted && result != null) {
              Navigator.of(context).pop(result);
            }
          }

          // Navigate back when workout cancelled
          if (state is WorkoutCancelled) {
            Navigator.of(context).pop();
          }

          // Show cancel dialog
          if (state is ShowingCancelDialog) {
            _showCancelDialog(context);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.black,
            appBar: _buildAppBar(context, state),
            body: SafeArea(
              child: Column(
                children: [
                  // Progress bar (shown during active states)
                  if (state is RepActive ||
                      state is RepVerification ||
                      state is BreakInProgress)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: WorkoutProgressWidget(
                        currentRep: _getCurrentRep(state),
                        totalReps: totalReps,
                      ),
                    ),

                  // Score display removed - only shown in final summary

                  // Main content
                  Expanded(
                    child: _buildBody(context, state),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, DrillExecutionState state) {
    // Don't show app bar during countdown
    if (state is CountdownInProgress) {
      return AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      );
    }

    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        onPressed: () {
          HapticHelper.selection();
          context.read<DrillExecutionBloc>().add(const CancelWorkout());
        },
      ),
      title: Text(
        drillTitle.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildBody(BuildContext context, DrillExecutionState state) {
    if (state is CountdownInProgress) {
      return CountdownWidget(
        secondsLeft: state.secondsLeft,
      );
    }

    if (state is RepActive) {
      return RepTimerWidget(
        currentRep: state.currentRep,
        totalReps: state.totalReps,
        elapsedSeconds: state.elapsedSeconds,
        canFinish: state.canFinish,
        currentStreak: state.currentStreak,
        footType: state.footType,
        timerPerRep: state.timerPerRep,
        onFinishPressed: () {
          HapticHelper.selection();
          context.read<DrillExecutionBloc>().add(const FinishRepPressed());
        },
      );
    }

    if (state is RepVerification) {
      return RepVerificationWidget(
        repNumber: state.repNumber,
        repTime: state.repTime,
        onVerified: (correctlyCompleted) {
          HapticHelper.selection();
          context.read<DrillExecutionBloc>().add(
                RepVerified(correctlyCompleted: correctlyCompleted),
              );
        },
      );
    }

    if (state is BreakInProgress) {
      return BreakTimerWidget(
        currentRep: state.currentRep,
        totalReps: totalReps,
        breakSecondsLeft: state.breakSecondsLeft,
        totalBreakTime: breakTimeBetweenReps,
        nextRepInfo: state.nextRepInfo,
        nextFootType: state.nextFootType,
        onSkip: () {
          HapticHelper.selection();
          context.read<DrillExecutionBloc>().add(const SkipBreak());
        },
      );
    }

    // Default: Loading or unknown state
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
      ),
    );
  }

  int _getCurrentRep(DrillExecutionState state) {
    if (state is RepActive) return state.currentRep;
    if (state is RepVerification) return state.repNumber;
    if (state is BreakInProgress) return state.currentRep;
    return 0;
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'CANCEL WORKOUT?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Your progress will not be saved. Are you sure you want to quit?',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<DrillExecutionBloc>().add(const DismissCancel());
            },
            child: const Text(
              'Continue Training',
              style: TextStyle(
                color: AppColors.goldMiddle,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<DrillExecutionBloc>().add(const ConfirmCancel());
            },
            child: const Text(
              'Quit',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
