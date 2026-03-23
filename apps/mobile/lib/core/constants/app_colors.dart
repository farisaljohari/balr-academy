import 'package:flutter/material.dart';

class AppColors {
  static const Color goldStart = Color(0xFF826040); // Dark Goldenrod
  static const Color goldMiddle = Color(0xFFCE9F54); // Gold
  static const Color goldEnd = Color(0xFFDED2A0); // Lemon Chiffon
  static const Color primaryButton = Color(0xFF826040); // Dark Goldenrod
  static const Color whiteColor = Color(0xFFFFFFFF); // Dark Goldenrod
  static const Color textColor = Color(0xFF000000); // textColor
  static const Color errorColor = Color(0xFFD32F2F); // Red error color
  static const LinearGradient goldGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [goldStart, goldEnd, goldMiddle],
    stops: [0.0, 0.5, 1.0],
  );
  static const LinearGradient goldGradientHorizontal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldEnd, goldMiddle, goldStart],
    stops: [0.0, 0.5, 1.0],
  );
}
