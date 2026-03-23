import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';

class FootIndicatorWidget extends StatelessWidget {
  final String? footType; // "left", "right", "both", or null

  const FootIndicatorWidget({
    super.key,
    this.footType,
  });

  @override
  Widget build(BuildContext context) {
    if (footType == null) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left foot badge
        _FootBadge(
          isActive: footType == 'left' || footType == 'both',
          label: 'L',
          isLeft: true,
        ),
        SizedBox(width: AppDimensions.spaceXS + 4), // 12px gap
        // Right foot badge
        _FootBadge(
          isActive: footType == 'right' || footType == 'both',
          label: 'R',
          isLeft: false,
        ),
      ],
    );
  }
}

class _FootBadge extends StatelessWidget {
  final bool isActive;
  final String label;
  final bool isLeft;

  const _FootBadge({
    required this.isActive,
    required this.label,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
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
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive
              ? AppColors.goldMiddle.withOpacity(0.5)
              : Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.goldMiddle.withOpacity(0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Opacity(
          opacity: isActive ? 1.0 : 0.3,
          child: Image.asset(
            isLeft ? 'assets/icons/left_foot.PNG' : 'assets/icons/right_foot.PNG',
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
