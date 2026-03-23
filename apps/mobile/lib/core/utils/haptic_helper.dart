import 'package:flutter/services.dart';

class HapticHelper {
  // Light impact for subtle feedback
  static Future<void> light() async {
    await HapticFeedback.lightImpact();
  }

  // Medium impact for standard feedback
  static Future<void> medium() async {
    await HapticFeedback.mediumImpact();
  }

  // Heavy impact for strong feedback
  static Future<void> heavy() async {
    await HapticFeedback.heavyImpact();
  }

  // Success feedback
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.lightImpact();
  }

  // Error feedback
  static Future<void> error() async {
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.heavyImpact();
  }

  // Warning feedback
  static Future<void> warning() async {
    await HapticFeedback.mediumImpact();
  }

  // Selection feedback (for taps/buttons)
  static Future<void> selection() async {
    await HapticFeedback.selectionClick();
  }

  // Countdown tick feedback
  static Future<void> countdownTick() async {
    await HapticFeedback.mediumImpact();
  }

  // Final countdown (GO!)
  static Future<void> countdownGo() async {
    await HapticFeedback.heavyImpact();
  }
}
