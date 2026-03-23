import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/training_plan_day.dart';
import '../../domain/entities/plan_event.dart';

class PlanCalendarWidget extends StatefulWidget {
  final List<TrainingPlanDay> days;
  final List<PlanEvent> events;
  final DateTime planStartDate;
  final DateTime planEndDate;
  final ValueChanged<DateTime> onDayTapped;

  const PlanCalendarWidget({
    super.key,
    required this.days,
    required this.events,
    required this.planStartDate,
    required this.planEndDate,
    required this.onDayTapped,
  });

  @override
  State<PlanCalendarWidget> createState() => _PlanCalendarWidgetState();
}

class _PlanCalendarWidgetState extends State<PlanCalendarWidget> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildWeekdayLabels(),
          const SizedBox(height: 8),
          _buildDayGrid(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    const monthNames = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: _previousMonth,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
          ),
        ),
        Text(
          '${monthNames[_displayedMonth.month]} ${_displayedMonth.year}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        GestureDetector(
          onTap: _nextMonth,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekdayLabels() {
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildDayGrid() {
    final firstOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final startWeekday = firstOfMonth.weekday % 7; // 0=Sun

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final cells = <Widget>[];

    // Empty cells before the 1st
    for (int i = 0; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }

    // Day cells
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_displayedMonth.year, _displayedMonth.month, d);
      final isToday = date == today;

      // Find if this date has a training day
      final trainingDay = widget.days.where((td) =>
          td.date.year == date.year &&
          td.date.month == date.month &&
          td.date.day == date.day).toList();

      // Find if this date has events
      final hasEvent = widget.events.any((e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day);

      final hasTraining = trainingDay.isNotEmpty;
      final isCompleted = hasTraining && trainingDay.first.isCompleted;
      final isPast = date.isBefore(today) && !isCompleted && hasTraining;
      final isFuture = date.isAfter(today) && hasTraining && !isCompleted;

      cells.add(
        GestureDetector(
          onTap: () => widget.onDayTapped(date),
          child: _DayCell(
            day: d,
            isToday: isToday,
            hasTraining: hasTraining,
            isCompleted: isCompleted,
            isPastMissed: isPast,
            isFutureLocked: isFuture,
            hasEvent: hasEvent,
          ),
        ),
      );
    }

    // Calculate number of rows needed
    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    // Fill remaining cells
    while (cells.length < rows * 7) {
      cells.add(const SizedBox());
    }

    return Column(
      children: List.generate(rows, (row) {
        return Row(
          children: List.generate(7, (col) {
            return Expanded(child: cells[row * 7 + col]);
          }),
        );
      }),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool hasTraining;
  final bool isCompleted;
  final bool isPastMissed;
  final bool isFutureLocked;
  final bool hasEvent;

  const _DayCell({
    required this.day,
    required this.isToday,
    required this.hasTraining,
    required this.isCompleted,
    required this.isPastMissed,
    required this.isFutureLocked,
    required this.hasEvent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.all(1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: hasTraining && !isCompleted && !isPastMissed && !isFutureLocked
                  ? AppColors.goldGradientHorizontal
                  : null,
              color: isCompleted
                  ? const Color(0xFF2E7D32) // green
                  : isPastMissed
                      ? Colors.white.withValues(alpha: 0.1) // gray missed
                      : isFutureLocked
                          ? Colors.white.withValues(alpha: 0.08)
                          : null,
              border: isToday && !hasTraining
                  ? Border.all(color: AppColors.goldMiddle, width: 1.5)
                  : isFutureLocked
                      ? Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1)
                      : null,
            ),
            child: Center(
              child: isFutureLocked
                  ? Icon(
                      Icons.lock,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: 13,
                    )
                  : Text(
                      '$day',
                      style: TextStyle(
                        color: hasTraining || isToday
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.5),
                        fontSize: 13,
                        fontWeight: hasTraining || isToday
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
            ),
          ),
          // Event dot
          if (hasEvent)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 1),
              decoration: const BoxDecoration(
                color: Color(0xFF42A5F5), // blue
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
