import 'dart:convert';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';
import '../bloc/sessions_bloc.dart';
import '../bloc/sessions_event.dart';
import '../bloc/sessions_state.dart';
import '../../data/repositories/sessions_repository_impl.dart';
import '../../domain/entities/session_drill.dart';
import '../../../drills/presentation/pages/drill_detail_screen.dart';

class SessionDetailScreen extends StatelessWidget {
  final String sessionId;
  final String? planId;
  final String? planDayId;
  final List<String>? planCompletedDrillIds;

  const SessionDetailScreen({
    super.key,
    required this.sessionId,
    this.planId,
    this.planDayId,
    this.planCompletedDrillIds,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SessionsBloc(
        repository: SessionsRepositoryImpl(),
      )..add(LoadSessionDetail(sessionId)),
      child: _SessionDetailContent(
        sessionId: sessionId,
        planId: planId,
        planDayId: planDayId,
        planCompletedDrillIds: planCompletedDrillIds,
      ),
    );
  }
}

class _SessionDetailContent extends StatefulWidget {
  final String sessionId;
  final String? planId;
  final String? planDayId;
  final List<String>? planCompletedDrillIds;

  const _SessionDetailContent({
    required this.sessionId,
    this.planId,
    this.planDayId,
    this.planCompletedDrillIds,
  });

  @override
  State<_SessionDetailContent> createState() => _SessionDetailContentState();
}

class _SessionDetailContentState extends State<_SessionDetailContent> {
  late List<String> _planCompletedDrillIds;

  bool get _isPlanContext => widget.planDayId != null;

