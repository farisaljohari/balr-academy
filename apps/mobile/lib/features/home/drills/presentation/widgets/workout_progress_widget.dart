import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';

class WorkoutProgressWidget extends StatelessWidget {
  final int currentRep;
  final int totalReps;

  const WorkoutProgressWidget({
    super.key,
    required this.currentRep,
    required this.totalReps,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Text indicator - refined
        Text(
          'Rep $currentRep of $totalReps',
          style: TextStyle(
            fontSize: AppDimensions.textCaption,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(AppDimensions.opacityTertiary),
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: AppDimensions.spaceXS),

        // Segmented progress bar - elegant
        Row(
          children: List.generate(totalReps, (index) {
            final repNumber = index + 1;
            final isCompleted = repNumber < currentRep;
            final isCurrent = repNumber == currentRep;

            Color segmentColor;
            if (isCompleted) {
              segmentColor = AppColors.goldMiddle;
            } else if (isCurrent) {
              segmentColor = Colors.white;
            } else {
              segmentColor = Colors.white.withOpacity(0.1);
            }

            return Expanded(
              child: Container(
                height: AppDimensions.progressBarHeight,
                margin: EdgeInsets.only(
                  right: index < totalReps - 1 ? 6 : 0,
                ),
                decoration: BoxDecoration(
                  color: segmentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
