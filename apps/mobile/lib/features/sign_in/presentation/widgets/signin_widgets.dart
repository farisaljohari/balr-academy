import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';

Widget buildFloatingLabelField({
  required BuildContext context,
  required String label,
  required String hintText,
  required FocusNode focusNode,
  required TextEditingController controller,
  bool obscureText = false,
  TextInputType? keyboardType,
  Widget? suffixIcon,
}) {
  final isFocused = focusNode.hasFocus;
  final hasText = controller.text.isNotEmpty;

  return Container(
    height: 65,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isFocused ? AppColors.goldMiddle : Colors.white.withOpacity(0.1),
        width: 1,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.translationValues(
                    0,
                    (isFocused || hasText) ? 0 : 12,
                    0,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color:
                          isFocused
                              ? AppColors.goldMiddle
                              : Colors.white.withOpacity(0.7),
                      fontSize: (isFocused || hasText) ? 12 : 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  cursorColor: AppColors.goldMiddle,
                  cursorHeight: 18,
                  cursorWidth: 2,
                  style: const TextStyle(color: AppColors.whiteColor, fontSize: 16),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: (isFocused || hasText) ? hintText : '',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.only(bottom: 4),
                  ),
                ),
              ],
            ),
          ),
          if (suffixIcon != null) suffixIcon,
        ],
      ),
    ),
  );
}

Widget buildGoldGradientButton({
  required BuildContext context,
  required String text,
  required VoidCallback onPressed,
  bool loading = false,
}) {
  return Container(
    width: double.infinity,
    height: 56,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
  );
}
