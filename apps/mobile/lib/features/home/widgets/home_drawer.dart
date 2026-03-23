import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/auth/screens/intro_screen.dart';
import 'package:balr_mobile_app/services/auth/auth_service.dart';
import 'package:balr_mobile_app/services/notification_service.dart';
import 'package:flutter/material.dart';

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  bool _isLoggingOut = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradientVertical,
              ),
              child: Column(
                children: const [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 50, color: Colors.black),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "HELLO, PLAYER!",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.whiteColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildDrawerItem(Icons.home, "Home", context),
            _buildDrawerItem(Icons.sports_soccer, "My Drills", context),
            _buildDrawerItem(Icons.calendar_today, "Calendar", context),
            _buildDrawerItem(Icons.settings, "Settings", context),
            _buildDrawerItem(Icons.logout, "Logout", context),
          ],
        ),
      ),
    );
  }

  Future<void> _showLogoutConfirmation() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Logout',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Logout',
                style: TextStyle(color: AppColors.goldMiddle),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await _handleLogout();
    }
  }

  Future<void> _handleLogout() async {
    setState(() {
      _isLoggingOut = true;
    });

    try {
      print('🔐 Logging out...');

      // Unregister FCM token before logout and reset for next login
      final notificationService = NotificationService();
      await notificationService.unregisterTokenFromBackend();
      notificationService.reset();

      // Call logout API and clear tokens
      await AuthService.logout();

      print('✅ Logout successful');

      if (!mounted) return;

      // Navigate to intro screen and remove all previous routes
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const IntroScreen()),
        (route) => false,
      );
    } catch (e) {
      print('❌ Logout error: $e');
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to logout. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildDrawerItem(IconData icon, String title, BuildContext context) {
    final isLogout = title == "Logout";

    return ListTile(
      leading: _isLoggingOut && isLogout
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
              ),
            )
          : Icon(icon, color: AppColors.goldMiddle),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: _isLoggingOut
          ? null
          : () async {
              if (isLogout) {
                await _showLogoutConfirmation();
              } else {
                Navigator.pop(context);
              }
            },
      enabled: !_isLoggingOut,
    );
  }
}