  @override
  void initState() {
    super.initState();
    _planCompletedDrillIds = List<String>.from(widget.planCompletedDrillIds ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SESSION DETAILS',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: BlocBuilder<SessionsBloc, SessionsState>(
        builder: (context, state) {
          if (state is SessionDetailLoading) {
            return ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: 5,
              itemBuilder: (context, index) => const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: _DrillListItemShimmerCard(),
              ),
            );
          }

          if (state is SessionDetailError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<SessionsBloc>().add(LoadSessionDetail(widget.sessionId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is SessionDetailLoaded) {
            final session = state.session;
            final drills = session.drills ?? [];
            final completedDrillIds = _isPlanContext ? _planCompletedDrillIds : session.completedDrillIds;

            return RefreshIndicator(
              color: AppColors.goldMiddle,
              backgroundColor: Colors.black,
              onRefresh: () async {
                context.read<SessionsBloc>().add(LoadSessionDetail(widget.sessionId));
                await context.read<SessionsBloc>().stream.firstWhere(
                  (s) => s is SessionDetailLoaded || s is SessionDetailError,
                );
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Text(
                        'Complete drills in order to unlock the next one',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final drillItem = drills[index];
                          final drill = drillItem.drill;
                          final isLocked = _isDrillLocked(
                            drillItem,
                            index,
                            completedDrillIds,
                            drills,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: SizedBox(
                              height: 160,
                              child: _DrillListItem(
                                drill: drill,
                                order: drillItem.order,
                                isLocked: isLocked,
                                isCompleted: completedDrillIds.contains(drillItem.drillId),
                                onTap: () async {
                                  if (!isLocked && drill != null) {
                                // Navigate to drill detail with drill data
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DrillDetailScreen(
                                      drillId: drillItem.drillId,
                                      title: drill['title'] as String? ?? 'Unknown',
                                      image: drill['image'] as String? ?? '',
                                      videoUrl: drill['videoUrl'] as String? ?? '',
                                      touches: drill['touches'] as String?,
                                      reps: drill['reps'] as String?,
                                      time: drill['time'] as String?,
                                      timeUnit: drill['timeUnit'] as String?,
                                      distanceMeters: drill['distanceMeters']?.toString(),
                                      distanceFeet: drill['distanceFeet']?.toString(),
                                      level: drill['level'] as String? ?? 'Beginner',
                                      improves: (drill['improves'] as List?)?.cast<String>() ?? [],
                                      equipment: (drill['equipment'] as List?)?.cast<Map<String, dynamic>>() ?? [],
                                      showTitle: drill['showTitle'] as bool? ?? true,
                                      drillType: drill['drillType'] as String?,
                                      timerPerRep: drill['timerPerRep'] as int?,
                                      breakTimeBetweenReps: drill['breakTimeBetweenReps'] as int?,
                                      drillSubtype: drill['drillSubtype'] as String?,
                                      numberOfShoots: drill['numberOfShoots'] as int?,
                                      targetGoals: drill['targetGoals'] as int?,
                                      sessionId: widget.sessionId,
                                      sessionDrillId: drillItem.drillId,
                                      currentDrillIndex: index,
                                      totalDrills: drills.length,
                                      planId: widget.planId,
                                      planDayId: widget.planDayId,
                                    ),
                                  ),
                                );

                                // Handle drill completion result
                                if (result == true || result == 'next_drill') {
                                  // Update plan completed drills for current drill
                                  if (_isPlanContext) {
                                    setState(() {
                                      if (!_planCompletedDrillIds.contains(drillItem.drillId)) {
                                        _planCompletedDrillIds.add(drillItem.drillId);
                                      }
                                    });
                                  }

                                  // Chain through next drills if requested
                                  var nextIndex = index + 1;
                                  var shouldContinue = result == 'next_drill';

                                  while (shouldContinue && nextIndex < drills.length && context.mounted) {
                                    final nextDrillItem = drills[nextIndex];
                                    final nextDrill = nextDrillItem.drill;
                                    if (nextDrill == null) break;

                                    final nextResult = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DrillDetailScreen(
                                          drillId: nextDrillItem.drillId,
                                          title: nextDrill['title'] as String? ?? 'Unknown',
                                          image: nextDrill['image'] as String? ?? '',
                                          videoUrl: nextDrill['videoUrl'] as String? ?? '',
                                          touches: nextDrill['touches'] as String?,
                                          reps: nextDrill['reps'] as String?,
                                          time: nextDrill['time'] as String?,
                                          timeUnit: nextDrill['timeUnit'] as String?,
                                          distanceMeters: nextDrill['distanceMeters']?.toString(),
                                          distanceFeet: nextDrill['distanceFeet']?.toString(),
                                          level: nextDrill['level'] as String? ?? 'Beginner',
                                          improves: (nextDrill['improves'] as List?)?.cast<String>() ?? [],
                                          equipment: (nextDrill['equipment'] as List?)?.cast<Map<String, dynamic>>() ?? [],
                                          showTitle: nextDrill['showTitle'] as bool? ?? true,
                                          drillType: nextDrill['drillType'] as String?,
                                          timerPerRep: nextDrill['timerPerRep'] as int?,
                                          breakTimeBetweenReps: nextDrill['breakTimeBetweenReps'] as int?,
                                          drillSubtype: nextDrill['drillSubtype'] as String?,
                                          numberOfShoots: nextDrill['numberOfShoots'] as int?,
                                          targetGoals: nextDrill['targetGoals'] as int?,
                                          sessionId: widget.sessionId,
                                          sessionDrillId: nextDrillItem.drillId,
                                          currentDrillIndex: nextIndex,
                                          totalDrills: drills.length,
                                          planId: widget.planId,
                                          planDayId: widget.planDayId,
                                        ),
                                      ),
                                    );

                                    // Update plan completed drills for chained drill
                                    if (nextResult == true || nextResult == 'next_drill') {
                                      if (_isPlanContext) {
                                        setState(() {
                                          if (!_planCompletedDrillIds.contains(nextDrillItem.drillId)) {
                                            _planCompletedDrillIds.add(nextDrillItem.drillId);
                                          }
                                        });
                                      }
                                    }

                                    shouldContinue = nextResult == 'next_drill';
                                    nextIndex++;
                                  }

                                  // Refresh session detail after entire chain completes
                                  if (context.mounted) {
                                    context.read<SessionsBloc>().add(LoadSessionDetail(widget.sessionId));
                                  }
                                }
                                  }
                                },
                              ),
                            ),
                          );
                        },
                        childCount: drills.length,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  bool _isDrillLocked(
    SessionDrill drill,
    int index,
    List<String> completedDrillIds,
    List<SessionDrill> drills,
  ) {
    // If this specific drill was already completed, it's unlocked
    if (completedDrillIds.contains(drill.drillId)) {
      return false;
    }

    // First drill (order=1) is always unlocked
    if (drill.order == 1) {
      return false;
    }

    // For drills with order > 1:
    // Unlock if user has completed at least (order - 1) drills
    // This ensures sequential progression even after reordering
    final requiredCompletions = drill.order - 1;
    final actualCompletions = completedDrillIds.length;

    return actualCompletions < requiredCompletions;
  }
}

class _DrillListItem extends StatelessWidget {
  final Map<String, dynamic>? drill;
  final int order;
  final bool isLocked;
  final bool isCompleted;
  final VoidCallback onTap;

  const _DrillListItem({
    required this.drill,
    required this.order,
    required this.isLocked,
    required this.isCompleted,
    required this.onTap,
  });

  bool _isNetwork(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  bool _isBase64(String path) => path.startsWith('data:image');

  Widget _buildImage(String img) {
    if (_isBase64(img)) {
      try {
        final base64String = img.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF1E1E1E),
          ),
        );
      } catch (e) {
        return Container(color: const Color(0xFF1E1E1E));
      }
    } else if (_isNetwork(img)) {
      return Image.network(
        img,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E1E1E),
        ),
      );
    } else {
      return Image.asset(
        img,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E1E1E),
        ),
      );
    }
  }

  IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'sports_soccer':
      case '⚽':
        return Icons.sports_soccer;
      case 'speed':
        return Icons.speed;
      case 'wallpaper':
      case 'dashboard':
      case '🧱':
        return Icons.border_all;
      case 'traffic':
      case '🚧':
        return HugeIcons.strokeRoundedCone01;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'flag':
      case 'gps_fixed':
      case 'goal':
      case 'goal_frame':
      case '🎯':
      case '🥅':
        return Icons.crop_free; // Goal frame icon (fallback, but we'll use CustomPaint)
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = drill?['title'] as String? ?? 'Unknown Drill';
    final image = drill?['image'] as String? ?? '';
    final equipment = (drill?['equipment'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final shouldShowTitle = drill?['showTitle'] as bool? ?? true;

    return Opacity(
      opacity: isLocked ? 0.6 : 1.0,
      child: GestureDetector(
        onTap: isLocked ? null : onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildImage(image),
              Container(color: Colors.black.withOpacity(0.3)),
              // Order badge overlay
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: isLocked
                        ? null
                        : AppColors.goldGradientHorizontal,
                    color: isLocked ? Colors.black.withOpacity(0.7) : null,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isLocked ? Colors.grey[600]! : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$order',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              // Lock icon overlay if locked
              if (isLocked)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock,
                      color: Colors.white70,
                      size: 20,
                    ),
                  ),
                ),
              // Completion checkmark overlay if completed
              if (isCompleted && !isLocked)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradientHorizontal,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldMiddle.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              // Category badge overlay (bottom right)
              if (drill?['categoryTitle'] != null && (drill?['categoryTitle'] as String).isNotEmpty)
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradientHorizontal,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      drill?['categoryTitle'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (shouldShowTitle)
                      Text(
                        title.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (shouldShowTitle && (equipment.isNotEmpty || (drill?['drillType'] == 'goal' && drill?['targetGoals'] != null && drill?['targetGoals'] > 0)))
                      const SizedBox(height: 6),
                    if (equipment.isNotEmpty || (drill?['drillType'] == 'goal' && drill?['targetGoals'] != null && drill?['targetGoals'] > 0))
                      Row(
                        children: [
                          ...equipment.map<Widget>((item) {
                            final iconStr = (item['icon'] ?? '').toString();
                            final quantity = (item['quantity'] ?? 1).toString();
                            final isWallIcon = iconStr == 'wallpaper' || iconStr == 'dashboard' || iconStr == '🧱';

                            return Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Row(
                                children: [
                                  isWallIcon
                                      ? CustomPaint(
                                          size: const Size(18, 18),
                                          painter: _WallIconPainter(),
                                        )
                                      : Icon(
                                          _getIconFromString(iconStr),
                                          size: 18,
                                          color: Colors.white70,
                                        ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'x$quantity',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          // Display target goals for goal drills
                          if (drill?['drillType'] == 'goal' && drill?['targetGoals'] != null && drill?['targetGoals'] > 0)
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Row(
                                children: [
                                  CustomPaint(
                                    size: const Size(18, 18),
                                    painter: _GoalFramePainter(),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'x${drill?['targetGoals']}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    if (isLocked) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Complete previous drill',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrillListItemShimmerCard extends StatelessWidget {
  const _DrillListItemShimmerCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Shimmer.fromColors(
          baseColor: const Color(0xFF1A1A1A),
          highlightColor: Colors.white.withValues(alpha: 0.1),
          period: const Duration(milliseconds: 1200),
          child: Container(
            color: const Color(0xFF1A1A1A),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Order badge placeholder (top-left)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Title + equipment placeholders (bottom-left)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 160,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(3, (i) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Container(
                            width: 40,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        )),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for wall icon (square with two vertical lines)
class _WallIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Draw outer square frame
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
      const Radius.circular(1),
    );
    canvas.drawRRect(frameRect, paint);

    // Draw two vertical lines dividing the square into three equal sections
    final linePaint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // First vertical line (left third)
    final x1 = 1.5 + (size.width - 3) / 3;
    canvas.drawLine(
      Offset(x1, 1.5),
      Offset(x1, size.height - 1.5),
      linePaint,
    );

    // Second vertical line (right third)
    final x2 = 1.5 + 2 * (size.width - 3) / 3;
    canvas.drawLine(
      Offset(x2, 1.5),
      Offset(x2, size.height - 1.5),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for goal frame icon
class _GoalFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Draw goal frame (rectangle with rounded corners) - tighter padding
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.2, 1.2, size.width - 2.4, size.height - 2.4),
      const Radius.circular(0.8),
    );
    canvas.drawRRect(frameRect, paint);

    // Draw net pattern (grid lines)
    final netPaint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    // Vertical net lines
    for (int i = 1; i < 4; i++) {
      final x = 1.2 + (size.width - 2.4) * i / 4;
      canvas.drawLine(
        Offset(x, 2.4),
        Offset(x, size.height - 2.4),
        netPaint,
      );
    }

    // Horizontal net lines
    for (int i = 1; i < 4; i++) {
      final y = 1.2 + (size.height - 2.4) * i / 4;
      canvas.drawLine(
        Offset(2.4, y),
        Offset(size.width - 2.4, y),
        netPaint,
      );
    }

    // Draw diagonal lines in top corners for depth
    final diagonalPaint = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    // Top-left diagonal
    canvas.drawLine(
      Offset(1.2, 1.2),
      Offset(3.6, 3.6),
      diagonalPaint,
    );
    // Top-right diagonal
    canvas.drawLine(
      Offset(size.width - 1.2, 1.2),
      Offset(size.width - 3.6, 3.6),
      diagonalPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

