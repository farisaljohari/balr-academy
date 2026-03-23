import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/features/user_progress/data/datasources/user_progress_remote_data_source.dart';
import 'package:balr_mobile_app/features/user_progress/data/repositories/user_progress_repository.dart';
import 'package:balr_mobile_app/features/user_progress/presentation/bloc/user_progress_bloc.dart';
import 'package:balr_mobile_app/features/user_progress/presentation/bloc/user_progress_event.dart';
import 'package:balr_mobile_app/features/user_progress/presentation/bloc/user_progress_state.dart';
import 'package:balr_mobile_app/features/user_progress/presentation/widgets/level_up_widget.dart';
import 'package:balr_mobile_app/features/home/sessions/data/repositories/sessions_repository_impl.dart';
import 'package:balr_mobile_app/features/home/plans/data/repositories/plans_repository_impl.dart';
import '../bloc/drill_execution/drill_execution_state.dart';
import 'drill_execution_screen.dart';

class DrillSummaryScreen extends StatefulWidget {
  final WorkoutSummary summary;
  final String drillTitle;
  final int totalReps;
  final int breakTimeBetweenReps;
  final List<Map<String, dynamic>> equipment;
  final String? sessionId; // Session context
  final String? sessionDrillId; // Session drill ID
  final bool isLastDrill; // Whether this is the last drill in the session
  final String? planId; // Plan context
  final String? planDayId; // Plan day context

  const DrillSummaryScreen({
    super.key,
    required this.summary,
    required this.drillTitle,
    required this.totalReps,
    required this.breakTimeBetweenReps,
    required this.equipment,
    this.sessionId,
    this.sessionDrillId,
    this.isLastDrill = true,
    this.planId,
    this.planDayId,
  });

  @override
  State<DrillSummaryScreen> createState() => _DrillSummaryScreenState();
}

