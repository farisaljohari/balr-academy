import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';

/// A "NEW" badge shown on recently added content (drills, sessions).
/// Displays for [newDurationDays] days after creation (default: 7).
class NewBadge extends StatelessWidget {
  final String createdAt;
  final int newDurationDays;

  const NewBadge({
    super.key,
    required this.createdAt,
    this.newDurationDays = 4,
  });

  bool get isNew {
    if (createdAt.isEmpty) return false;
    try {
      final created = DateTime.parse(createdAt);
      final cutoff = DateTime.now().subtract(Duration(days: newDurationDays));
      return created.isAfter(cutoff);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isNew) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradientHorizontal,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldMiddle.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Text(
        'NEW',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
