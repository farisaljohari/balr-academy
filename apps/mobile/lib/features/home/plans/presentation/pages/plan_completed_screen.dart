import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/entities/plan_summary.dart';
import '../bloc/plans_bloc.dart';
import '../bloc/plans_event.dart';

class PlanCompletedScreen extends StatelessWidget {
  final TrainingPlan plan;
  final PlanSummary summary;

  const PlanCompletedScreen({
    super.key,
    required this.plan,
    required this.summary,
  });

  String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  static const _monthNames = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _dayNames = [
    '', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceMD),
        child: Column(
          children: [
            SizedBox(height: AppDimensions.spaceLG),
            _buildCelebrationHeader(),
            SizedBox(height: AppDimensions.spaceXL),
            _buildHeroScore(),
            SizedBox(height: AppDimensions.spaceLG),
            _buildCompletionRing(),
            SizedBox(height: AppDimensions.spaceLG),
            _buildQuickStats(),
            SizedBox(height: AppDimensions.spaceLG),
            _buildLevelProgression(),
            if (summary.completion.missedDays.isNotEmpty) ...[
              SizedBox(height: AppDimensions.spaceLG),
              _buildMissedDays(),
            ],
            SizedBox(height: AppDimensions.spaceXL),
            _buildActionButtons(context),
            SizedBox(height: AppDimensions.spaceLG),
          ],
        ),
      ),
    );
  }

  Widget _buildCelebrationHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.goldGradientHorizontal,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
        SizedBox(height: AppDimensions.spaceSM),
        const Text(
          'PLAN COMPLETED!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${summary.plan.level} \u00b7 ${summary.plan.durationDays} day plan',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroScore() {
    return Column(
      children: [
        Text(
          '${summary.performance.totalPointsEarned}',
          style: const TextStyle(
            fontSize: 96,
            fontWeight: FontWeight.w300,
            color: AppColors.goldMiddle,
            height: 1.0,
            letterSpacing: -2,
          ),
        ),
        SizedBox(height: AppDimensions.spaceXS),
        Text(
          'POINTS EARNED',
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

  Widget _buildCompletionRing() {
    final completion = summary.completion;
    final percentage = completion.completionPercentage / 100;

    return Container(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: percentage,
                    strokeWidth: 4,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      completion.completionPercentage == 100
                          ? const Color(0xFF4CAF50)
                          : AppColors.goldMiddle,
                    ),
                  ),
                ),
                Text(
                  '${completion.completionPercentage}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppDimensions.spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${completion.completedDays} of ${completion.totalDays} days completed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                if (completion.missedDays.isNotEmpty)
                  Text(
                    '${completion.missedDays.length} day${completion.missedDays.length > 1 ? 's' : ''} missed',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  )
                else
                  Text(
                    'All days completed!',
                    style: TextStyle(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final perf = summary.performance;
    return Container(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
      ),
      child: Column(
        children: [
          _buildStatRow(
            leftLabel: 'DRILLS COMPLETED',
            leftValue: '${perf.totalDrillsCompleted}',
            rightLabel: 'AVG ACCURACY',
            rightValue: '${perf.avgSuccessRate.toStringAsFixed(1)}%',
          ),
          _buildStatDividerH(),
          _buildStatRow(
            leftLabel: 'BEST STREAK',
            leftValue: '${perf.bestStreak}',
            rightLabel: 'TOTAL TIME',
            rightValue: _formatTime(perf.totalWorkoutTimeSeconds),
          ),
          _buildStatDividerH(),
          _buildStatRow(
            leftLabel: 'PERFECT DRILLS',
            leftValue: '${perf.perfectDrillsCount}',
            rightLabel: 'REPS COMPLETED',
            rightValue: '${perf.totalRepsCompleted}',
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({
    required String leftLabel,
    required String leftValue,
    required String rightLabel,
    required String rightValue,
  }) {
    return Row(
      children: [
        Expanded(child: _buildStatItem(label: leftLabel, value: leftValue)),
        Container(
          width: 1,
          height: 40,
          color: Colors.white.withValues(alpha: 0.1),
        ),
        Expanded(child: _buildStatItem(label: rightLabel, value: rightValue)),
      ],
    );
  }

  Widget _buildStatDividerH() {
    return Column(
      children: [
        SizedBox(height: AppDimensions.spaceSM),
        Container(
          height: 1,
          color: Colors.white.withValues(alpha: 0.1),
        ),
        SizedBox(height: AppDimensions.spaceSM),
      ],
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

  Widget _buildLevelProgression() {
    final prog = summary.progression;

    return Container(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
      ),
      child: Column(
        children: [
          if (prog.levelsGained > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldMiddle.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.goldMiddle.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                'LEVELED UP +${prog.levelsGained}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.goldMiddle,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            SizedBox(height: AppDimensions.spaceSM),
          ],
          Row(
            children: [
              Expanded(
                child: _buildLevelColumn(
                  title: 'BEFORE',
                  level: prog.levelBefore,
                  points: prog.pointsBefore,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: 20,
                ),
              ),
              Expanded(
                child: _buildLevelColumn(
                  title: 'AFTER',
                  level: prog.levelAfter,
                  points: prog.pointsAfter,
                  isHighlighted: prog.levelsGained > 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelColumn({
    required String title,
    required int level,
    required int points,
    bool isHighlighted = false,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppDimensions.textCaption - 2,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.4),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isHighlighted ? AppColors.goldGradientHorizontal : null,
            color: isHighlighted ? null : Colors.white.withValues(alpha: 0.08),
            border: isHighlighted
                ? null
                : Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
          ),
          child: Center(
            child: Text(
              '$level',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$points pts',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildMissedDays() {
    final missed = summary.completion.missedDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MISSED DAYS',
          style: TextStyle(
            fontSize: AppDimensions.textCaption - 2,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.4),
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: AppDimensions.spaceXS),
        ...missed.map((day) {
          final dateStr =
              '${_dayNames[day.date.weekday]}, ${_monthNames[day.date.month]} ${day.date.day}';
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.close_rounded,
                  color: const Color(0xFFEF4444).withValues(alpha: 0.6),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day ${day.dayOrder} - $dateStr',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        day.sessionName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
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
          height: AppDimensions.buttonHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.goldGradientHorizontal,
              borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
            ),
            child: MaterialButton(
              onPressed: () {
                context.read<PlansBloc>().add(const DismissCompletedPlan());
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
              ),
              child: const Text(
                'CREATE NEW PLAN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppDimensions.spaceXS),
        TextButton(
          onPressed: () {
            context.read<PlansBloc>().add(const DismissCompletedPlan());
          },
          child: Text(
            'Dismiss',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
