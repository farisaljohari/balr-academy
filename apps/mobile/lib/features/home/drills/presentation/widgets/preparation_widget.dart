import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/constants/app_dimensions.dart';
import 'package:hugeicons/hugeicons.dart';

class PreparationWidget extends StatelessWidget {
  final String drillTitle;
  final List<Map<String, dynamic>> equipment;

  const PreparationWidget({
    super.key,
    required this.drillTitle,
    required this.equipment,
  });

  // Same icon mapping as drill_detail_screen.dart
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
        return Icons.crop_free; // Goal frame icon
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppDimensions.spaceMD),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main icon with glow
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.goldMiddle.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
            child: Icon(
              Icons.fitness_center,
              size: AppDimensions.iconLarge,
              color: AppColors.goldMiddle,
            ),
          ),

          SizedBox(height: AppDimensions.spaceLG),

          // Drill title
          Text(
            drillTitle,
            style: const TextStyle(
              fontSize: AppDimensions.textTitle,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),

          if (equipment.isNotEmpty) ...[
            SizedBox(height: AppDimensions.spaceXL),

            // Equipment header - same as drill details
            Text(
              'YOU NEED',
              style: TextStyle(
                fontSize: AppDimensions.textBodySmall,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.7),
                letterSpacing: 1,
              ),
            ),

            SizedBox(height: AppDimensions.spaceMD),

            // Equipment items - same style as drill details
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: equipment.map((item) {
                final iconStr = item['icon']?.toString() ?? '';
                final quantity = item['quantity']?.toString() ?? '1';

                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceSM,
                    vertical: AppDimensions.spaceXS,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.goldStart.withOpacity(0.1),
                        AppColors.goldMiddle.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                    border: Border.all(
                      color: AppColors.goldMiddle.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      (iconStr == 'wallpaper' || iconStr == 'dashboard' || iconStr == '🧱')
                          ? CustomPaint(
                              size: const Size(24, 24),
                              painter: _WallIconPainter(),
                            )
                          : Icon(
                              _getIconFromString(iconStr),
                              color: AppColors.goldMiddle,
                              size: 24,
                            ),
                      const SizedBox(width: 4),
                      Text(
                        'x$quantity',
                        style: const TextStyle(
                          color: AppColors.whiteColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],

          SizedBox(height: AppDimensions.spaceXL),

          // Starting indicator with animation
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.goldMiddle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldMiddle.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppDimensions.spaceXS),
                    Text(
                      'Starting soon',
                      style: TextStyle(
                        fontSize: AppDimensions.textBodySmall,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.6),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Custom painter for wall icon (square with two vertical lines)
class _WallIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.goldMiddle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw outer square frame
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      const Radius.circular(1),
    );
    canvas.drawRRect(frameRect, paint);

    // Draw two vertical lines dividing the square into three equal sections
    final linePaint = Paint()
      ..color = AppColors.goldMiddle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // First vertical line (left third)
    final x1 = 2 + (size.width - 4) / 3;
    canvas.drawLine(
      Offset(x1, 2),
      Offset(x1, size.height - 2),
      linePaint,
    );

    // Second vertical line (right third)
    final x2 = 2 + 2 * (size.width - 4) / 3;
    canvas.drawLine(
      Offset(x2, 2),
      Offset(x2, size.height - 2),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
