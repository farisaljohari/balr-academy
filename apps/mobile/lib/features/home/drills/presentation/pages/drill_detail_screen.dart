import 'dart:async';
import 'dart:convert';

import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/utils/cdn_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:video_player/video_player.dart';
import 'drill_execution_screen.dart';
import 'goal_drill_execution_screen.dart';

class DrillDetailScreen extends StatefulWidget {
  final String? drillId;
  final String title;
  final String image;
  final String videoUrl;
  final String? touches;
  final String? reps;
  final String? time;
  final String? timeUnit;
  final String? distanceMeters;
  final String? distanceFeet;
  final String level;
  final List<String> improves;
  final List<Map<String, dynamic>> equipment;
  final bool showTitle;
  final String? drillType;
  final int? timerPerRep;
  final int? breakTimeBetweenReps;
  final String? drillSubtype;
  final int? numberOfShoots; // Number of shoots/shots for goal drills
  final int?
  targetGoals; // Number of goals required to complete (for goal drills)
  final String? sessionId; // Session context
  final String? sessionDrillId; // Session drill ID
  final int? currentDrillIndex; // Current drill index in session (0-based)
  final int? totalDrills; // Total number of drills in session
  final String? planId; // Plan context
  final String? planDayId; // Plan day context

  const DrillDetailScreen({
    super.key,
    this.drillId,
    required this.title,
    required this.image,
    required this.videoUrl,
    this.touches,
    this.reps,
    this.time,
    this.timeUnit,
    this.distanceMeters,
    this.distanceFeet,
    required this.level,
    required this.improves,
    required this.equipment,
    this.showTitle = true,
    this.drillType,
    this.timerPerRep,
    this.breakTimeBetweenReps,
    this.drillSubtype,
    this.numberOfShoots,
    this.targetGoals,
    this.sessionId,
    this.sessionDrillId,
    this.currentDrillIndex,
    this.totalDrills,
    this.planId,
    this.planDayId,
  });

  @override
  State<DrillDetailScreen> createState() => _DrillDetailScreenState();
}

