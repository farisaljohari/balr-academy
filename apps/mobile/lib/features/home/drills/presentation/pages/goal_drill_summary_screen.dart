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
import 'goal_drill_execution_screen.dart';

class GoalDrillSummaryScreen extends StatefulWidget {
  final String drillId;
  final String drillTitle;
  final int goalsScored;
  final int missedShots;
  final int totalPoints;
  final int totalAttempts;
  final double accuracy;
  final Map<String, int> zoneBreakdown;
  final int sessionDurationSeconds;
  final bool alreadyCompleted;
  final bool alreadyCompletedInSession;
  final int targetGoals;
  final int maxAttempts;
  final String? sessionId; // Session context
  final String? sessionDrillId; // Session drill ID
  final bool isLastDrill; // Whether this is the last drill in the session
  final String? planId; // Plan context
  final String? planDayId; // Plan day context

  const GoalDrillSummaryScreen({
    super.key,
    required this.drillId,
    required this.drillTitle,
    required this.goalsScored,
    required this.missedShots,
    required this.totalPoints,
    required this.totalAttempts,
    required this.accuracy,
    required this.zoneBreakdown,
    required this.sessionDurationSeconds,
    required this.alreadyCompleted,
    this.alreadyCompletedInSession = false,
    this.targetGoals = 10,
    this.maxAttempts = 10,
    this.sessionId,
    this.sessionDrillId,
    this.isLastDrill = true,
    this.planId,
    this.planDayId,
  });

  @override
  State<GoalDrillSummaryScreen> createState() => _GoalDrillSummaryScreenState();
}

