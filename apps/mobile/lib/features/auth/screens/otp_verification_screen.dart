import 'package:flutter/material.dart';

// import '../../../core/widgets/custom_button.dart';
import '../widgets/auth_layout.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: "VERIFY OTP", // <<< REQUIRED
      child: Column(
        children: [
          TextFormField(
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'Enter OTP Code',
              labelStyle: TextStyle(fontSize: 14),
              counterText: "",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // CustomButton(
          //   text: "Verify",
          //   onPressed: () {
          //     Navigator.pushReplacement(
          //       context,
          //       MaterialPageRoute(builder: (_) => const HomeScreen()),
          //     );

          //     // Verify OTP Action
          //   },
          // ),
        ],
      ),
    );
  }
}
