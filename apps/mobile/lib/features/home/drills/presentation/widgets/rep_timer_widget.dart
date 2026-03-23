import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';
import 'foot_indicator_widget.dart';

class RepTimerWidget extends StatefulWidget {
  final int currentRep;
  final int totalReps;
  final int elapsedSeconds;
  final bool canFinish;
  final int currentStreak;
  final VoidCallback onFinishPressed;
  final String? footType;
  final int? timerPerRep; // If set, this is countdown mode

  const RepTimerWidget({
    super.key,
    required this.currentRep,
    required this.totalReps,
    required this.elapsedSeconds,
    required this.canFinish,
    required this.currentStreak,
    required this.onFinishPressed,
    this.footType,
    this.timerPerRep,
  });

  @override
  State<RepTimerWidget> createState() => _RepTimerWidgetState();
}

class _RepTimerWidgetState extends State<RepTimerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Determine if we're in countdown mode and in the last 10 seconds
    final bool isCountdownUrgent = widget.timerPerRep != null && widget.elapsedSeconds <= 10;
    final Color timerColor = isCountdownUrgent ? const Color(0xFFFF3B30) : AppColors.goldMiddle;

    return Column(
      children: [
        SizedBox(height: AppDimensions.spaceLG),

        // Rep counter - all on one line
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Rep ',
              style: TextStyle(
                fontSize: AppDimensions.textBody,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(AppDimensions.opacityTertiary),
              ),
            ),
            Text(
              '${widget.currentRep}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.0,
              ),
            ),
            Text(
              ' of ${widget.totalReps}',
              style: TextStyle(
                fontSize: AppDimensions.textBody,
                fontWeight: FontWeight.w400,
                color: Colors.white.withOpacity(AppDimensions.opacityTertiary),
              ),
            ),
          ],
        ),

        const Spacer(),

        // 3D CIRCULAR TIMER - Main feature
        AnimatedBuilder(
          animation: _rotationController,
          builder: (context, child) {
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateX(0.1 * math.sin(_rotationController.value * 2 * math.pi))
                ..rotateY(0.1 * math.cos(_rotationController.value * 2 * math.pi)),
              alignment: Alignment.center,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    // Outer glow - red when urgent, gold otherwise
                    BoxShadow(
                      color: timerColor.withOpacity(0.4),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                    // Inner shadow for depth
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background circle with gradient
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF1A1A1A),
                            const Color(0xFF0D0D0D),
                          ],
                          stops: const [0.5, 1.0],
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 2,
                        ),
                      ),
                    ),

                    // Circular progress indicator
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CustomPaint(
                        painter: _CircularTimerPainter(
                          progress: widget.timerPerRep != null
                              // Countdown mode: show progress from full to empty
                              ? (widget.timerPerRep! - widget.elapsedSeconds) / widget.timerPerRep!
                              // Count up mode: show progress within current minute
                              : (widget.elapsedSeconds % 60) / 60.0,
                          color: timerColor, // Use dynamic color (red when urgent)
                        ),
                      ),
                    ),

                    // Time display with 3D effect
                    Container(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'TIME',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.5),
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // 3D text effect
                          Stack(
                            children: [
                              // Shadow layer
                              Transform.translate(
                                offset: const Offset(2, 2),
                                child: Text(
                                  _formatTime(widget.elapsedSeconds),
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black.withOpacity(0.5),
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                              // Main text - red when urgent, gold otherwise
                              Text(
                                _formatTime(widget.elapsedSeconds),
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w700,
                                  color: timerColor,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                  shadows: [
                                    Shadow(
                                      color: timerColor,
                                      blurRadius: 20,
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

        // Foot indicators - positioned between timer and button
        if (widget.footType != null) ...[
          SizedBox(height: AppDimensions.spaceMD),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceLG),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left foot - bottom left
                _FootBadge(
                  isActive: widget.footType == 'left' || widget.footType == 'both',
                  isLeft: true,
                ),
                // Foot type label in the center
                Text(
                  widget.footType == 'left'
                      ? 'Left Foot Only'
                      : widget.footType == 'right'
                          ? 'Right Foot Only'
                          : 'Both Feet',
                  style: TextStyle(
                    fontSize: AppDimensions.textBodySmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldMiddle,
                    letterSpacing: 0.5,
                  ),
                ),
                // Right foot - bottom right
                _FootBadge(
                  isActive: widget.footType == 'right' || widget.footType == 'both',
                  isLeft: false,
                ),
              ],
            ),
          ),
        ],

        // Streak indicator
        if (widget.currentStreak > 0) ...[
          SizedBox(height: AppDimensions.spaceLG),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSM,
              vertical: AppDimensions.spaceXS,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35).withOpacity(0.2),
                  const Color(0xFFFF6B35).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFF6B35).withOpacity(0.4),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B35).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🔥',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(width: AppDimensions.spaceXS),
                Text(
                  '${widget.currentStreak} in a row',
                  style: const TextStyle(
                    fontSize: AppDimensions.textBodySmall,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF6B35),
                  ),
                ),
              ],
            ),
          ),
        ],

        const Spacer(),

        // 3D FINISH BUTTON
        Padding(
          padding: EdgeInsets.all(AppDimensions.spaceMD),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
              boxShadow: widget.canFinish
                  ? [
                      BoxShadow(
                        color: AppColors.goldMiddle.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppColors.goldMiddle.withOpacity(0.2),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ]
                  : null,
            ),
            child: SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: Container(
                decoration: BoxDecoration(
                  gradient: widget.canFinish ? AppColors.goldGradientHorizontal : null,
                  color: widget.canFinish ? null : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                ),
                child: ElevatedButton(
                  onPressed: widget.canFinish ? widget.onFinishPressed : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor:
                        widget.canFinish ? Colors.black : Colors.white.withOpacity(0.3),
                    disabledBackgroundColor: Colors.transparent,
                    disabledForegroundColor: Colors.white.withOpacity(0.3),
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                    ),
                  ),
                  child: Text(
                    widget.canFinish ? 'Finish Rep' : 'Keep going',
                    style: const TextStyle(
                      fontSize: AppDimensions.textBody,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Custom painter for circular progress
class _CircularTimerPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CircularTimerPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Background track
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc with gradient effect
    final progressPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          color,
          color.withOpacity(0.6),
        ],
        stops: const [0.0, 1.0],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );

    // Glowing dot at progress end
    if (progress > 0) {
      final angle = -math.pi / 2 + (2 * math.pi * progress);
      final dotX = center.dx + radius * math.cos(angle);
      final dotY = center.dy + radius * math.sin(angle);

      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      canvas.drawCircle(Offset(dotX, dotY), 8, glowPaint);

      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dotX, dotY), 6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_CircularTimerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Foot badge widget for individual foot indicators
class _FootBadge extends StatelessWidget {
  final bool isActive;
  final bool isLeft;

  const _FootBadge({
    required this.isActive,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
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
        borderRadius: BorderRadius.circular(30),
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
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Opacity(
          opacity: isActive ? 1.0 : 0.3,
          child: Image.asset(
            isLeft ? 'assets/icons/left_foot.PNG' : 'assets/icons/right_foot.PNG',
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