class _GoalDrillSummaryScreenState extends State<GoalDrillSummaryScreen> {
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
    if (widget.planId != null && widget.planDayId != null && widget.drillId.isNotEmpty) {
      try {
        final plansRepository = PlansRepositoryImpl();
        await plansRepository.updatePlanDayDrillProgress(
          widget.planId!,
          widget.planDayId!,
          widget.drillId,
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
                      if (widget.sessionId == null && widget.alreadyCompleted)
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
                      if (widget.sessionId != null && widget.alreadyCompletedInSession)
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
                      _buildHeroScore(),

                      SizedBox(height: AppDimensions.spaceXL),

                      // Quick stats
                      _buildQuickStats(),

                      SizedBox(height: AppDimensions.spaceLG),

                      // Level progress section
                      _buildLevelProgress(),

                      SizedBox(height: AppDimensions.spaceLG),

                      // Foot distribution
                      _buildFootDistribution(),

                      SizedBox(height: AppDimensions.spaceLG),

                      // Zone breakdown
                      _buildZoneBreakdown(),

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
  Widget _buildHeroScore() {
    return Column(
      children: [
        // Score
        Text(
          '${widget.totalPoints}',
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
  Widget _buildQuickStats() {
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
                  label: 'GOALS',
                  value: '${widget.goalsScored}',
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              Expanded(
                child: _buildStatItem(
                  label: 'MISSED',
                  value: '${widget.missedShots}',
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
                  label: 'ACCURACY',
                  value: '${widget.accuracy.toStringAsFixed(1)}%',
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
                  value: _formatTime(widget.sessionDurationSeconds),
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
        if (state is UserProgressLoading) {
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

  // Foot distribution
  Widget _buildFootDistribution() {
    // Calculate shots per foot based on the drill structure
    // First half = right foot, second half = left foot
    final halfPoint = widget.maxAttempts ~/ 2;
    final rightFootAttempts = widget.totalAttempts <= halfPoint 
        ? widget.totalAttempts 
        : halfPoint;
    final leftFootAttempts = widget.totalAttempts > halfPoint 
        ? widget.totalAttempts - halfPoint 
        : 0;

    // Calculate goals and misses per foot proportionally
    // Since we don't track foot per shot, we estimate based on attempt distribution
    final totalGoals = widget.goalsScored;
    
    final rightFootGoals = widget.totalAttempts > 0 && rightFootAttempts > 0
        ? (totalGoals * (rightFootAttempts / widget.totalAttempts)).round()
        : 0;
    final leftFootGoals = widget.totalAttempts > 0 && leftFootAttempts > 0
        ? (totalGoals * (leftFootAttempts / widget.totalAttempts)).round()
        : 0;
    
    final rightFootMissed = rightFootAttempts - rightFootGoals;
    final leftFootMissed = leftFootAttempts - leftFootGoals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceXS),
          child: Row(
            children: [
              Icon(
                Icons.sports_soccer,
                size: 16,
                color: AppColors.goldMiddle.withValues(alpha: 0.6),
              ),
              SizedBox(width: AppDimensions.spaceXS),
              Text(
                'FOOT DISTRIBUTION',
                style: TextStyle(
                  fontSize: AppDimensions.textCaption - 2,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.4),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: AppDimensions.spaceSM),

        Container(
          padding: EdgeInsets.all(AppDimensions.spaceMD),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
            border: Border.all(
              color: AppColors.goldMiddle.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Right foot row
              _buildFootDistributionRow(
                label: 'Right Foot',
                attempts: rightFootAttempts,
                goals: rightFootGoals.round(),
                missed: rightFootMissed,
                totalAttempts: widget.totalAttempts,
                isActive: rightFootAttempts > 0,
              ),
              
              if (rightFootAttempts > 0 && leftFootAttempts > 0)
                Container(
                  margin: EdgeInsets.symmetric(vertical: AppDimensions.spaceXS),
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              
              // Left foot row
              _buildFootDistributionRow(
                label: 'Left Foot',
                attempts: leftFootAttempts,
                goals: leftFootGoals.round(),
                missed: leftFootMissed,
                totalAttempts: widget.totalAttempts,
                isActive: leftFootAttempts > 0,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFootDistributionRow({
    required String label,
    required int attempts,
    required int goals,
    required int missed,
    required int totalAttempts,
    required bool isActive,
  }) {
    final percentage = totalAttempts > 0 
        ? (attempts / totalAttempts * 100).toStringAsFixed(0)
        : '0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive 
                        ? AppColors.goldMiddle 
                        : Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                SizedBox(width: AppDimensions.spaceXS),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppDimensions.textBody,
                    fontWeight: FontWeight.w500,
                    color: isActive 
                        ? Colors.white 
                        : Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
            Text(
              '$attempts shots ($percentage%)',
              style: TextStyle(
                fontSize: AppDimensions.textBody,
                fontWeight: FontWeight.w600,
                color: isActive 
                    ? AppColors.goldMiddle 
                    : Colors.white.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
        if (isActive && attempts > 0) ...[
          SizedBox(height: AppDimensions.spaceXS),
          Row(
            children: [
              Expanded(
                child: _buildFootStatChip(
                  label: 'Goals',
                  value: '$goals',
                  color: AppColors.goldMiddle,
                ),
              ),
              SizedBox(width: AppDimensions.spaceXS),
              Expanded(
                child: _buildFootStatChip(
                  label: 'Missed',
                  value: '$missed',
                  color: const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFootStatChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceXS,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Zone breakdown
  Widget _buildZoneBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceXS),
          child: Text(
            'ZONE BREAKDOWN',
            style: TextStyle(
              fontSize: AppDimensions.textCaption - 2,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.4),
              letterSpacing: 1.5,
            ),
          ),
        ),

        SizedBox(height: AppDimensions.spaceSM),

        ...widget.zoneBreakdown.entries.map((entry) {
          final zoneName = entry.key;
          final count = entry.value;
          final percentage = widget.totalAttempts > 0
              ? (count / widget.totalAttempts * 100).toStringAsFixed(0)
              : '0';

          Color zoneColor;
          String label;
          switch (zoneName) {
            case 'left':
              zoneColor = AppColors.goldMiddle;
              label = 'Left Panel';
              break;
            case 'center':
              zoneColor = Colors.blue;
              label = 'Center Net';
              break;
            case 'right':
              zoneColor = AppColors.goldMiddle;
              label = 'Right Panel';
              break;
            case 'missed':
              zoneColor = const Color(0xFFEF4444);
              label = 'Missed';
              break;
            default:
              zoneColor = Colors.white;
              label = zoneName;
          }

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
                color: zoneColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Zone name
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: AppDimensions.textBody,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                // Count
        Text(
          '$count',
          style: TextStyle(
                    fontSize: AppDimensions.textBody,
                    fontWeight: FontWeight.w600,
                    color: zoneColor,
                  ),
                ),
                SizedBox(width: AppDimensions.spaceXS),
                // Percentage
                Text(
                  '($percentage%)',
                  style: TextStyle(
                    fontSize: AppDimensions.textCaption,
                    color: Colors.white.withValues(alpha: 0.5),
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
                // Train again - start a new goal drill execution
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => GoalDrillExecutionScreen(
                      drillId: widget.drillId,
                      drillTitle: widget.drillTitle,
                      targetGoals: widget.targetGoals,
                      maxAttempts: widget.maxAttempts,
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
                // If not the last drill, return 'next_drill' to trigger next drill navigation
                // If last drill, return true to go back to session
                Navigator.of(context).pop(widget.isLastDrill ? true : 'next_drill');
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
