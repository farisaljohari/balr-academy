import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import '../../data/repositories/plans_repository_impl.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/entities/training_plan_day.dart';
import '../../domain/entities/plan_event.dart';
import '../bloc/plans_bloc.dart';
import '../bloc/plans_event.dart';
import '../bloc/plans_state.dart';
import '../widgets/plan_calendar_widget.dart';
import '../widgets/day_detail_sheet.dart';
import '../widgets/add_event_sheet.dart';
import 'plan_setup_screen.dart';
import 'plan_completed_screen.dart';
import 'plan_edit_screen.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlansBloc(
        repository: PlansRepositoryImpl(),
      )..add(const LoadActivePlan()),
      child: const _PlansScreenContent(),
    );
  }
}

class _PlansScreenContent extends StatelessWidget {
  const _PlansScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: BlocBuilder<PlansBloc, PlansState>(
          builder: (context, state) {
            if (state is PlansLoading) {
              return _buildShimmerLoading();
            }

            if (state is PlansCompleted) {
              return PlanCompletedScreen(
                plan: state.plan,
                summary: state.summary,
              );
            }

            if (state is PlansNoPlan) {
              return _buildNoPlan(context);
            }

            if (state is PlansError) {
              return _buildError(context, state.message);
            }

            if (state is PlansLoaded) {
              return _buildPlanView(context, state.plan);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Title shimmer
          Shimmer.fromColors(
            baseColor: const Color(0xFF1A1A1A),
            highlightColor: Colors.white.withValues(alpha: 0.1),
            child: Container(
              width: 120,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Calendar grid shimmer
          Shimmer.fromColors(
            baseColor: const Color(0xFF1A1A1A),
            highlightColor: Colors.white.withValues(alpha: 0.1),
            child: Container(
              height: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Upcoming cards shimmer
          ...List.generate(3, (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Shimmer.fromColors(
              baseColor: const Color(0xFF1A1A1A),
              highlightColor: Colors.white.withValues(alpha: 0.1),
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildNoPlan(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradientHorizontal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'NO TRAINING PLAN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a personalized training plan\nand start improving your game',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradientHorizontal,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: MaterialButton(
                  onPressed: () => _navigateToSetup(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'CREATE YOUR PLAN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Error: $message',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () =>
                context.read<PlansBloc>().add(const LoadActivePlan()),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanView(BuildContext context, TrainingPlan plan) {
    final days = plan.days ?? [];
    final events = plan.events ?? [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Upcoming training days (next 5 that are not completed and >= today)
    final upcomingDays = days
        .where((d) => !d.isCompleted && !d.date.isBefore(today))
        .take(5)
        .toList();

    return RefreshIndicator(
      color: AppColors.goldMiddle,
      backgroundColor: Colors.black,
      onRefresh: () async {
        context.read<PlansBloc>().add(const RefreshPlan());
        await context.read<PlansBloc>().stream.firstWhere(
              (s) => s is PlansLoaded || s is PlansError || s is PlansNoPlan,
            );
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // Header with progress
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MY PLAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${plan.durationDays} days \u00b7 ${plan.level}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Progress ring
                  if (plan.progress != null)
                    _ProgressBadge(progress: plan.progress!),
                  const SizedBox(width: 8),
                  // More options menu
                  GestureDetector(
                    onTap: () => _showPlanOptionsMenu(context, plan),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.more_horiz,
                        color: Colors.white.withValues(alpha: 0.6),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Calendar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PlanCalendarWidget(
                days: days,
                events: events,
                planStartDate: plan.startDate,
                planEndDate: plan.endDate,
                onDayTapped: (date) =>
                    _showDayDetail(context, date, days, events, plan),
              ),
            ),
          ),
          // Upcoming section header
          if (upcomingDays.isNotEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'UPCOMING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          // Upcoming training days
          if (upcomingDays.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final day = upcomingDays[index];
                    final dayDate = DateTime(
                        day.date.year, day.date.month, day.date.day);
                    final isLocked = dayDate.isAfter(today);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _UpcomingDayCard(
                        day: day,
                        isLocked: isLocked,
                        onTap: () => _showDayDetail(
                            context, day.date, days, events, plan),
                      ),
                    );
                  },
                  childCount: upcomingDays.length,
                ),
              ),
            ),
          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _navigateToSetup(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PlansBloc>(),
          child: const PlanSetupScreen(),
        ),
      ),
    );
    if (result == true) {
      // Plan was created, bloc state is already updated
    }
  }

  void _showPlanOptionsMenu(BuildContext context, TrainingPlan plan) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              // Edit Plan
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.goldMiddle.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.goldMiddle,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'EDIT PLAN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Change duration, days, or schedule',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToEdit(context, plan);
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(color: Color(0xFF2A2A2A), height: 1),
              ),
              // Cancel Plan
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF5350).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.cancel_outlined,
                    color: Color(0xFFEF5350),
                    size: 20,
                  ),
                ),
                title: const Text(
                  'CANCEL PLAN',
                  style: TextStyle(
                    color: Color(0xFFEF5350),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Remove your current training plan',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showCancelPlanDialog(context, plan.uuid);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToEdit(BuildContext context, TrainingPlan plan) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PlansBloc>(),
          child: PlanEditScreen(currentPlan: plan),
        ),
      ),
    );
    if (result == true) {
      // Plan was edited, bloc state is already updated
    }
  }

  void _showCancelPlanDialog(BuildContext context, String planId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'CANCEL PLAN',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel your current training plan? Your completed drill scores will be saved, but the plan will be removed.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 15,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Keep Plan',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<PlansBloc>().add(DeletePlan(planId));
            },
            child: const Text(
              'Cancel Plan',
              style: TextStyle(
                color: Color(0xFFEF5350),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDayDetail(
    BuildContext context,
    DateTime date,
    List<TrainingPlanDay> allDays,
    List<PlanEvent> allEvents,
    TrainingPlan plan,
  ) {
    final dayOnDate = allDays
        .where((d) =>
            d.date.year == date.year &&
            d.date.month == date.month &&
            d.date.day == date.day)
        .toList();
    final eventsOnDate = allEvents
        .where((e) =>
            e.date.year == date.year &&
            e.date.month == date.month &&
            e.date.day == date.day)
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<PlansBloc>(),
        child: DayDetailSheet(
          date: date,
          trainingDays: dayOnDate,
          events: eventsOnDate,
          planId: plan.uuid,
          onAddEvent: () {
            Navigator.pop(context);
            _showAddEvent(context, date);
          },
        ),
      ),
    );
  }

  void _showAddEvent(BuildContext context, DateTime date) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<PlansBloc>(),
        child: AddEventSheet(initialDate: date),
      ),
    );
  }
}

// ─── Progress badge ───

class _ProgressBadge extends StatelessWidget {
  final PlanProgress progress;

  const _ProgressBadge({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              value: progress.percentage / 100,
              strokeWidth: 3,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
            ),
          ),
          Text(
            '${progress.percentage}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Upcoming day card ───

class _UpcomingDayCard extends StatelessWidget {
  final TrainingPlanDay day;
  final VoidCallback onTap;
  final bool isLocked;

  const _UpcomingDayCard({
    required this.day,
    required this.onTap,
    this.isLocked = false,
  });

  static const _monthNames = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _dayNames = [
    '', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final sessionName = day.session?['name'] as String? ?? 'Training Session';
    final dateStr =
        '${_dayNames[day.date.weekday]}, ${_monthNames[day.date.month]} ${day.date.day}';

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isLocked ? 0.5 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: isLocked ? null : AppColors.goldGradientHorizontal,
                  color: isLocked ? Colors.white.withValues(alpha: 0.1) : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: isLocked
                      ? Icon(
                          Icons.lock,
                          color: Colors.white.withValues(alpha: 0.4),
                          size: 20,
                        )
                      : Text(
                          '${day.date.day}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sessionName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isLocked ? Icons.lock_outline : Icons.chevron_right,
                color: Colors.white.withValues(alpha: 0.3),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
