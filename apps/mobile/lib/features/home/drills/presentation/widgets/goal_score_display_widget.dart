import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';

class GoalScoreDisplayWidget extends StatelessWidget {
  final int totalAttempts;
  final int goalsScored;
  final int missedShots;

  const GoalScoreDisplayWidget({
    Key? key,
    required this.totalAttempts,
    required this.goalsScored,
    required this.missedShots,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Goals and Missed display
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Goals scored
            _buildScoreCard(
              label: 'GOALS',
              value: goalsScored,
              color: AppColors.goldMiddle,
              icon: Icons.sports_soccer,
            ),

            // Missed shots
            _buildScoreCard(
              label: 'MISSED',
              value: missedShots,
              color: const Color(0xFFEF4444),
              icon: Icons.close,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreCard({
    required String label,
    required int value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Label
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(AppDimensions.opacitySecondary),
                  fontSize: AppDimensions.textCaption,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Value
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
