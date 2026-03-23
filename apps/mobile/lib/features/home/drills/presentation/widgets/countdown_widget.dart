import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';

class CountdownWidget extends StatefulWidget {
  final int secondsLeft;

  const CountdownWidget({
    super.key,
    required this.secondsLeft,
  });

  @override
  State<CountdownWidget> createState() => _CountdownWidgetState();
}

class _CountdownWidgetState extends State<CountdownWidget>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotateController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _rotateController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.8, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_scaleController);

    _rotateAnimation = Tween<double>(begin: 0, end: 1).animate(_rotateController);

    _scaleController.forward();
  }

  @override
  void didUpdateWidget(CountdownWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.secondsLeft != widget.secondsLeft) {
      _scaleController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGo = widget.secondsLeft == 0;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 3D Rotating countdown circle
          AnimatedBuilder(
            animation: Listenable.merge([_scaleAnimation, _rotateAnimation]),
            builder: (context, child) {
              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002) // perspective
                  ..rotateY(0.2 * math.sin(_rotateAnimation.value * 2 * math.pi))
                  ..rotateX(0.1 * math.cos(_rotateAnimation.value * 2 * math.pi))
                  ..scale(_scaleAnimation.value),
                alignment: Alignment.center,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      // Multiple layered shadows for 3D depth
                      BoxShadow(
                        color: AppColors.goldMiddle.withOpacity(0.6),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                      BoxShadow(
                        color: AppColors.goldMiddle.withOpacity(0.3),
                        blurRadius: 100,
                        spreadRadius: 20,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Outer ring with gradient
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.goldMiddle.withOpacity(0.3),
                              Colors.transparent,
                            ],
                            stops: const [0.7, 1.0],
                          ),
                        ),
                      ),

                      // Inner circle with 3D effect
                      Center(
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.goldGradientHorizontal,
                            boxShadow: [
                              // Inner shadow for depth
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 15,
                                offset: Offset(5, 5),
                                spreadRadius: -5,
                              ),
                              // Highlight
                              BoxShadow(
                                color: Colors.white10,
                                blurRadius: 10,
                                offset: Offset(-5, -5),
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                          child: Center(
                            child: widget.secondsLeft > 0
                                ? Stack(
                                    children: [
                                      // 3D text shadow
                                      Transform.translate(
                                        offset: const Offset(3, 3),
                                        child: Text(
                                          '${widget.secondsLeft}',
                                          style: TextStyle(
                                            fontSize: 120,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.black.withOpacity(0.4),
                                            height: 1.0,
                                          ),
                                        ),
                                      ),
                                      // Main text
                                      Text(
                                        '${widget.secondsLeft}',
                                        style: const TextStyle(
                                          fontSize: 120,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                          height: 1.0,
                                          shadows: [
                                            Shadow(
                                              color: Colors.white,
                                              blurRadius: 5,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : Stack(
                                    children: [
                                      // 3D text shadow
                                      Transform.translate(
                                        offset: const Offset(2, 2),
                                        child: Text(
                                          'GO',
                                          style: TextStyle(
                                            fontSize: 64,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.black.withOpacity(0.4),
                                            letterSpacing: 4,
                                          ),
                                        ),
                                      ),
                                      // Main text
                                      const Text(
                                        'GO',
                                        style: TextStyle(
                                          fontSize: 64,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                          letterSpacing: 4,
                                          shadows: [
                                            Shadow(
                                              color: Colors.white,
                                              blurRadius: 5,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          SizedBox(height: AppDimensions.spaceXL),

          // Subtle instruction with fade
          if (!isGo)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Text(
                    'Get ready',
                    style: TextStyle(
                      fontSize: AppDimensions.textBody,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(AppDimensions.opacityTertiary),
                      letterSpacing: 1,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