class _DrillSummaryScreenState extends State<DrillSummaryScreen> {
  bool _showLevelUpAnimation = false;
  bool _sessionProgressUpdated = false;

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _updateSessionProgress() async {
    if (_sessionProgressUpdated) return;

    // Plan context: update plan day drill progress instead of session progress
    if (widget.planId != null && widget.planDayId != null && widget.sessionDrillId != null) {
      try {
        final plansRepository = PlansRepositoryImpl();
        await plansRepository.updatePlanDayDrillProgress(
          widget.planId!,
          widget.planDayId!,
          widget.sessionDrillId!,
        );
        setState(() {
          _sessionProgressUpdated = true;
        });
      } catch (e) {
        print('Failed to update plan day drill progress: $e');
      }
      return;
    }

    // Regular session context
    if (widget.sessionId != null && widget.sessionDrillId != null) {
      try {
        final repository = SessionsRepositoryImpl();
        await repository.updateSessionProgress(widget.sessionId!, widget.sessionDrillId!);
        setState(() {
          _sessionProgressUpdated = true;
        });
      } catch (e) {
        print('Failed to update session progress: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Update session progress when screen loads
    _updateSessionProgress();
  }

  @override
  Widget build(BuildContext context) {
    final correctReps = widget.summary.repResults.where((r) => r.completedCorrectly).length;
    final isPerfectDrill = widget.summary.perfectDrillBonus > 0;

    return BlocProvider(
      create: (context) => UserProgressBloc(
        repository: UserProgressRepositoryImpl(
          remoteDataSource: UserProgressRemoteDataSourceImpl(
            httpService: HTTPService(),
          ),
        ),
      )..add(const RefreshUserProgress()),
      child: BlocListener<UserProgressBloc, UserProgressState>(
        listener: (context, state) {
          if (state is UserProgressLoaded && state.hasLeveledUp) {
            setState(() {
              _showLevelUpAnimation = true;
            });
          }
        },
        child: Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceMD),
              child: Column(
                children: [
                  SizedBox(height: AppDimensions.spaceLG),

                  // Drill title
                  Text(
                    widget.drillTitle.toUpperCase(),
                    style: TextStyle(
                      fontSize: AppDimensions.textTitle,
                      fontWeight: FontWeight.w300,
                      color: Colors.white.withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: AppDimensions.spaceXL),

                  // Show message if drill was already completed (global) - only when NOT in session context
                  if (widget.sessionId == null && widget.summary.alreadyCompleted)
                    Container(
                      margin: EdgeInsets.only(bottom: AppDimensions.spaceLG),
                      padding: EdgeInsets.all(AppDimensions.spaceMD),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 20,
                          ),
                          SizedBox(width: AppDimensions.spaceSM),
                          Expanded(
                            child: Text(
                              'You\'ve already completed this drill. No points awarded for repeats.',
                              style: TextStyle(
                                fontSize: AppDimensions.textCaption,
                                color: Colors.blue,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Show message if drill was already completed in session
                  if (widget.sessionId != null && widget.summary.alreadyCompletedInSession)
                    Container(
                      margin: EdgeInsets.only(bottom: AppDimensions.spaceLG),
                      padding: EdgeInsets.all(AppDimensions.spaceMD),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 20,
                          ),
                          SizedBox(width: AppDimensions.spaceSM),
                          Expanded(
                            child: Text(
                              'You\'ve already completed this drill in this session. No points awarded for repeats.',
                              style: TextStyle(
                                fontSize: AppDimensions.textCaption,
                                color: Colors.blue,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Hero score display
                  _buildHeroScore(isPerfectDrill),

                  SizedBox(height: AppDimensions.spaceXL),

                  // Quick stats
                  _buildQuickStats(correctReps),

                  SizedBox(height: AppDimensions.spaceLG),

                  // Level progress section
                  _buildLevelProgress(),

              SizedBox(height: AppDimensions.spaceLG),

              // Rep breakdown
              _buildRepBreakdown(),

              SizedBox(height: AppDimensions.spaceXL),

              // Action buttons
              _buildActionButtons(context),

              SizedBox(height: AppDimensions.spaceMD),
                ],
              ),
            ),
          ),

          // Level up animation overlay
          if (_showLevelUpAnimation)
            BlocBuilder<UserProgressBloc, UserProgressState>(
              builder: (context, state) {
                if (state is UserProgressLoaded && state.hasLeveledUp) {
                  return Container(
                    color: Colors.black.withValues(alpha: 0.7),
                    child: Center(
                      child: LevelUpWidget(
                        newLevel: state.progress.currentLevel,
                        onDismiss: () {
                          setState(() {
                            _showLevelUpAnimation = false;
                          });
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
        ],
      ),
        ),
      ),
    );
  }

  // Hero score with elegant minimal design
  Widget _buildHeroScore(bool isPerfectDrill) {
    return Column(
      children: [
        // Perfect badge (subtle)
        if (isPerfectDrill)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSM,
              vertical: AppDimensions.spaceXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.goldMiddle.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.goldMiddle.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              'PERFECT DRILL',
              style: TextStyle(
                fontSize: AppDimensions.textCaption,
                fontWeight: FontWeight.w500,
                color: AppColors.goldMiddle,
                letterSpacing: 1.2,
              ),
            ),
          ),

        if (isPerfectDrill) SizedBox(height: AppDimensions.spaceMD),

        // Score
        Text(
          '${widget.summary.totalScore}',
          style: TextStyle(
            fontSize: 96,
            fontWeight: FontWeight.w300,
            color: AppColors.goldMiddle,
            height: 1.0,
            letterSpacing: -2,
          ),
        ),

        SizedBox(height: AppDimensions.spaceXS),

        // Label
        Text(
          'POINTS',
          style: TextStyle(
            fontSize: AppDimensions.textCaption,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.4),
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  // Quick stats in minimal grid
  Widget _buildQuickStats(int correctReps) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  label: 'COMPLETED',
                  value: '$correctReps/${widget.summary.totalReps}',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              Expanded(
                child: _buildStatItem(
                  label: 'TIME',
                  value: _formatTime(widget.summary.totalWorkoutTime),
                ),
              ),
            ],
          ),

          SizedBox(height: AppDimensions.spaceSM),

          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.1),
          ),

          SizedBox(height: AppDimensions.spaceSM),

          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  label: 'BEST STREAK',
                  value: '${widget.summary.bestStreak}',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              Expanded(
                child: _buildStatItem(
                  label: 'AVG TIME',
                  value: '${widget.summary.avgRepTime.toStringAsFixed(1)}s',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({required String label, required String value}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: AppDimensions.textTitle,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        SizedBox(height: AppDimensions.spaceXS),
        Text(
          label,
          style: TextStyle(
            fontSize: AppDimensions.textCaption - 2,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.4),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // Level progress display
  Widget _buildLevelProgress() {
    return BlocBuilder<UserProgressBloc, UserProgressState>(
      builder: (context, state) {
        print('🎯 UserProgressBloc State: ${state.runtimeType}');

        if (state is UserProgressLoading) {
          print('📊 Loading user progress...');
          return Center(
            child: Padding(
              padding: EdgeInsets.all(AppDimensions.spaceMD),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
              ),
            ),
          );
        }

        if (state is UserProgressError) {
          print('❌ Error loading progress: ${state.message}');
          return Padding(
            padding: EdgeInsets.all(AppDimensions.spaceMD),
            child: Text(
              'Could not load level progress',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: AppDimensions.textCaption,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (state is UserProgressLoaded) {
          final progress = state.progress;
          final progressPercent = progress.levelProgress / 100;

          print('✅ User Progress Loaded:');
          print('   Level: ${progress.currentLevel}');
          print('   Total Points: ${progress.totalPoints}');
          print('   Points to Next: ${progress.pointsToNextLevel}');
          print('   Progress: ${progress.levelProgress}%');

          return TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0.0, end: progressPercent),
            builder: (context, animatedProgress, child) {
              return Container(
                padding: EdgeInsets.all(AppDimensions.spaceMD),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.goldMiddle.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.goldMiddle.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Level and next level info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Current level with icon
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.goldMiddle,
                                    AppColors.goldMiddle.withValues(alpha: 0.7),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.goldMiddle.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '${progress.currentLevel}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: AppDimensions.spaceSM),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Level ${progress.currentLevel}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${progress.totalPoints} points',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Next level
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_upward_rounded,
                                size: 14,
                                color: AppColors.goldMiddle,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Lv ${progress.currentLevel + 1}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.goldMiddle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppDimensions.spaceMD),

                    // Animated progress bar with glow effect
                    Stack(
                      children: [
                        // Background track
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        // Animated fill with glow
                        FractionallySizedBox(
                          widthFactor: animatedProgress,
                          child: Container(
                            height: 12,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.goldMiddle,
                                  AppColors.goldMiddle.withValues(alpha: 0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.goldMiddle.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppDimensions.spaceXS),

                    // Progress text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 1500),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0.0, end: progress.levelProgress),
                          builder: (context, value, child) {
                            return Text(
                              '${value.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.goldMiddle,
                              ),
                            );
                          },
                        ),
                        Text(
                          '${progress.pointsToNextLevel} pts to go',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  // Simplified rep breakdown
  Widget _buildRepBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Foot Distribution Card (only show if drill has foot subtypes)
        if (widget.summary.leftFootReps > 0 || widget.summary.rightFootReps > 0 || widget.summary.bothFeetReps > 0) ...[
          Container(
            margin: EdgeInsets.only(bottom: AppDimensions.spaceMD),
            padding: EdgeInsets.all(AppDimensions.spaceSM),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
              border: Border.all(
                color: AppColors.goldMiddle.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FOOT DISTRIBUTION',
                  style: TextStyle(
                    fontSize: AppDimensions.textCaption - 2,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.4),
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: AppDimensions.spaceSM),
                if (widget.summary.leftFootReps > 0)
                  _FootDistributionRow(
                    label: 'Left Foot',
                    count: widget.summary.leftFootReps,
                  ),
                if (widget.summary.rightFootReps > 0)
                  _FootDistributionRow(
                    label: 'Right Foot',
                    count: widget.summary.rightFootReps,
                  ),
                if (widget.summary.bothFeetReps > 0)
                  _FootDistributionRow(
                    label: 'Both Feet',
                    count: widget.summary.bothFeetReps,
                  ),
              ],
            ),
          ),
        ],

        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceXS),
          child: Text(
            'REPS',
            style: TextStyle(
              fontSize: AppDimensions.textCaption - 2,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.4),
              letterSpacing: 1.5,
            ),
          ),
        ),

        SizedBox(height: AppDimensions.spaceSM),

        ...widget.summary.repResults.map((rep) {
          final isCorrect = rep.completedCorrectly;
          return Container(
            margin: EdgeInsets.only(bottom: AppDimensions.spaceXS),
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSM,
              vertical: AppDimensions.spaceSM,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCorrect
                    ? Colors.white.withValues(alpha: 0.05)
                    : const Color(0xFFEF4444).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Rep number
                SizedBox(
                  width: 40,
                  child: Text(
                    '${rep.repNumber}',
                    style: TextStyle(
                      fontSize: AppDimensions.textBody,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),

                // Time
                Expanded(
                  child: Text(
                    '${rep.repTime}s',
                    style: TextStyle(
                      fontSize: AppDimensions.textBody,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),

                // Points
                Text(
                  rep.pointsEarned > 0 ? '+${rep.pointsEarned}' : '${rep.pointsEarned}',
                  style: TextStyle(
                    fontSize: AppDimensions.textBody,
                    fontWeight: FontWeight.w500,
                    color: isCorrect ? AppColors.goldMiddle : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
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
                // Train again - start a new drill execution
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => DrillExecutionScreen(
                      drillId: widget.summary.drillId,
                      drillTitle: widget.drillTitle,
                      totalReps: widget.totalReps,
                      breakTimeBetweenReps: widget.breakTimeBetweenReps,
                      equipment: widget.equipment,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black,
                minimumSize: Size(double.infinity, AppDimensions.buttonHeight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              child: Text(
                'Train Again',
                style: TextStyle(
                  fontSize: AppDimensions.textBody,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: AppDimensions.spaceSM),

        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              // If in session context, return result based on whether it's the last drill
              if (widget.sessionId != null) {
                if (widget.isLastDrill) {
                  // Last drill - pop back to session with true
                  Navigator.of(context).pop(true);
                } else {
                  // Not last drill - pop multiple screens to get back to session detail,
                  // then trigger next drill navigation
                  Navigator.of(context).pop('next_drill');
                }
              } else {
                // Pop back through execution → detail to land on DrillsListScreen
                Navigator.of(context).pop('back_to_drills');
              }
            },
            style: TextButton.styleFrom(
              minimumSize: Size(double.infinity, AppDimensions.buttonHeightSmall),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
              ),
            ),
            child: Text(
              widget.sessionId != null
                ? (widget.isLastDrill ? 'Back to Session' : 'Next Drill')
                : 'Back to Drills',
              style: TextStyle(
                fontSize: AppDimensions.textBody,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.6),
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Helper widget for foot distribution rows
class _FootDistributionRow extends StatelessWidget {
  final String label;
  final int count;

  const _FootDistributionRow({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.spaceXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppDimensions.textBody,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          Text(
            '$count reps',
            style: TextStyle(
              fontSize: AppDimensions.textBody,
              fontWeight: FontWeight.w600,
              color: AppColors.goldMiddle,
            ),
          ),
        ],
      ),
    );
  }
}
