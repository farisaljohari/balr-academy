import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/training_plan_day.dart';
import '../../domain/entities/plan_event.dart';
import '../bloc/plans_bloc.dart';
import '../bloc/plans_event.dart';
import '../../../sessions/presentation/pages/session_detail_screen.dart';

class DayDetailSheet extends StatelessWidget {
  final DateTime date;
  final List<TrainingPlanDay> trainingDays;
  final List<PlanEvent> events;
  final String planId;
  final VoidCallback onAddEvent;

  const DayDetailSheet({
    super.key,
    required this.date,
    required this.trainingDays,
    required this.events,
    required this.planId,
    required this.onAddEvent,
  });

  static const _monthNames = [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const _dayNames = [
    '', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${_dayNames[date.weekday]}, ${_monthNames[date.month]} ${date.day}';
    final hasContent = trainingDays.isNotEmpty || events.isNotEmpty;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateNorm = DateTime(date.year, date.month, date.day);
    final isFutureDay = dateNorm.isAfter(today);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Date header
          Text(
            dateStr.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Training session
          if (trainingDays.isNotEmpty) ...[
            ...trainingDays.map((day) => _TrainingDayTile(
                  day: day,
                  planId: planId,
                  isLocked: isFutureDay,
                )),
            if (isFutureDay)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.3)),
                    const SizedBox(width: 6),
                    Text(
                      'This session unlocks on the scheduled day',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
          // Events
          if (events.isNotEmpty) ...[
            Text(
              'Events',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ...events.map((event) => _EventTile(event: event)),
            const SizedBox(height: 12),
          ],
          // Empty state
          if (!hasContent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No sessions or events',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          // Add event button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onAddEvent,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Event'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.goldMiddle,
                side: BorderSide(color: AppColors.goldMiddle.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingDayTile extends StatelessWidget {
  final TrainingPlanDay day;
  final String planId;
  final bool isLocked;

  const _TrainingDayTile({
    required this.day,
    required this.planId,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final sessionName = day.session?['name'] as String? ?? 'Training Session';

    return GestureDetector(
      onTap: () {
        if (isLocked) return;
        if (!day.isCompleted && day.sessionId != null) {
          Navigator.pop(context); // Close the bottom sheet
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SessionDetailScreen(
                sessionId: day.sessionId!,
                planId: planId,
                planDayId: day.uuid,
                planCompletedDrillIds: day.completedDrillIds,
              ),
            ),
          ).then((_) {
            // Refresh plan data when returning from session detail
            if (context.mounted) {
              context.read<PlansBloc>().add(const RefreshPlan());
            }
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: day.isCompleted || isLocked
              ? null
              : AppColors.goldGradientHorizontal,
          color: day.isCompleted
              ? const Color(0xFF2E7D32)
              : isLocked
                  ? Colors.white.withValues(alpha: 0.06)
                  : null,
          borderRadius: BorderRadius.circular(12),
          border: isLocked
              ? Border.all(color: Colors.white.withValues(alpha: 0.1))
              : null,
        ),
        child: Row(
          children: [
            Icon(
              day.isCompleted
                  ? Icons.check_circle
                  : isLocked
                      ? Icons.lock
                      : Icons.play_circle_fill,
              color: isLocked
                  ? Colors.white.withValues(alpha: 0.3)
                  : Colors.white,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sessionName.toUpperCase(),
                    style: TextStyle(
                      color: isLocked
                          ? Colors.white.withValues(alpha: 0.4)
                          : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    day.isCompleted
                        ? 'Completed'
                        : isLocked
                            ? 'Upcoming · Day ${day.dayOrder}'
                            : 'Day ${day.dayOrder}',
                    style: TextStyle(
                      color: isLocked
                          ? Colors.white.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (!day.isCompleted && !isLocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Start Training',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 12),
                  ],
                ),
              ),
            if (isLocked)
              Icon(
                Icons.lock_outline,
                color: Colors.white.withValues(alpha: 0.2),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final PlanEvent event;

  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final eventColor = event.color != null
        ? Color(int.parse('0xFF${event.color!.replaceAll('#', '')}'))
        : const Color(0xFF42A5F5);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: eventColor, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (event.note != null && event.note!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    event.note!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              context.read<PlansBloc>().add(DeleteEvent(event.uuid));
              Navigator.pop(context);
            },
            child: Icon(
              Icons.close,
              color: Colors.white.withValues(alpha: 0.3),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
