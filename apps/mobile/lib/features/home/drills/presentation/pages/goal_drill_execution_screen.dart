import 'package:balr_mobile_app/features/user_progress/data/datasources/user_progress_remote_data_source.dart';
import 'package:balr_mobile_app/features/user_progress/data/repositories/user_progress_repository.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';
import '../bloc/goal_execution/goal_execution_bloc.dart';
import '../bloc/goal_execution/goal_execution_event.dart';
import '../bloc/goal_execution/goal_execution_state.dart';
import '../widgets/goal_score_display_widget.dart';
import '../widgets/goal_zone_widget.dart';
import 'goal_drill_summary_screen.dart';

class GoalDrillExecutionScreen extends StatelessWidget {
  final String drillId;
  final String drillTitle;
  final int targetGoals;
  final int maxAttempts; // Maximum number of shots allowed from backend
  final String? sessionId; // Session context
  final String? sessionDrillId; // Session drill ID
  final bool isLastDrill; // Whether this is the last drill in the session
  final String? planId; // Plan context
  final String? planDayId; // Plan day context

  const GoalDrillExecutionScreen({
    Key? key,
    required this.drillId,
    required this.drillTitle,
    this.targetGoals = 10,
    this.maxAttempts = 10, // Default to 10 shots if not provided
    this.sessionId,
    this.sessionDrillId,
    this.isLastDrill = true,
    this.planId,
    this.planDayId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GoalExecutionBloc(
            userProgressRepository: UserProgressRepositoryImpl(
              remoteDataSource: UserProgressRemoteDataSourceImpl(
                httpService: HTTPService(),
              ),
            ),
            sessionId: sessionId,
            planDayId: planDayId,
          )..add(
            StartGoalDrill(
              drillId: drillId,
              targetGoals: targetGoals,
              maxAttempts: maxAttempts,
            ),
          ),
      child: _GoalDrillExecutionScreenContent(
        drillTitle: drillTitle,
        targetGoals: targetGoals,
        maxAttempts: maxAttempts,
        sessionId: sessionId,
        sessionDrillId: sessionDrillId,
        isLastDrill: isLastDrill,
        planId: planId,
        planDayId: planDayId,
      ),
    );
  }
}

class _GoalDrillExecutionScreenContent extends StatefulWidget {
  final String drillTitle;
  final int targetGoals;
  final int maxAttempts;
  final String? sessionId;
  final String? sessionDrillId;
  final bool isLastDrill;
  final String? planId;
  final String? planDayId;

  const _GoalDrillExecutionScreenContent({
    Key? key,
    required this.drillTitle,
    required this.targetGoals,
    required this.maxAttempts,
    this.sessionId,
    this.sessionDrillId,
    required this.isLastDrill,
    this.planId,
    this.planDayId,
  }) : super(key: key);

  @override
  State<_GoalDrillExecutionScreenContent> createState() =>
      _GoalDrillExecutionScreenContentState();
}

