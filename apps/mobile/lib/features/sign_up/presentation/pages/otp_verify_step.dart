import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_widgets.dart';

class OtpVerifyStep extends StatefulWidget {
  final TextEditingController otpController;
  final VoidCallback onResendPressed;
  final int resendSecondsLeft;
  final String email;

  const OtpVerifyStep({
    super.key,
    required this.otpController,
    required this.onResendPressed,
    required this.resendSecondsLeft,
    required this.email,
  });

  @override
  State<OtpVerifyStep> createState() => _OtpVerifyStepState();
}

class _OtpVerifyStepState extends State<OtpVerifyStep> {
  final FocusNode _otpFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _otpFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _otpFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "VERIFY YOUR EMAIL",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "We sent a 6-digit code to ${widget.email}",
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 24),
        buildModernInputField(
          context: context,
          label: "OTP Code",
          hintText: "Enter 6-digit code",
          focusNode: _otpFocus,
          controller: widget.otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(
              onPressed: widget.resendSecondsLeft == 0 ? widget.onResendPressed : null,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldMiddle,
                disabledForegroundColor: Colors.white38,
              ),
              child: Text(
                widget.resendSecondsLeft == 0
                    ? "Resend code"
                    : "Resend in ${widget.resendSecondsLeft}s",
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          "Tip: Check spam/junk if you can't find the code.",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
