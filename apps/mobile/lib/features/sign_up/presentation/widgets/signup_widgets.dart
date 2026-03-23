import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';

Widget buildProgressBar(int currentStep, {int total = 4}) {
  final percent = ((currentStep + 1) / total).clamp(0.0, 1.0);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Step ${currentStep + 1} of $total",
        style: const TextStyle(color: Colors.white70),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 8,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              FractionallySizedBox(
                widthFactor: percent,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradientHorizontal,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget buildGoldGradientButton({
  required String text,
  required VoidCallback onPressed,
  bool loading = false,
}) {
  return SizedBox(
    height: 56,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.goldGradientVertical,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldMiddle.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
        ),
        onPressed: loading ? null : onPressed,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: loading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.textColor,
                    ),
                  ),
                )
              : Text(
                  text,
                  key: ValueKey(text),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColor,
                  ),
                ),
        ),
      ),
    ),
  );
}

Widget buildModernInputField({
  required BuildContext context,
  required String label,
  required String hintText,
  required FocusNode focusNode,
  required TextEditingController controller,
  bool readOnly = false,
  bool obscureText = false,
  Widget? suffixIcon,
  TextInputType? keyboardType,
  VoidCallback? onTap,
  List<TextInputFormatter>? inputFormatters,
  int? maxLength,
}) {
  return TextFormField(
    controller: controller,
    focusNode: focusNode,
    keyboardType: keyboardType,
    obscureText: obscureText,
    readOnly: readOnly,
    onTap: onTap,
    inputFormatters: inputFormatters,
    maxLength: maxLength,
    style: const TextStyle(color: AppColors.whiteColor, fontSize: 16),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: focusNode.hasFocus ? AppColors.goldMiddle : Colors.white70,
        fontWeight: FontWeight.w500,
      ),
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white38),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withOpacity(0.08),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.goldMiddle, width: 1.5),
      ),
      counterText: maxLength != null ? '' : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    ),
    cursorColor: AppColors.goldMiddle,
  );
}