class _GoalDrillExecutionScreenContentState
    extends State<_GoalDrillExecutionScreenContent> {
  GoalDrillCompleted? _completedState;
  GoalDrillActive?
  _lastActiveState; // Store last active state for validation errors

  @override
  Widget build(BuildContext context) {
    return BlocListener<GoalExecutionBloc, GoalExecutionState>(
      listener: (context, state) async {
        if (state is GoalDrillActive) {
          // Store the active state for validation errors
          setState(() {
            _lastActiveState = state;
          });
        } else if (state is GoalDrillCompleted) {
          // Store the completed state for later use
          setState(() {
            _completedState = state;
          });
          // Immediately trigger a rebuild to show loading instead of completion message
          // This prevents the completion message from flashing
        } else if (state is PerformanceSubmitted) {
          // Navigate to summary screen using completed state from PerformanceSubmitted
          // This prevents the GoalDrillCompleted state from flashing
          final completedState = state.completedState ?? _completedState;
          if (completedState != null) {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (_) => GoalDrillSummaryScreen(
                      drillId: completedState.drillId,
                      drillTitle: widget.drillTitle,
                      sessionId: widget.sessionId,
                      sessionDrillId: widget.sessionDrillId,
                      alreadyCompletedInSession: state.alreadyCompletedInSession,
                      goalsScored: completedState.goalsScored,
                      missedShots: completedState.missedShots,
                      totalPoints: completedState.totalPoints,
                      totalAttempts: completedState.totalAttempts,
                      accuracy: completedState.accuracy,
                      zoneBreakdown: completedState.zoneBreakdown,
                      sessionDurationSeconds:
                          completedState.sessionDurationSeconds,
                      alreadyCompleted: state.alreadyCompleted,
                      targetGoals: completedState.targetGoals,
                      maxAttempts: widget.maxAttempts,
                      isLastDrill: widget.isLastDrill,
                      planId: widget.planId,
                      planDayId: widget.planDayId,
                    ),
              ),
            );

            // Pop execution screen with the result from summary
            // Forwards 'back_to_drills', 'next_drill', or true to the detail screen.
            if (mounted && result != null) {
              Navigator.of(context).pop(result);
            }
          }
        } else if (state is PerformanceSubmissionError) {
          // Show error message as toast/snackbar without changing the page
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.errorMessage,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusButton,
                  ),
                ),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'OK',
                  textColor: Colors.white,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  },
                ),
              ),
            );
          });

          // Don't change the UI - keep showing the active state
          // The error is just a notification, not a page change
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          title: Text(
            widget.drillTitle.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => _showExitDialog(context),
          ),
        ),
        body: BlocBuilder<GoalExecutionBloc, GoalExecutionState>(
          builder: (context, state) {
            if (state is GoalDrillInitial) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.goldMiddle,
                  ),
                ),
              );
            }

            if (state is SubmittingPerformance) {
              // Show loading while submitting - this prevents the completion message from flashing
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.goldMiddle,
                      ),
                    ),
                    SizedBox(height: AppDimensions.spaceSM),
                    Text(
                      'Submitting Performance...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(
                          AppDimensions.opacitySecondary,
                        ),
                        fontSize: AppDimensions.textBody,
                      ),
                    ),
                  ],
                ),
              );
            }

            // Don't show GoalDrillCompleted state - it's only used for navigation data
            // If we see it, it means submission is done and we're about to navigate
            // Show loading to prevent any flash
            if (state is GoalDrillCompleted) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.goldMiddle,
                      ),
                    ),
                    SizedBox(height: AppDimensions.spaceSM),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(
                          AppDimensions.opacitySecondary,
                        ),
                        fontSize: AppDimensions.textBody,
                      ),
                    ),
                  ],
                ),
              );
            }

            // Handle error state - for validation errors, keep showing active state
            // Error is just a notification (snackbar), not a page change
            GoalDrillActive? activeState;
            GoalDrillCompleted? completedState;

            if (state is GoalDrillActive) {
              activeState = state;
            } else if (state is GoalDrillCompleted) {
              completedState = state;
            } else if (state is PerformanceSubmissionError) {
              // For validation errors, keep showing the last active state
              // Error is just a notification, not a page change
              if (_lastActiveState != null) {
                activeState = _lastActiveState;
              } else if (_completedState != null) {
                completedState = _completedState;
              } else {
                // No state to show - shouldn't happen, but show empty
                return const SizedBox.shrink();
              }
            } else if (_completedState != null) {
              // Fallback to stored completed state
              completedState = _completedState;
            }

            final isActive = activeState != null;

            final goalsScored =
                isActive
                    ? activeState.goalsScored
                    : (completedState?.goalsScored ?? 0);
            final missedShots =
                isActive
                    ? activeState.missedShots
                    : (completedState?.missedShots ?? 0);
            final totalAttempts =
                isActive
                    ? activeState.totalAttempts
                    : (completedState?.totalAttempts ?? 0);
            final maxAttempts = isActive ? activeState.maxAttempts : 0;

            return SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Goal zone widget - MOVED TO TOP
                      if (isActive)
                        GoalZoneWidget(
                          onZoneTapped: (points, zoneName) {
                            context.read<GoalExecutionBloc>().add(
                              ZoneTapped(
                                zonePoints: points,
                                zoneName: zoneName,
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 0),

                      // Foot indicator with text label and remaining counts
                      if (isActive && activeState.footType != null)
                        Builder(
                          builder: (context) {
                            final currentActiveState = activeState!;
                            final currentFootType = currentActiveState.footType!;
                            // Calculate shots per foot
                            final halfPoint = maxAttempts ~/ 2;
                            final leftFootTotal = maxAttempts - halfPoint;
                            
                            int rightFootRemaining;
                            int leftFootRemaining;
                            
                            if (totalAttempts < halfPoint) {
                              // Still in right foot phase
                              rightFootRemaining = halfPoint - totalAttempts;
                              leftFootRemaining = leftFootTotal;
                            } else {
                              // In left foot phase
                              rightFootRemaining = 0;
                              leftFootRemaining = maxAttempts - totalAttempts;
                            }
                            
                            return Transform.translate(
                              offset: const Offset(0, -8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Left foot badge with count
                                    Column(
                                      children: [
                                        _FootBadge(
                                          isActive: currentFootType == 'left',
                                          isLeft: true,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '$leftFootRemaining',
                                          style: TextStyle(
                                            color: AppColors.goldMiddle,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Foot type label in the center
                                    Expanded(
                                      child: Center(
                                        child: Text(
                                          currentFootType == 'left'
                                              ? 'Left Foot Shots'
                                              : currentFootType == 'right'
                                                  ? 'Right Foot Shots'
                                                  : 'Both Feet Shots',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.goldMiddle,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Right foot badge with count
                                    Column(
                                      children: [
                                        _FootBadge(
                                          isActive: currentFootType == 'right',
                                          isLeft: false,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '$rightFootRemaining',
                                          style: TextStyle(
                                            color: AppColors.goldMiddle,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 12),

                      // Score display
                      GoalScoreDisplayWidget(
                        totalAttempts: totalAttempts,
                        goalsScored: goalsScored,
                        missedShots: missedShots,
                      ),

                      const SizedBox(height: 16),

                      // Completion message - only show if we have completed state
                      if (!isActive && completedState != null)
                        Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.goldMiddle.withOpacity(0.4),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.goldMiddle,
                                size: 48,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'TARGET REACHED!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: AppDimensions.textTitle,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Accuracy: ${completedState.accuracy.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(
                                    AppDimensions.opacitySecondary,
                                  ),
                                  fontSize: AppDimensions.textBody,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Action buttons - show for active state or if there's an error with completed state
                      if (isActive ||
                          (state is PerformanceSubmissionError &&
                              completedState != null)) ...[
                        // Reset button
                        SizedBox(
                          width: double.infinity,
                          height: AppDimensions.buttonHeight,
                          child: OutlinedButton(
                            onPressed: () => _showResetDialog(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white.withOpacity(
                                AppDimensions.opacitySecondary,
                              ),
                              side: BorderSide(
                                color: Colors.white.withOpacity(
                                  AppDimensions.opacityDisabled,
                                ),
                                width: AppDimensions.strokeBorder,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusButton,
                                ),
                              ),
                            ),
                            child: Text(
                              'RESET IT',
                              style: TextStyle(
                                fontSize: AppDimensions.textBody,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Submit performance button with gold gradient
                        SizedBox(
                          width: double.infinity,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: AppColors.goldGradientHorizontal,
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppDimensions.radiusButton),
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                // If in error state, retry submission
                                if (state is PerformanceSubmissionError &&
                                    completedState != null) {
                                  context.read<GoalExecutionBloc>().add(
                                    const SubmitPerformance(),
                                  );
                                } else if (isActive) {
                                  context.read<GoalExecutionBloc>().add(
                                    const SubmitPerformance(),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.black,
                                minimumSize: Size(
                                  double.infinity,
                                  AppDimensions.buttonHeight,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusButton,
                                  ),
                                ),
                                elevation: 0,
                                shadowColor: Colors.transparent,
                              ),
                              child: Text(
                                state is PerformanceSubmissionError
                                    ? 'RETRY SUBMISSION'
                                    : 'SUBMIT PERFORMANCE',
                                style: TextStyle(
                                  fontSize: AppDimensions.textBody,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Instructions
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.goldMiddle.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'TAP THE GOAL ZONES TO SCORE',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(
                                    AppDimensions.opacitySecondary,
                                  ),
                                  fontSize: AppDimensions.textCaption,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Gold zones = 2 pts  •  Center = 1 pt  •  Outside = Missed',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(
                                    AppDimensions.opacityTertiary,
                                  ),
                                  fontSize: AppDimensions.textCaption - 2,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'QUIT TRAINING?',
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
            onPressed: () => Navigator.of(dialogContext).pop(),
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
              Navigator.of(context).pop();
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

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            title: const Text(
              'Reset Counters?',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'This will reset all goals and misses to zero. Continue?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                  'CANCEL',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () {
                  context.read<GoalExecutionBloc>().add(const ResetCounters());
                  Navigator.of(dialogContext).pop();
                },
                child: const Text(
                  'RESET',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
    );
  }
}

// Foot badge widget for individual foot indicators
class _FootBadge extends StatelessWidget {
  final bool isActive;
  final bool isLeft;

  const _FootBadge({
    required this.isActive,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(
                colors: [
                  AppColors.goldStart,
                  AppColors.goldMiddle,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isActive ? null : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isActive
              ? AppColors.goldMiddle.withOpacity(0.5)
              : Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Opacity(
          opacity: isActive ? 1.0 : 0.3,
          child: Image.asset(
            isLeft ? 'assets/icons/left_foot.PNG' : 'assets/icons/right_foot.PNG',
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
