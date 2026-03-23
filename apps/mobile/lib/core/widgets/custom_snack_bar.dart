import 'package:flutter/material.dart';

class CustomSnackBar {
  CustomSnackBar._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void show(
    String message, {
    Color backgroundColor = Colors.red,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final snackBar = SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: backgroundColor,
      duration: duration,
      action: action,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
