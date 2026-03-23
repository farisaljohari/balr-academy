import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';

class BreakTimerWidget extends StatefulWidget {
  final int currentRep;
  final int totalReps;
  final int breakSecondsLeft;
  final int totalBreakTime;
  final String nextRepInfo;
  final VoidCallback? onSkip;
  final String? nextFootType;

  const BreakTimerWidget({
    super.key,
    required this.currentRep,
    required this.totalReps,
    required this.breakSecondsLeft,
    required this.totalBreakTime,
    required this.nextRepInfo,
    this.onSkip,
    this.nextFootType,
  });

  @override
  State<BreakTimerWidget> createState() => _BreakTimerWidgetState();
}

class _BreakTimerWidgetState extends State<BreakTimerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  String _getFootLabel(String footType) {
    switch (footType) {
      case 'left':
        return 'Left Foot';
      case 'right':
        return 'Right Foot';
      case 'both':
        return 'Both Feet';
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getTimerColor(int secondsLeft) {
    if (secondsLeft == 0) {
      return AppColors.goldMiddle; // Gold - GO!
    }
    if (secondsLeft <= 3) {
      return const Color(0xFFEF4444); // Red - urgent
    }
    return AppColors.goldMiddle; // Gold
  }

  @override
  Widget build(BuildContext context) {
    final timerColor = _getTimerColor(widget.breakSecondsLeft);
    final progress = widget.breakSecondsLeft / widget.totalBreakTime;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Simple header
        Text(
          'Rest',
          style: TextStyle(
            fontSize: AppDimensions.textBodySmall,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.5),
            letterSpacing: 2,
          ),
        ),

        SizedBox(height: AppDimensions.spaceLG),

        // Simple circular timer with gentle pulse
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: timerColor.withOpacity(0.3),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background circle
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1A1A1A),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                    ),

                    // Progress ring
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CustomPaint(
                        painter: _SimpleBreakPainter(
                          progress: progress,
                          color: timerColor,
                        ),
                      ),
                    ),

                    // Timer number or GO text
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.breakSecondsLeft > 0 ? '${widget.breakSecondsLeft}' : 'GO!',
                          style: TextStyle(
                            fontSize: widget.breakSecondsLeft > 0 ? 64 : 56,
                            fontWeight: FontWeight.w600,
                            color: timerColor,
                            fontFeatures: widget.breakSecondsLeft > 0 ? const [FontFeature.tabularFigures()] : null,
                            height: 1.0,
                            letterSpacing: widget.breakSecondsLeft == 0 ? 2 : 0,
                          ),
                        ),
                        if (widget.breakSecondsLeft > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            'sec',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        SizedBox(height: AppDimensions.spaceXL),

        // Next rep info
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.spaceLG),
          child: Column(
            children: [
              Text(
                'Next',
                style: TextStyle(
                  fontSize: AppDimensions.textCaption,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.5),
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: AppDimensions.spaceXS),
              Text(
                widget.nextRepInfo,
                style: const TextStyle(
                  fontSize: AppDimensions.textBody,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              if (widget.nextFootType != null) ...[
                SizedBox(height: AppDimensions.spaceXS),
                Text(
                  _getFootLabel(widget.nextFootType!),
                  style: TextStyle(
                    fontSize: AppDimensions.textBodySmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldMiddle,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Simple circular progress painter
class _SimpleBreakPainter extends CustomPainter {
  final double progress;
  final Color color;

  _SimpleBreakPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Background track
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SimpleBreakPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
