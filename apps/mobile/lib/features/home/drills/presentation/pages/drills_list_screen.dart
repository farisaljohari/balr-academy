import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/home/providers/level_provider.dart';
import '../bloc/home_grid_bloc.dart';
import '../bloc/home_grid_event.dart';
import '../bloc/home_grid_state.dart';
import 'package:balr_mobile_app/core/widgets/new_badge.dart';
import 'drill_detail_screen.dart';

class DrillsListScreen extends StatelessWidget {
  final String mainId;
  final String categoryTitle;

  const DrillsListScreen({
    super.key,
    required this.mainId,
    required this.categoryTitle,
  });

  // Check if a string is an emoji
  bool _isEmoji(String iconName) {
    return iconName.isNotEmpty &&
           iconName.runes.any((rune) => rune > 0x1F300 ||
           ['⚽', '🚧', '🧱', '⚡', '🎯', '🏃', '🥅', '🎮', '💨', '⚖️', '👟', '🤸'].contains(iconName));
  }

  IconData _getIconFromString(String iconName) {
    // Handle both old emoji format and new icon name format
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
        return Icons.crop_free; // Goal frame icon
      default:
        return Icons.help_outline;
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final selectedLevel = context.watch<LevelProvider>().selectedLevel;

    return BlocProvider<HomeGridBloc>(
      create:
          (_) =>
              HomeGridBloc()..add(
                HomeGridLoadDrillsForMain(
                  mainId: mainId,
                  mainTitle: categoryTitle,
                ),
              ),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            categoryTitle.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: const BackButton(color: Colors.white),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<HomeGridBloc, HomeGridState>(
            buildWhen:
                (p, n) =>
                    p.drillsLoading != n.drillsLoading ||
                    p.drills != n.drills ||
                    p.currentMainId != n.currentMainId ||
                    p.isFailure != n.isFailure,
            builder: (context, state) {
              if (state.drillsLoading) {
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6, // Show 6 shimmer cards
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.2,
                  ),
                  itemBuilder: (context, index) {
                    return _DrillShimmerCard();
                  },
                );
              }

              if (state.isFailure && state.drills.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Failed to load drills.',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          context.read<HomeGridBloc>().add(
                            HomeGridLoadDrillsForMain(
                              mainId: mainId,
                              mainTitle: categoryTitle,
                            ),
                          );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state.drills.isEmpty) {
                return const Center(
                  child: Text(
                    'No drills yet for this category.',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              // Filter drills by level using global provider
              final filteredDrills = state.drills.where((drill) {
                final level = (drill['level'] ?? '').toString();
                return level == selectedLevel;
              }).toList();

              return filteredDrills.isEmpty
                  ? Center(
                      child: Text(
                        'No $selectedLevel drills yet.',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : RefreshIndicator(
                color: AppColors.goldMiddle,
                backgroundColor: Colors.black,
                onRefresh: () async {
                  final bloc = context.read<HomeGridBloc>();
                  bloc.add(
                    HomeGridLoadDrillsForMain(
                      mainId: mainId,
                      mainTitle: categoryTitle,
                    ),
                  );

                  // Wait for loading to complete
                  await bloc.stream.firstWhere(
                    (state) => !state.drillsLoading,
                  );
                },
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredDrills.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.2,
                  ),
                itemBuilder: (context, index) {
                  final drill = filteredDrills[index];
                  final List<dynamic> equipment = drill['equipment'] ?? [];
                  final String img = (drill['image'] ?? '').toString();
                  final bool shouldShowTitle = drill['showTitle'] == false ? false : true;

                  return GestureDetector(
                    onTap: () {
                      // Debug: Print drill data when opening detail
                      print('========== OPENING DRILL DETAIL ==========');
                      print('Drill Title: ${drill['title']}');
                      print('Show Title Raw: ${drill['showTitle']}');
                      print('Show Title Type: ${drill['showTitle'].runtimeType}');
                      print('Computed shouldShowTitle: $shouldShowTitle');
                      print('==========================================');

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => DrillDetailScreen(
                                drillId: drill['id'],
                                title: drill['title'],
                                image: drill['image'],
                                videoUrl: drill['videoUrl'] ?? '',
                                touches: drill['touches'],
                                reps: drill['reps'],
                                time: drill['time'],
                                timeUnit: drill['timeUnit'],
                                distanceMeters: drill['distanceMeters']?.toString(),
                                distanceFeet: drill['distanceFeet']?.toString(),
                                level: drill['level'] ?? 'Pro',
                                improves: List<String>.from(
                                  drill['improves'] ?? const [],
                                ),
                                equipment: List<Map<String, dynamic>>.from(
                                  drill['equipment'] ?? const [],
                                ),
                                showTitle: shouldShowTitle,
                                drillType: drill['drillType'],
                                timerPerRep: drill['timerPerRep'],
                                breakTimeBetweenReps: drill['breakTimeBetweenReps'] ?? 10,
                                drillSubtype: drill['drillSubtype'] ?? 'normal',
                                numberOfShoots: drill['numberOfShoots'],
                                targetGoals: drill['targetGoals'],
                              ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildImage(img),
                          Container(color: Colors.black.withOpacity(0.3)),
                          // NEW badge (top-right)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: NewBadge(
                              createdAt: (drill['createdAt'] ?? '').toString(),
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
                                    (drill['title'] ?? '').toString().toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                if (shouldShowTitle)
                                  const SizedBox(height: 6),
                                Row(
                                  children: [
                                    ...equipment.map<Widget>((item) {
                                      final iconStr = (item['icon'] ?? '').toString();
                                      final quantity = (item['quantity'] ?? 1).toString();
                                      final isWallIcon = iconStr == 'wallpaper' || iconStr == 'dashboard' || iconStr == '🧱';

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 12,
                                        ),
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
                                    if (drill['drillType'] == 'goal' && drill['targetGoals'] != null && drill['targetGoals'] > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            CustomPaint(
                                              size: const Size(18, 18),
                                              painter: _GoalFramePainter(),
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              'x${drill['targetGoals']}',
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
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              );
            },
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

// Shimmer skeleton for drill cards
class _DrillShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Shimmer.fromColors(
        baseColor: const Color(0xFF1A1A1A),
        highlightColor: Colors.white.withOpacity(0.1), // Normal shimmer color
        period: const Duration(milliseconds: 1200),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background shimmer
              Container(
                color: const Color(0xFF1A1A1A),
              ),
              // Content overlay
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title shimmer
                    Container(
                      width: double.infinity,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Equipment icons shimmer
                    Row(
                      children: List.generate(3, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Container(
                                width: 20,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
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
