import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

class GoalZoneWidget extends StatefulWidget {
  final Function(int points, String zoneName) onZoneTapped;

  const GoalZoneWidget({Key? key, required this.onZoneTapped})
    : super(key: key);

  @override
  State<GoalZoneWidget> createState() => _GoalZoneWidgetState();
}

class _GoalZoneWidgetState extends State<GoalZoneWidget>
    with SingleTickerProviderStateMixin {
  String? _lastTappedZone;
  late AnimationController _animationController;
  late Animation<double> _flashAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _flashAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleZoneTap(int points, String zoneName) {
    setState(() {
      _lastTappedZone = zoneName;
    });

    _animationController.forward(from: 0.0).then((_) {
      if (mounted) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            setState(() {
              _lastTappedZone = null;
            });
          }
        });
      }
    });

    widget.onZoneTapped(points, zoneName);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.92;
    final height = width * 0.65;

    // Calculate goal area (85% of canvas for wider goal)
    final goalAreaHeight = height * 0.75;
    final goalWidth = width * 0.85; // 85% width for wider goal
    final goalHeight = goalAreaHeight; // Full height to touch grass

    // Frame dimensions (from painter)
    const postWidth = 10.0; // Left post, right post, and top crossbar width
    const gap = 8.0; // Gap between frame and outside areas
    const topBoxHeight = gap * 4; // Height of the red top box

    // Center the goal horizontally
    final horizontalOffset = (width - goalWidth) / 2;

    // Goal frame starts directly below the red box (no margin)
    final goalFrameTop = topBoxHeight;

    // Goal zone dimensions (inside the frame)
    final goalZoneLeft = horizontalOffset + postWidth;
    final goalZoneTop = goalFrameTop + postWidth;
    final goalZoneWidth = goalWidth - (postWidth * 2);
    final goalZoneHeight = goalHeight - postWidth;

    return Center(
      child: AnimatedBuilder(
        animation: _flashAnimation,
        builder: (context, child) {
          return SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                // Main goal painter - wrapped in IgnorePointer to ensure it doesn't intercept taps
                IgnorePointer(
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: _RealisticGoalPainter(
                      activeTap: _lastTappedZone,
                      flashProgress: _flashAnimation.value,
                    ),
                  ),
                ),

                // Goal tap zones (inside frame) - positioned first so frame can override if needed
                Positioned(
                  top: goalZoneTop,
                  left: goalZoneLeft,
                  width: goalZoneWidth,
                  height: goalZoneHeight,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 25, // Left zone: 25% (gold zone - 2 points)
                        child: GestureDetector(
                          onTap: () => _handleZoneTap(2, 'left'),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                      Expanded(
                        flex: 50, // Center zone: 50% (1 point)
                        child: GestureDetector(
                          onTap: () => _handleZoneTap(1, 'center'),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                      Expanded(
                        flex: 25, // Right zone: 25% (gold zone - 2 points)
                        child: GestureDetector(
                          onTap: () => _handleZoneTap(2, 'right'),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                    ],
                  ),
                ),

                // Top box - transparent box at the very top, click = missed
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: topBoxHeight,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(
                      color: Colors.transparent,
                      width: width,
                      height: topBoxHeight,
                    ),
                  ),
                ),

                // Frame tap detectors (missed - 0 points) - positioned below red box
                // Left post
                Positioned(
                  top: goalFrameTop,
                  left: horizontalOffset,
                  width: postWidth,
                  height: goalHeight,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Right post
                Positioned(
                  top: goalFrameTop,
                  left: horizontalOffset + goalWidth - postWidth,
                  width: postWidth,
                  height: goalHeight,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Top crossbar
                Positioned(
                  top: goalFrameTop,
                  left: horizontalOffset + postWidth,
                  width: goalWidth - (postWidth * 2),
                  height: postWidth,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Outside areas with gap (missed - 0 points) - positioned LAST
                // Top left outside column (at top level, to the left of left post)
                Positioned(
                  top: goalFrameTop,
                  left: 0,
                  width: horizontalOffset - gap,
                  height: postWidth,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Top right outside column (at top level, to the right of right post)
                Positioned(
                  top: goalFrameTop,
                  left: horizontalOffset + goalWidth + gap,
                  right: 0,
                  height: postWidth,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Left outside (below top, to the left of left post)
                Positioned(
                  top: goalFrameTop + postWidth,
                  left: 0,
                  width: horizontalOffset - gap,
                  height: goalHeight - postWidth,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Right outside (below top, to the right of right post)
                Positioned(
                  top: goalFrameTop + postWidth,
                  left: horizontalOffset + goalWidth + gap,
                  right: 0,
                  height: goalHeight - postWidth,
                  child: GestureDetector(
                    onTap: () => _handleZoneTap(0, 'missed'),
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RealisticGoalPainter extends CustomPainter {
  final String? activeTap;
  final double flashProgress;

  _RealisticGoalPainter({this.activeTap, required this.flashProgress});

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate smaller goal dimensions (85% of canvas for wider goal)
    final canvasGoalAreaHeight = size.height * 0.75;
    final goalWidth = size.width * 0.85;
    final goalHeight = canvasGoalAreaHeight; // Full height to touch grass

    // Center the goal horizontally, position below red box
    final horizontalOffset = (size.width - goalWidth) / 2;
    const topBoxHeight = 32.0; // gap * 4
    final verticalOffset =
        topBoxHeight; // Start directly below red box (no margin)

    // 1. Draw out-of-bounds area indicator (grass removed)
    _drawOutArea(
      canvas,
      size,
      horizontalOffset,
      verticalOffset,
      goalWidth,
      goalHeight,
    );

    // Save canvas state and translate to goal position
    canvas.save();
    canvas.translate(horizontalOffset, verticalOffset);

    // 3. Draw goal background/interior (dark)
    _drawGoalInterior(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 3.5. Draw 3D back panel (receding into distance)
    _drawBackPanel(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 4. Draw colored zones
    _drawZones(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 5. Draw net pattern with 3D perspective
    _drawNet(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 6. Draw inner side-post beams (3D depth inside the goal)
    _drawInnerSideBeams(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 7. Draw goal posts and crossbar (on top)
    _drawGoalFrame(canvas, Size(goalWidth, goalHeight), goalHeight);

    // 8. Draw 3D side panels and top panel (frame thickness)
    _draw3DFramePanels(canvas, Size(goalWidth, goalHeight), goalHeight);

    // Restore canvas state
    canvas.restore();

    // 9. Draw gold line border at bottom of goal (wider than goal)
    // Account for the top box offset - goal frame bottom is at verticalOffset + goalHeight
    final goldLineExtension = 30.0; // Extend 30 pixels on each side
    final goldBottomLinePaint =
        Paint()
          ..color = AppColors.goldMiddle
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;

    final goalFrameBottom = verticalOffset + goalHeight;
    canvas.drawLine(
      Offset(horizontalOffset - goldLineExtension, goalFrameBottom),
      Offset(horizontalOffset + goalWidth + goldLineExtension, goalFrameBottom),
      goldBottomLinePaint,
    );
  }

  void _drawOutArea(
    Canvas canvas,
    Size size,
    double horizontalOffset,
    double verticalOffset,
    double goalWidth,
    double goalHeight,
  ) {
    // Enhanced semi-transparent overlay to indicate out-of-bounds area
    // Start from verticalOffset (below top box) to keep top area transparent
    final outAreaPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.black.withOpacity(0.4),
              Colors.black.withOpacity(0.35),
              Colors.black.withOpacity(0.3),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(
            Rect.fromLTWH(0, verticalOffset, horizontalOffset, goalHeight),
          );

    // Left out area with gradient (starts below top box)
    canvas.drawRect(
      Rect.fromLTWH(0, verticalOffset, horizontalOffset, goalHeight),
      outAreaPaint,
    );

    // Right out area with gradient (mirrored, starts below top box)
    final rightOutAreaPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Colors.black.withOpacity(0.4),
              Colors.black.withOpacity(0.35),
              Colors.black.withOpacity(0.3),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(
            Rect.fromLTWH(
              horizontalOffset + goalWidth,
              verticalOffset,
              horizontalOffset,
              goalHeight,
            ),
          );

    canvas.drawRect(
      Rect.fromLTWH(
        horizontalOffset + goalWidth,
        verticalOffset,
        horizontalOffset,
        goalHeight,
      ),
      rightOutAreaPaint,
    );

    // Enhanced border around the goal with subtle glow
    final borderShadowPaint =
        Paint()
          ..color = Colors.black.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final borderPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    // Left border with shadow (starts below top box)
    canvas.drawLine(
      Offset(horizontalOffset + 1, verticalOffset),
      Offset(horizontalOffset + 1, verticalOffset + goalHeight),
      borderShadowPaint,
    );
    canvas.drawLine(
      Offset(horizontalOffset, verticalOffset),
      Offset(horizontalOffset, verticalOffset + goalHeight),
      borderPaint,
    );

    // Right border with shadow (starts below top box)
    canvas.drawLine(
      Offset(horizontalOffset + goalWidth - 1, verticalOffset),
      Offset(horizontalOffset + goalWidth - 1, verticalOffset + goalHeight),
      borderShadowPaint,
    );
    canvas.drawLine(
      Offset(horizontalOffset + goalWidth, verticalOffset),
      Offset(horizontalOffset + goalWidth, verticalOffset + goalHeight),
      borderPaint,
    );
  }

  void _drawGoalInterior(Canvas canvas, Size size, double goalHeight) {
    // Modern, clean dark background (like FIFA/PES)
    final interiorPaint =
        Paint()
          ..shader = RadialGradient(
            center: Alignment.topCenter,
            radius: 1.0,
            colors: [
              const Color(0xFF1A1A1A), // Dark at opening
              const Color(0xFF0A0A0A), // Very dark
              const Color(0xFF000000), // Deepest black at back
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, size.width, goalHeight));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, goalHeight), interiorPaint);

    // Subtle top shadow for professional depth
    final topShadowPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.3), Colors.transparent],
            stops: const [0.0, 0.2],
          ).createShader(Rect.fromLTWH(0, 0, size.width, goalHeight * 0.2));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, goalHeight * 0.2),
      topShadowPaint,
    );
  }

  void _drawZones(Canvas canvas, Size size, double goalHeight) {
    // Left and right zones narrower (25% each), center zone wider (50%)
    final leftZone = Rect.fromLTWH(0, 0, size.width * 0.25, goalHeight);
    final rightZone = Rect.fromLTWH(
      size.width * 0.75,
      0,
      size.width * 0.25,
      goalHeight,
    );

    // Modern zone colors - subtle and professional using AppColors
    final leftPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.goldStart.withOpacity(0.25), // Subtle gold
              AppColors.goldEnd.withOpacity(0.2),
              AppColors.goldMiddle.withOpacity(0.18),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(leftZone);
    canvas.drawRect(leftZone, leftPaint);

    // Right zone
    final rightPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.goldStart.withOpacity(0.25), // Subtle gold
              AppColors.goldEnd.withOpacity(0.2),
              AppColors.goldMiddle.withOpacity(0.18),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(rightZone);
    canvas.drawRect(rightZone, rightPaint);

    // Clean, minimal zone dividers
    final dividerPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..strokeWidth = 1.0;

    // Left divider
    canvas.drawLine(
      Offset(size.width * 0.25, 0),
      Offset(size.width * 0.25, goalHeight),
      dividerPaint,
    );

    // Right divider
    canvas.drawLine(
      Offset(size.width * 0.75, 0),
      Offset(size.width * 0.75, goalHeight),
      dividerPaint,
    );

    // Active zone highlight - removed for cleaner look
  }

  void _drawNet(Canvas canvas, Size size, double goalHeight) {
    const spacing = 20.0; // Clean, professional spacing
    final depth = 35.0; // 3D depth

    // Modern net style - clean white lines
    final netPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.25)
          ..strokeWidth = 1.0;

    // Vertical net lines with subtle 3D perspective
    for (double x = spacing; x < size.width; x += spacing) {
      final progress = x / size.width;
      final perspectiveOffset = depth * 0.12 * (0.5 - progress).abs() * 2;

      final path = Path();
      path.moveTo(x, 0);

      // Create subtle curve for 3D effect
      for (double y = spacing / 2; y < goalHeight; y += spacing / 2) {
        final yProgress = y / goalHeight;
        final inwardOffset = perspectiveOffset * yProgress * 0.25;
        final sagAmount = 1.2 * math.sin(yProgress * math.pi);
        path.lineTo(x + inwardOffset, y + sagAmount);
      }
      path.lineTo(x + perspectiveOffset * 0.3, goalHeight);

      canvas.drawPath(path, netPaint);
    }

    // Horizontal net lines with realistic sag
    for (double y = spacing; y < goalHeight; y += spacing) {
      final yProgress = y / goalHeight;
      final sagAmount = 1.2 * math.sin(yProgress * math.pi);
      final perspectiveCurve = depth * 0.08 * yProgress;

      final path = Path();
      path.moveTo(0, y + sagAmount);

      // Create smooth curve
      for (double x = spacing / 2; x < size.width; x += spacing / 2) {
        final xProgress = x / size.width;
        final localSag = sagAmount * (1 - xProgress * 0.25);
        final localPerspective = perspectiveCurve * (0.5 - xProgress).abs() * 2;
        path.lineTo(x, y + localSag + localPerspective);
      }
      path.lineTo(size.width, y + sagAmount + perspectiveCurve);

      canvas.drawPath(path, netPaint);
    }

    // Subtle net knots at intersections (modern, minimal style)
    final knotPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.fill;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < goalHeight; y += spacing) {
        final xProgress = x / size.width;
        final yProgress = y / goalHeight;
        final sagAmount = 1.2 * math.sin(yProgress * math.pi);
        final perspectiveOffset =
            depth * 0.12 * (0.5 - xProgress).abs() * 2 * yProgress * 0.25;
        final knotX = x + perspectiveOffset;
        final knotY = y + sagAmount;

        // Small, clean knots
        canvas.drawCircle(Offset(knotX, knotY), 1.5, knotPaint);
      }
    }
  }

  void _drawInnerSideBeams(Canvas canvas, Size size, double goalHeight) {
    final postWidth = 11.0; // Match enhanced frame thickness
    final innerBeamWidth = postWidth * 0.35; // 35% of main post width

    // Perspective: top aligned with inside edge of post, bottom moves inward
    final topInset = postWidth; // Aligned with inside edge of crossbar
    final bottomInset =
        postWidth + 15.0; // Moves inward toward center for perspective

    // === LEFT INNER BEAM ===
    // Create trapezoidal path for perspective effect
    final leftInnerPath = Path();
    leftInnerPath.moveTo(topInset, postWidth); // Top left (at crossbar bottom)
    leftInnerPath.lineTo(topInset + innerBeamWidth, postWidth); // Top right
    leftInnerPath.lineTo(
      bottomInset + innerBeamWidth,
      goalHeight,
    ); // Bottom right (angled in)
    leftInnerPath.lineTo(bottomInset, goalHeight); // Bottom left (angled in)
    leftInnerPath.close();

    // Darker gradient for inner beam (inside the frame, less light)
    final leftInnerGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        const Color(0xFF666666), // Dark left edge
        const Color(0xFF999999), // Mid-dark
        const Color(0xFFBBBBBB), // Lighter center
        const Color(0xFF888888), // Mid-dark right
        const Color(0xFF666666), // Dark right edge
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final leftInnerPaint =
        Paint()
          ..shader = leftInnerGradient.createShader(
            Rect.fromLTWH(
              topInset,
              postWidth,
              innerBeamWidth,
              goalHeight - postWidth,
            ),
          );

    canvas.drawPath(leftInnerPath, leftInnerPaint);

    // Subtle highlight on inner beam (much less bright than outer post)
    final leftInnerHighlight =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.white.withOpacity(0.2),
              Colors.white.withOpacity(0.25),
              Colors.transparent,
            ],
            stops: const [0.0, 0.4, 0.5, 0.6],
          ).createShader(
            Rect.fromLTWH(
              topInset,
              postWidth,
              innerBeamWidth,
              goalHeight - postWidth,
            ),
          );

    canvas.drawPath(leftInnerPath, leftInnerHighlight);

    // Shadow on net where inner beam meets it (depth effect)
    final leftInnerShadow =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.4),
              Colors.black.withOpacity(0.25),
              Colors.transparent,
            ],
            stops: const [0.0, 0.02, 0.12, 0.25],
          ).createShader(
            Rect.fromLTWH(
              topInset + innerBeamWidth,
              postWidth,
              35,
              goalHeight - postWidth,
            ),
          );

    canvas.drawRect(
      Rect.fromLTWH(
        topInset + innerBeamWidth,
        postWidth,
        35,
        goalHeight - postWidth,
      ),
      leftInnerShadow,
    );

    // === RIGHT INNER BEAM ===
    // Create trapezoidal path for perspective effect
    final rightInnerPath = Path();
    rightInnerPath.moveTo(
      size.width - topInset - innerBeamWidth,
      postWidth,
    ); // Top left
    rightInnerPath.lineTo(
      size.width - topInset,
      postWidth,
    ); // Top right (at crossbar bottom)
    rightInnerPath.lineTo(
      size.width - bottomInset,
      goalHeight,
    ); // Bottom right (angled in)
    rightInnerPath.lineTo(
      size.width - bottomInset - innerBeamWidth,
      goalHeight,
    ); // Bottom left (angled in)
    rightInnerPath.close();

    // Darker gradient for inner beam (mirrored lighting)
    final rightInnerGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        const Color(0xFF666666), // Dark left edge
        const Color(0xFF888888), // Mid-dark left
        const Color(0xFFBBBBBB), // Lighter center
        const Color(0xFF999999), // Mid-dark
        const Color(0xFF666666), // Dark right edge
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final rightInnerPaint =
        Paint()
          ..shader = rightInnerGradient.createShader(
            Rect.fromLTWH(
              size.width - topInset - innerBeamWidth,
              postWidth,
              innerBeamWidth,
              goalHeight - postWidth,
            ),
          );

    canvas.drawPath(rightInnerPath, rightInnerPaint);

    // Subtle highlight on inner beam
    final rightInnerHighlight =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.white.withOpacity(0.25),
              Colors.white.withOpacity(0.2),
              Colors.transparent,
            ],
            stops: const [0.4, 0.5, 0.6, 1.0],
          ).createShader(
            Rect.fromLTWH(
              size.width - topInset - innerBeamWidth,
              postWidth,
              innerBeamWidth,
              goalHeight - postWidth,
            ),
          );

    canvas.drawPath(rightInnerPath, rightInnerHighlight);

    // Shadow on net where inner beam meets it (depth effect)
    final rightInnerShadow =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.4),
              Colors.black.withOpacity(0.25),
              Colors.transparent,
            ],
            stops: const [0.0, 0.02, 0.12, 0.25],
          ).createShader(
            Rect.fromLTWH(
              size.width - topInset - innerBeamWidth - 35,
              postWidth,
              35,
              goalHeight - postWidth,
            ),
          );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width - topInset - innerBeamWidth - 35,
        postWidth,
        35,
        goalHeight - postWidth,
      ),
      rightInnerShadow,
    );
  }

  void _drawGoalFrame(Canvas canvas, Size size, double goalHeight) {
    final postWidth = 10.0; // Modern, clean frame thickness

    // Professional shadow for depth (like FIFA/PES)
    final shadowPaint =
        Paint()
          ..color = Colors.black.withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Left post shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      shadowPaint,
    );

    // Right post shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - postWidth - 1, 1, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      shadowPaint,
    );

    // Crossbar shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, size.width - 2, postWidth),
        const Radius.circular(12),
      ),
      shadowPaint,
    );

    // === LEFT POST - Modern Professional Design ===
    final leftPostPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.white, // Pure white like real goals
              const Color(0xFFF5F5F5), // Slight shadow for depth
              Colors.white,
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, postWidth, goalHeight));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      leftPostPaint,
    );

    // Subtle 3D highlight (top-left edge)
    final leftPostHighlight =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white.withOpacity(0.6), Colors.transparent],
          ).createShader(
            Rect.fromLTWH(0, 0, postWidth * 0.4, goalHeight * 0.3),
          );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      leftPostHighlight,
    );

    // Inner shadow for depth
    final leftPostInnerShadow =
        Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(postWidth, 0),
      Offset(postWidth, goalHeight),
      leftPostInnerShadow,
    );

    // === RIGHT POST - Modern Professional Design ===
    final rightPostPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Colors.white, // Pure white like real goals
              const Color(0xFFF5F5F5), // Slight shadow for depth
              Colors.white,
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(
            Rect.fromLTWH(size.width - postWidth, 0, postWidth, goalHeight),
          );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - postWidth, 0, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      rightPostPaint,
    );

    // Subtle 3D highlight (top-right edge)
    final rightPostHighlight =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Colors.white.withOpacity(0.6), Colors.transparent],
          ).createShader(
            Rect.fromLTWH(
              size.width - postWidth * 0.4,
              0,
              postWidth * 0.4,
              goalHeight * 0.3,
            ),
          );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - postWidth, 0, postWidth, goalHeight),
        const Radius.circular(12),
      ),
      rightPostHighlight,
    );

    // Inner shadow for depth
    final rightPostInnerShadow =
        Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(size.width - postWidth, 0),
      Offset(size.width - postWidth, goalHeight),
      rightPostInnerShadow,
    );

    // === CROSSBAR - Modern Professional Design ===
    final crossbarPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white, // Pure white like real goals
              const Color(0xFFF5F5F5), // Slight shadow for depth
              Colors.white,
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, size.width, postWidth));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, postWidth),
        const Radius.circular(12),
      ),
      crossbarPaint,
    );

    // Subtle 3D highlight (top edge)
    final crossbarHighlight =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white.withOpacity(0.6), Colors.transparent],
          ).createShader(
            Rect.fromLTWH(0, 0, size.width * 0.4, postWidth * 0.5),
          );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, postWidth),
        const Radius.circular(12),
      ),
      crossbarHighlight,
    );

    // Inner shadow for depth
    final crossbarInnerShadow =
        Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(0, postWidth),
      Offset(size.width, postWidth),
      crossbarInnerShadow,
    );
  }

  void _drawBackPanel(Canvas canvas, Size size, double goalHeight) {
    // Draw the back panel of the goal to show 3D depth
    // The back panel is smaller and recedes into the distance
    final depth = 35.0; // How deep the goal appears
    final backWidth = size.width - (depth * 0.6); // Back is narrower
    final backHeight = goalHeight - (depth * 0.4); // Back is shorter
    final backX = (size.width - backWidth) / 2; // Centered horizontally
    final backY = depth * 0.2; // Slightly down from top

    // Create trapezoid path for perspective
    final backPath = Path();
    // Top left (closer to viewer, wider)
    backPath.moveTo(backX, backY);
    // Top right
    backPath.lineTo(backX + backWidth, backY);
    // Bottom right (further back, narrower)
    backPath.lineTo(size.width - depth * 0.3, goalHeight - depth * 0.15);
    // Bottom left
    backPath.lineTo(depth * 0.3, goalHeight - depth * 0.15);
    backPath.close();

    // Dark gradient for back panel (very dark, receding)
    final backPanelPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF050505),
              const Color(0xFF000000),
              const Color(0xFF020202),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(backX, backY, backWidth, backHeight));

    canvas.drawPath(backPath, backPanelPaint);

    // Subtle net pattern on back panel (very faint)
    final backNetPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.08)
          ..strokeWidth = 0.8;

    const backNetSpacing = 25.0;
    for (
      double x = backX + backNetSpacing;
      x < backX + backWidth;
      x += backNetSpacing
    ) {
      final progress = (x - backX) / backWidth;
      final topY = backY + (depth * 0.2 * progress);
      final bottomY = goalHeight - depth * 0.15 - (depth * 0.15 * progress);
      canvas.drawLine(Offset(x, topY), Offset(x, bottomY), backNetPaint);
    }

    for (
      double y = backY + backNetSpacing;
      y < goalHeight - depth * 0.15;
      y += backNetSpacing
    ) {
      final progress = (y - backY) / (goalHeight - depth * 0.15 - backY);
      final leftX = backX + (depth * 0.3 * progress);
      final rightX = backX + backWidth - (depth * 0.3 * progress);
      canvas.drawLine(Offset(leftX, y), Offset(rightX, y), backNetPaint);
    }

    // Side panels connecting front to back (left and right)
    _drawSidePanel(canvas, size, goalHeight, depth, true); // Left
    _drawSidePanel(canvas, size, goalHeight, depth, false); // Right
  }

  void _drawSidePanel(
    Canvas canvas,
    Size size,
    double goalHeight,
    double depth,
    bool isLeft,
  ) {
    // Draw side panel showing the thickness of the goal frame
    final postWidth = 11.0;
    final sidePath = Path();

    if (isLeft) {
      // Left side panel
      sidePath.moveTo(postWidth, 0); // Top front
      sidePath.lineTo(postWidth, goalHeight); // Bottom front
      sidePath.lineTo(depth * 0.3, goalHeight - depth * 0.15); // Bottom back
      sidePath.lineTo(depth * 0.3, depth * 0.2); // Top back
      sidePath.close();
    } else {
      // Right side panel
      sidePath.moveTo(size.width - postWidth, 0); // Top front
      sidePath.lineTo(size.width - postWidth, goalHeight); // Bottom front
      sidePath.lineTo(
        size.width - depth * 0.3,
        goalHeight - depth * 0.15,
      ); // Bottom back
      sidePath.lineTo(size.width - depth * 0.3, depth * 0.2); // Top back
      sidePath.close();
    }

    // Dark metallic gradient for side panel
    final sidePanelPaint =
        Paint()
          ..shader = LinearGradient(
            begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
            end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
            colors: [
              const Color(0xFF707070), // Lighter at front
              const Color(0xFF404040), // Darker in middle
              const Color(0xFF202020), // Darkest at back
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(
            Rect.fromLTWH(
              isLeft ? 0 : size.width - depth * 0.3,
              0,
              depth * 0.3,
              goalHeight,
            ),
          );

    canvas.drawPath(sidePath, sidePanelPaint);

    // Subtle highlight on side panel edge
    final sideHighlightPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.15)
          ..strokeWidth = 1.0;

    if (isLeft) {
      canvas.drawLine(
        Offset(postWidth, 0),
        Offset(depth * 0.3, depth * 0.2),
        sideHighlightPaint,
      );
    } else {
      canvas.drawLine(
        Offset(size.width - postWidth, 0),
        Offset(size.width - depth * 0.3, depth * 0.2),
        sideHighlightPaint,
      );
    }
  }

  void _draw3DFramePanels(Canvas canvas, Size size, double goalHeight) {
    // Draw the thickness of the frame to show 3D depth
    final frameDepth = 8.0; // How thick the frame appears

    // Top panel (crossbar thickness)
    final topPanelPath = Path();
    topPanelPath.moveTo(0, 0); // Front left
    topPanelPath.lineTo(size.width, 0); // Front right
    topPanelPath.lineTo(
      size.width - frameDepth * 0.4,
      frameDepth * 0.3,
    ); // Back right
    topPanelPath.lineTo(frameDepth * 0.4, frameDepth * 0.3); // Back left
    topPanelPath.close();

    final topPanelPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFC0C0C0), // Lighter at front
              const Color(0xFF808080), // Darker at back
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, frameDepth * 0.3));

    canvas.drawPath(topPanelPath, topPanelPaint);

    // Left post side panel (showing thickness)
    final leftPostSidePath = Path();
    leftPostSidePath.moveTo(0, 0); // Top front
    leftPostSidePath.lineTo(0, goalHeight); // Bottom front
    leftPostSidePath.lineTo(
      -frameDepth * 0.5,
      goalHeight - frameDepth * 0.2,
    ); // Bottom back
    leftPostSidePath.lineTo(-frameDepth * 0.5, frameDepth * 0.3); // Top back
    leftPostSidePath.close();

    final leftPostSidePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              const Color(0xFFB0B0B0), // Lighter at front
              const Color(0xFF606060), // Darker at back
            ],
          ).createShader(
            Rect.fromLTWH(-frameDepth * 0.5, 0, frameDepth * 0.5, goalHeight),
          );

    canvas.drawPath(leftPostSidePath, leftPostSidePaint);

    // Right post side panel (showing thickness)
    final rightPostSidePath = Path();
    rightPostSidePath.moveTo(size.width, 0); // Top front
    rightPostSidePath.lineTo(size.width, goalHeight); // Bottom front
    rightPostSidePath.lineTo(
      size.width + frameDepth * 0.5,
      goalHeight - frameDepth * 0.2,
    ); // Bottom back
    rightPostSidePath.lineTo(
      size.width + frameDepth * 0.5,
      frameDepth * 0.3,
    ); // Top back
    rightPostSidePath.close();

    final rightPostSidePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFFB0B0B0), // Lighter at front
              const Color(0xFF606060), // Darker at back
            ],
          ).createShader(
            Rect.fromLTWH(size.width, 0, frameDepth * 0.5, goalHeight),
          );

    canvas.drawPath(rightPostSidePath, rightPostSidePaint);
  }

  void _drawLabels(Canvas canvas, Size size, double goalHeight) {
    // Left zone
    _drawZoneLabel(
      canvas,
      "2",
      Offset(size.width * 0.165, goalHeight * 0.5),
      AppColors.goldMiddle,
    );

    // Center zone
    _drawZoneLabel(
      canvas,
      "1",
      Offset(size.width * 0.5, goalHeight * 0.5),
      Colors.white,
    );

    // Right zone
    _drawZoneLabel(
      canvas,
      "2",
      Offset(size.width * 0.835, goalHeight * 0.5),
      AppColors.goldMiddle,
    );
  }

  void _drawZoneLabel(
    Canvas canvas,
    String text,
    Offset position,
    Color color,
  ) {
    final paragraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 52,
        fontWeight: FontWeight.w900,
      ),
    )..pushStyle(
      ui.TextStyle(
        color: color,
        shadows: [
          ui.Shadow(
            color: Colors.black.withOpacity(0.8),
            offset: const Offset(0, 3),
            blurRadius: 8,
          ),
          ui.Shadow(
            color: color.withOpacity(0.6),
            offset: const Offset(0, 0),
            blurRadius: 15,
          ),
        ],
      ),
    );

    paragraphBuilder.addText(text);

    final paragraph =
        paragraphBuilder.build()
          ..layout(const ui.ParagraphConstraints(width: 100));

    canvas.drawParagraph(paragraph, Offset(position.dx - 25, position.dy - 26));
  }

  void _drawFlashEffect(Canvas canvas, Size size, double goalHeight) {
    Offset? center;
    Rect? zone;

    if (activeTap == 'left') {
      center = Offset(size.width * 0.165, goalHeight * 0.5);
      zone = Rect.fromLTWH(0, 0, size.width * 0.33, goalHeight);
    } else if (activeTap == 'center') {
      center = Offset(size.width * 0.5, goalHeight * 0.5);
      zone = Rect.fromLTWH(size.width * 0.33, 0, size.width * 0.34, goalHeight);
    } else if (activeTap == 'right') {
      center = Offset(size.width * 0.835, goalHeight * 0.5);
      zone = Rect.fromLTWH(size.width * 0.67, 0, size.width * 0.33, goalHeight);
    }

    if (center != null && zone != null) {
      // Quick flash effect using AppColors
      final flashPaint =
          Paint()
            ..color = (activeTap == 'center'
                    ? Colors.white
                    : AppColors.goldMiddle)
                .withOpacity((1 - flashProgress * 2).clamp(0.0, 0.5));

      canvas.drawRect(zone, flashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RealisticGoalPainter oldDelegate) =>
      oldDelegate.activeTap != activeTap ||
      oldDelegate.flashProgress != flashProgress;
}
