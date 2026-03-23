import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';

class RepVerificationWidget extends StatefulWidget {
  final int repNumber;
  final int repTime;
  final Function(bool) onVerified;

  const RepVerificationWidget({
    super.key,
    required this.repNumber,
    required this.repTime,
    required this.onVerified,
  });

  @override
  State<RepVerificationWidget> createState() => _RepVerificationWidgetState();
}

class _RepVerificationWidgetState extends State<RepVerificationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    _rotateAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated check icon with gradient
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Transform.rotate(
                  angle: _rotateAnimation.value,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.goldMiddle.withOpacity(0.3),
                          AppColors.goldStart.withOpacity(0.1),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldMiddle.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradientHorizontal,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 60,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          SizedBox(height: AppDimensions.spaceMD),

          // Rep number - refined
          Text(
            'Rep ${widget.repNumber}',
            style: const TextStyle(
              fontSize: AppDimensions.textTitle,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),

          SizedBox(height: AppDimensions.spaceXS),

          // Time - subtle
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: Colors.white.withOpacity(AppDimensions.opacityTertiary),
              ),
              SizedBox(width: AppDimensions.spaceXS / 2),
              Text(
                _formatTime(widget.repTime),
                style: TextStyle(
                  fontSize: AppDimensions.textBodySmall,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(AppDimensions.opacitySecondary),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),

          SizedBox(height: AppDimensions.spaceXL),

          // Question - elegant
          Text(
            'Did you complete it correctly?',
            style: const TextStyle(
              fontSize: AppDimensions.textSubtitle,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: AppDimensions.spaceLG),

          // Buttons side by side - refined
          Row(
            children: [
              // No button
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => widget.onVerified(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: BorderSide(
                        color: const Color(0xFFEF4444).withOpacity(0.5),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                      ),
                    ),
                    child: const Text(
                      'No',
                      style: TextStyle(
                        fontSize: AppDimensions.textBody,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: AppDimensions.spaceSM),

              // Yes button with gold gradient
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.goldGradientHorizontal,
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppDimensions.radiusButton),
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: () => widget.onVerified(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                        ),
                      ),
                      child: const Text(
                        'Yes',
                        style: TextStyle(
                          fontSize: AppDimensions.textBody,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