// Custom painter for wall icon (square with two vertical lines)
class _WallIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    // Draw outer square frame
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      const Radius.circular(1),
    );
    canvas.drawRRect(frameRect, paint);

    // Draw two vertical lines dividing the square into three equal sections
    final linePaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;

    // First vertical line (left third)
    final x1 = 2 + (size.width - 4) / 3;
    canvas.drawLine(Offset(x1, 2), Offset(x1, size.height - 2), linePaint);

    // Second vertical line (right third)
    final x2 = 2 + 2 * (size.width - 4) / 3;
    canvas.drawLine(Offset(x2, 2), Offset(x2, size.height - 2), linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for goal frame icon
class _GoalFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    // Draw goal frame (rectangle with rounded corners) - tighter padding
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
      const Radius.circular(1),
    );
    canvas.drawRRect(frameRect, paint);

    // Draw net pattern (grid lines)
    final netPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7;

    // Vertical net lines
    for (int i = 1; i < 4; i++) {
      final x = 1.5 + (size.width - 3) * i / 4;
      canvas.drawLine(Offset(x, 3), Offset(x, size.height - 3), netPaint);
    }

    // Horizontal net lines
    for (int i = 1; i < 4; i++) {
      final y = 1.5 + (size.height - 3) * i / 4;
      canvas.drawLine(Offset(3, y), Offset(size.width - 3, y), netPaint);
    }

    // Draw diagonal lines in top corners for depth
    final diagonalPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7;

    // Top-left diagonal
    canvas.drawLine(Offset(1.5, 1.5), Offset(4.5, 4.5), diagonalPaint);
    // Top-right diagonal
    canvas.drawLine(
      Offset(size.width - 1.5, 1.5),
      Offset(size.width - 4.5, 4.5),
      diagonalPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DrillDetailScreenState extends State<DrillDetailScreen> {
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  late VideoPlayerController _controller;
  bool _isDragging = false;
  bool _showControls = true;
  Timer? _hideTimer;

  void _startHideTimer() {
    _cancelHideTimer();
    if (_controller.value.isPlaying) {
      _hideTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  void _cancelHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = null;
  }

  void _toggleControls() {
    setState(() {
      if (!_showControls) {
        // If controls are hidden, show them
        _showControls = true;
      }
      // Restart the timer whether controls were visible or not
      _startHideTimer();
    });
  }

  void _openFullscreen() {
    final currentPosition = _controller.value.position;
    final wasPlaying = _controller.value.isPlaying;

    // Pause current video
    _controller.pause();
    _cancelHideTimer();

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (context) => _FullscreenVideoPlayer(
                  videoUrl:
                      widget.videoUrl.isNotEmpty
                          ? widget.videoUrl
                          : 'https://balrbucket.s3.us-west-1.amazonaws.com/IMG_4605+(1).mp4',
                  startPosition: currentPosition,
                  autoPlay: wasPlaying,
                ),
          ),
        )
        .then((_) {
          // Resume from the position when returning from fullscreen
          if (mounted && wasPlaying) {
            _controller.play();
          }
        });
  }

  @override
  void initState() {
    super.initState();

    // Use videoUrl from API if available, otherwise use default/fallback video
    final String videoUrlToUse =
        widget.videoUrl.isNotEmpty
            ? CdnHelper.getVideoUrl(widget.videoUrl)
            : 'https://balrbucket.s3.us-west-1.amazonaws.com/IMG_4605+(1).mp4';

    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrlToUse))
      ..initialize().then((_) {
        setState(() {});
      });
    _controller.addListener(_videoListener);
  }

  @override
  void dispose() {
    _cancelHideTimer();
    _controller.removeListener(_videoListener);
    // Pause video before disposing
    if (_controller.value.isInitialized && _controller.value.isPlaying) {
      _controller.pause();
    }
    _controller.dispose();
    super.dispose();
  }

  void _videoListener() {
    if (mounted) {
      setState(() {});
    }
  }

  // Format distance display (feet only)
  String _formatDistance(String feet) {
    try {
      final feetNum = double.tryParse(feet) ?? double.parse(feet);
      // Show as integer if it's a whole number, otherwise show one decimal
      if (feetNum == feetNum.roundToDouble()) {
        return '${feetNum.toInt()} ft';
      }
      return '${feetNum.toStringAsFixed(1)} ft';
    } catch (e) {
      return '$feet ft';
    }
  }

  // Check if a string is an emoji
  bool _isEmoji(String iconName) {
    return iconName.isNotEmpty &&
        iconName.runes.any(
          (rune) =>
              rune > 0x1F300 ||
              [
                '⚽',
                '🚧',
                '🧱',
                '⚡',
                '🎯',
                '🏃',
                '🥅',
                '🎮',
                '💨',
                '⚖️',
                '👟',
                '🤸',
              ].contains(iconName),
        );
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

  bool _isBase64(String path) => path.startsWith('data:image');

  Widget _buildThumbnail() {
    if (_isBase64(widget.image)) {
      try {
        final base64String = widget.image.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) => Container(
                color: Colors.black12,
                child: const Icon(Icons.image, color: Colors.white38, size: 60),
              ),
        );
      } catch (e) {
        return Container(
          color: Colors.black12,
          child: const Icon(Icons.image, color: Colors.white38, size: 60),
        );
      }
    } else if (widget.image.startsWith('assets/')) {
      return Image.asset(
        widget.image,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) => Container(
              color: Colors.black12,
              child: const Icon(Icons.image, color: Colors.white38, size: 60),
            ),
      );
    } else {
      return Image.network(
        widget.image,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) => Container(
              color: Colors.black12,
              child: const Icon(Icons.image, color: Colors.white38, size: 60),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Detect if device is a tablet/iPad
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final isTablet = shortestSide >= 600;
    final videoHeight = isTablet ? 400.0 : 250.0;

    // Responsive sizing based on device type
    final titleFontSize = isTablet ? 32.0 : 24.0;
    final sectionHeaderFontSize = isTablet ? 16.0 : 14.0;
    final statIconSize = isTablet ? 20.0 : 16.0;
    final statTextSize = isTablet ? 16.0 : 14.0;
    final chipTextSize = isTablet ? 15.0 : 13.0;
    final equipmentIconSize = isTablet ? 28.0 : 24.0;
    final equipmentTextSize = isTablet ? 18.0 : 16.0;
    final horizontalPadding = isTablet ? 24.0 : 16.0;
    final verticalSpacing = isTablet ? 24.0 : 20.0;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.whiteColor),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Video Section (fixed height)
            GestureDetector(
              onTap: _toggleControls,
              child: Container(
                height: videoHeight,
                width: double.infinity,
                color: Colors.black,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Video
                    if (_controller.value.isInitialized)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(0),
                        child: SizedBox(
                          width: double.infinity,
                          height: videoHeight,
                          child: FittedBox(
                            fit: BoxFit.cover,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: _controller.value.size.width,
                              height: _controller.value.size.height,
                              child: VideoPlayer(_controller),
                            ),
                          ),
                        ),
                      ),
                    if (_controller.value.isInitialized && _showControls)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.7),
                                Colors.black.withOpacity(0.0),
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(_controller.value.position),
                                    style: const TextStyle(
                                      color: AppColors.whiteColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(_controller.value.duration),
                                    style: const TextStyle(
                                      color: AppColors.whiteColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  thumbColor: AppColors.goldMiddle,
                                  activeTrackColor: AppColors.goldEnd,
                                  inactiveTrackColor: Colors.white24,
                                  overlayColor: AppColors.goldStart.withOpacity(
                                    0.2,
                                  ),
                                ),
                                child: Slider(
                                  min: 0,
                                  max:
                                      _controller.value.duration.inMilliseconds
                                          .toDouble(),
                                  value:
                                      _isDragging
                                          ? _controller
                                              .value
                                              .position
                                              .inMilliseconds
                                              .toDouble()
                                              .clamp(
                                                0.0,
                                                _controller
                                                    .value
                                                    .duration
                                                    .inMilliseconds
                                                    .toDouble(),
                                              )
                                          : _controller
                                              .value
                                              .position
                                              .inMilliseconds
                                              .toDouble(),
                                  onChangeStart: (_) {
                                    setState(() => _isDragging = true);
                                    _cancelHideTimer();
                                  },
                                  onChanged: (value) {
                                    final newPosition = Duration(
                                      milliseconds: value.toInt(),
                                    );
                                    _controller.seekTo(newPosition);
                                  },
                                  onChangeEnd: (_) {
                                    setState(() => _isDragging = false);
                                    _startHideTimer();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!_controller.value.isPlaying)
                      GestureDetector(
                        onTap: () {
                          if (_controller.value.isInitialized && mounted) {
                            setState(() {
                              _controller.play();
                              _showControls = true;
                              _startHideTimer();
                            });
                          }
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.goldGradientHorizontal,
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            size: 40,
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ),
                    if (_controller.value.isPlaying && _showControls)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            if (_controller.value.isInitialized && mounted) {
                              setState(() {
                                _controller.pause();
                                _showControls = true;
                                _cancelHideTimer();
                              });
                            }
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.goldGradientHorizontal,
                            ),
                            child: const Icon(
                              Icons.pause,
                              color: AppColors.whiteColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    // Fullscreen button
                    if (_controller.value.isInitialized && _showControls)
                      Positioned(
                        bottom: 8,
                        right: 3,
                        child: GestureDetector(
                          onTap: _openFullscreen,
                          child: Container(
                            width: 27,
                            height: 27,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withOpacity(0.6),
                            ),
                            child: const Icon(
                              Icons.fullscreen,
                              color: AppColors.whiteColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Content Section (fills remaining space)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: verticalSpacing * 1.5),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Center(
                        child: Text(
                          widget.title.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: AppColors.whiteColor,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          if (widget.touches != null &&
                              widget.touches!.isNotEmpty)
                            _imageIconText(
                              'assets/icons/football.png',
                              '${widget.touches} Touches',
                              statIconSize,
                              statTextSize,
                            ),
                          if (widget.reps != null && widget.reps!.isNotEmpty)
                            _iconText(
                              Icons.repeat,
                              '${widget.reps} Rep',
                              statIconSize,
                              statTextSize,
                            ),
                          if (widget.time != null && widget.time!.isNotEmpty)
                            _iconText(
                              Icons.timer,
                              '${widget.time} ${widget.timeUnit ?? 'min'}',
                              statIconSize,
                              statTextSize,
                            ),
                          if (widget.distanceFeet != null &&
                              widget.distanceFeet!.isNotEmpty &&
                              widget.distanceMeters != null &&
                              widget.distanceMeters!.isNotEmpty)
                            _iconText(
                              Icons.swap_vert,
                              _formatDistance(
                                widget.distanceFeet!,
                              ),
                              statIconSize,
                              statTextSize,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: verticalSpacing * 2),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Center(
                        child: Text(
                          "IMPROVES YOUR",
                          style: TextStyle(
                            color: AppColors.whiteColor,
                            fontSize: sectionHeaderFontSize,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 18),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children:
                            widget.improves
                                .map(
                                  (e) => Chip(
                                    label: Text(e),
                                    backgroundColor: AppColors.goldMiddle
                                        .withOpacity(0.2),
                                    labelStyle: TextStyle(
                                      color: AppColors.whiteColor,
                                      fontSize: chipTextSize,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                    SizedBox(height: verticalSpacing * 2),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Center(
                        child: Text(
                          "YOU NEED",
                          style: TextStyle(
                            color: AppColors.whiteColor,
                            fontSize: sectionHeaderFontSize,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        verticalSpacing,
                      ),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ...widget.equipment.map((item) {
                            final iconStr = item['icon']?.toString() ?? '';
                            final quantity =
                                item['quantity']?.toString() ?? '1';
                            final isWallIcon =
                                iconStr == 'wallpaper' ||
                                iconStr == 'dashboard' ||
                                iconStr == '🧱';

                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                isWallIcon
                                    ? CustomPaint(
                                      size: Size(
                                        equipmentIconSize,
                                        equipmentIconSize,
                                      ),
                                      painter: _WallIconPainter(),
                                    )
                                    : Icon(
                                      _getIconFromString(iconStr),
                                      color: AppColors.whiteColor,
                                      size: equipmentIconSize,
                                    ),
                                const SizedBox(width: 4),
                                Text(
                                  'x$quantity',
                                  style: TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: equipmentTextSize,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            );
                          }),
                          if (widget.drillType == 'goal' &&
                              widget.targetGoals != null &&
                              widget.targetGoals! > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomPaint(
                                  size: Size(
                                    equipmentIconSize,
                                    equipmentIconSize,
                                  ),
                                  painter: _GoalFramePainter(),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'x${widget.targetGoals}',
                                  style: TextStyle(
                                    color: AppColors.whiteColor,
                                    fontSize: equipmentTextSize,
                                    fontWeight: FontWeight.bold,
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
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 8),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.goldGradientHorizontal,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: ElevatedButton(
            onPressed: () async {
              // Check if this is a "goal" drill type
              if (widget.drillType == 'goal' && widget.drillId != null) {
                // Pause video before navigating
                if (_controller.value.isInitialized &&
                    _controller.value.isPlaying) {
                  _controller.pause();
                  _cancelHideTimer();
                }

                // Navigate to goal drill execution screen
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => GoalDrillExecutionScreen(
                          drillId: widget.drillId!,
                          drillTitle: widget.title,
                          targetGoals: int.tryParse(widget.reps ?? '10') ?? 10,
                          maxAttempts:
                              widget.numberOfShoots ??
                              10, // Use numberOfShoots from backend, default to 10
                          sessionId: widget.sessionId,
                          sessionDrillId: widget.sessionDrillId,
                          isLastDrill:
                              widget.currentDrillIndex != null &&
                                      widget.totalDrills != null
                                  ? widget.currentDrillIndex! >=
                                      widget.totalDrills! - 1
                                  : true,
                          planId: widget.planId,
                          planDayId: widget.planDayId,
                        ),
                  ),
                );

                // Handle result from drill execution
                if (result == 'back_to_drills' && mounted) {
                  // Pop detail screen to land on DrillsListScreen
                  Navigator.of(context).pop();
                } else if (result != null && widget.sessionId != null && mounted) {
                  if (result == 'next_drill') {
                    // Pop back to session detail with next_drill to trigger navigation there
                    Navigator.of(context).pop('next_drill');
                  } else {
                    // Normal completion - pop back with true
                    Navigator.of(context).pop(result);
                  }
                }
                return;
              }

              // Check if this is a "without_timer" or "with_timer" drill type
              if ((widget.drillType == 'without_timer' ||
                      widget.drillType == 'with_timer') &&
                  widget.reps != null) {
                // Parse reps
                final totalReps = int.tryParse(widget.reps ?? '0') ?? 0;
                if (totalReps > 0 && widget.drillId != null) {
                  // Pause video before navigating
                  if (_controller.value.isInitialized &&
                      _controller.value.isPlaying) {
                    _controller.pause();
                    _cancelHideTimer();
                  }

                  // Navigate to drill execution screen
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => DrillExecutionScreen(
                            drillId: widget.drillId!,
                            drillTitle: widget.title,
                            totalReps: totalReps,
                            breakTimeBetweenReps:
                                widget.breakTimeBetweenReps ?? 10,
                            equipment: widget.equipment,
                            drillSubtype: widget.drillSubtype,
                            timerPerRep:
                                widget.drillType == 'with_timer'
                                    ? widget.timerPerRep
                                    : null,
                            sessionId: widget.sessionId,
                            sessionDrillId: widget.sessionDrillId,
                            isLastDrill:
                                widget.currentDrillIndex != null &&
                                        widget.totalDrills != null
                                    ? widget.currentDrillIndex! >=
                                        widget.totalDrills! - 1
                                    : true,
                            planId: widget.planId,
                            planDayId: widget.planDayId,
                          ),
                    ),
                  );

                  // Handle result from drill execution
                  if (result == 'back_to_drills' && mounted) {
                    // Pop detail screen to land on DrillsListScreen
                    Navigator.of(context).pop();
                  } else if (result != null && widget.sessionId != null && mounted) {
                    if (result == 'next_drill') {
                      // Pop back to session detail with next_drill to trigger navigation there
                      Navigator.of(context).pop('next_drill');
                    } else {
                      // Normal completion - pop back with true
                      Navigator.of(context).pop(result);
                    }
                  }
                  return;
                }
              }

              // Default behavior: Play/pause video
              if (_controller.value.isInitialized && mounted) {
                setState(() {
                  if (_controller.value.isPlaying) {
                    _controller.pause();
                    _showControls = true;
                    _cancelHideTimer();
                  } else {
                    _controller.play();
                    _showControls = true;
                    _startHideTimer();
                  }
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "START TRAINING",
              style: const TextStyle(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconText(
    IconData icon,
    String text,
    double iconSize,
    double textSize,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: AppColors.whiteColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: AppColors.whiteColor, fontSize: textSize),
        ),
      ],
    );
  }

  Widget _svgIconText(String svgPath, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          svgPath,
          width: 16,
          height: 16,
          colorFilter: const ColorFilter.mode(
            AppColors.whiteColor,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: AppColors.whiteColor)),
      ],
    );
  }

  Widget _imageIconText(
    String imagePath,
    String text,
    double iconSize,
    double textSize,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          imagePath,
          width: iconSize,
          height: iconSize,
          color: AppColors.whiteColor,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: AppColors.whiteColor, fontSize: textSize),
        ),
      ],
    );
  }
}

// Fullscreen Video Player Widget
class _FullscreenVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final Duration startPosition;
  final bool autoPlay;

  const _FullscreenVideoPlayer({
    required this.videoUrl,
    required this.startPosition,
    this.autoPlay = false,
  });

  @override
  State<_FullscreenVideoPlayer> createState() => _FullscreenVideoPlayerState();
}

class _FullscreenVideoPlayerState extends State<_FullscreenVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isDragging = false;
  bool _showControls = true;

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  void initState() {
    super.initState();

    // Set fullscreen mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _controller = VideoPlayerController.networkUrl(
        Uri.parse(CdnHelper.getVideoUrl(widget.videoUrl)),
      )
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.seekTo(widget.startPosition);
          if (widget.autoPlay) {
            _controller.play();
          }
        }
      });

    _controller.addListener(_videoListener);
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();

    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    super.dispose();
  }

  void _videoListener() {
    if (mounted) setState(() {});
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video Player with tap detection
          GestureDetector(
            onTap: _toggleControls,
            behavior: HitTestBehavior.translucent,
            child: Container(
              color: Colors.transparent,
              child:
                  _controller.value.isInitialized
                      ? Center(
                        child: AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        ),
                      )
                      : const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.goldMiddle,
                        ),
                      ),
            ),
          ),

          // Controls Overlay
          if (_showControls && _controller.value.isInitialized)
            IgnorePointer(
              ignoring: false,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top bar with close button
                    SafeArea(
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),

                    // Center play/pause button
                    if (!_controller.value.isPlaying)
                      GestureDetector(
                        onTap: () {
                          if (mounted) {
                            setState(() => _controller.play());
                          }
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.goldGradientHorizontal,
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),

                    // Bottom controls
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Progress bar
                          Row(
                            children: [
                              Text(
                                _formatDuration(_controller.value.position),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    thumbColor: AppColors.goldMiddle,
                                    activeTrackColor: AppColors.goldEnd,
                                    inactiveTrackColor: Colors.white24,
                                    overlayColor: AppColors.goldStart
                                        .withOpacity(0.2),
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                  ),
                                  child: Slider(
                                    min: 0,
                                    max:
                                        _controller
                                            .value
                                            .duration
                                            .inMilliseconds
                                            .toDouble(),
                                    value:
                                        _isDragging
                                            ? _controller
                                                .value
                                                .position
                                                .inMilliseconds
                                                .toDouble()
                                                .clamp(
                                                  0.0,
                                                  _controller
                                                      .value
                                                      .duration
                                                      .inMilliseconds
                                                      .toDouble(),
                                                )
                                            : _controller
                                                .value
                                                .position
                                                .inMilliseconds
                                                .toDouble(),
                                    onChangeStart:
                                        (_) =>
                                            setState(() => _isDragging = true),
                                    onChanged: (value) {
                                      final newPosition = Duration(
                                        milliseconds: value.toInt(),
                                      );
                                      _controller.seekTo(newPosition);
                                    },
                                    onChangeEnd:
                                        (_) =>
                                            setState(() => _isDragging = false),
                                  ),
                                ),
                              ),
                              Text(
                                _formatDuration(_controller.value.duration),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),

                          // Play/Pause button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: Icon(
                                  _controller.value.isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 32,
                                ),
                                onPressed: () {
                                  if (mounted) {
                                    setState(() {
                                      _controller.value.isPlaying
                                          ? _controller.pause()
                                          : _controller.play();
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
