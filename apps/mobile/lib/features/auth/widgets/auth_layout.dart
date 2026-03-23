import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'auth_background.dart';

class AuthLayout extends StatelessWidget {
  final String title;
  final Widget child;
  final String imagePath;

  const AuthLayout({
    super.key,
    required this.title,
    required this.child,
    this.imagePath = 'assets/images/football_player2.png',
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuthBackground(
        child: Column(
          children: [
            // Top Player Image
            SizedBox(
              height: height * 0.35,
              child: Center(child: Image.asset(imagePath, fit: BoxFit.cover)),
            ),

            // Bottom White Card
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: SingleChildScrollView(
                    // <<< this scrolls only the fields inside
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        child, // your Signup/Login Form here
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
