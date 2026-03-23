import 'package:balr_mobile_app/features/auth/screens/intro_screen.dart';
import 'package:balr_mobile_app/features/home/screens/home_screen.dart';
import 'package:balr_mobile_app/services/auth/token_refresh_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Show splash for at least 3 seconds
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    if (kDebugMode) {
      print('🔐 Checking for existing authentication...');
    }

    // Check if user has a valid token
    final hasToken = await TokenRefreshService.hasValidToken();

    if (hasToken) {
      if (kDebugMode) {
        print('✅ Valid token found - Auto-logging in');
      }

      // Try to refresh the token to ensure it's still valid
      final refreshed = await TokenRefreshService.refreshTokens();

      if (refreshed != null) {
        if (kDebugMode) {
          print('✅ Token refreshed successfully - Navigating to home');
        }
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        if (kDebugMode) {
          print('❌ Token refresh failed - Navigating to intro');
        }
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const IntroScreen()),
        );
      }
    } else {
      if (kDebugMode) {
        print('ℹ️ No token found - Navigating to intro');
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const IntroScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image.asset(
          'assets/images/intro.gif',
          width: 400,
          height: 400,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
