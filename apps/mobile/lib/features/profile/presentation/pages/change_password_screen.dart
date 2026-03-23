import 'dart:async';

import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  final _currentPasswordFocus = FocusNode();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _autoValidate = false;

  int _currentStep = 0; // 0 = password entry, 1 = OTP verification
  int _resendSecondsLeft = 0;
  bool _otpSent = false;
  Timer? _resendTimer;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = '';
  Color _passwordStrengthColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _currentPasswordFocus.addListener(() => setState(() {}));
    _newPasswordFocus.addListener(() => setState(() {}));
    _confirmPasswordFocus.addListener(() => setState(() {}));
    _newPasswordController.addListener(_updatePasswordStrength);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    _currentPasswordFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsLeft = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSecondsLeft <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendSecondsLeft = 0);
      } else {
        if (mounted) setState(() => _resendSecondsLeft--);
      }
    });
  }

  void _updatePasswordStrength() {
    final password = _newPasswordController.text;
    double strength = 0;

    if (password.isEmpty) {
      setState(() {
        _passwordStrength = 0;
        _passwordStrengthLabel = '';
        _passwordStrengthColor = Colors.transparent;
      });
      return;
    }

    if (password.length >= 8) strength += 0.2;
    if (password.length >= 12) strength += 0.1;
    if (RegExp(r'[a-z]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.2;

    strength = strength.clamp(0.0, 1.0);

    String label;
    Color color;
    if (strength < 0.3) {
      label = 'Weak';
      color = AppColors.errorColor;
    } else if (strength < 0.6) {
      label = 'Fair';
      color = AppColors.goldMiddle;
    } else if (strength < 0.8) {
      label = 'Good';
      color = AppColors.goldEnd;
    } else {
      label = 'Strong';
      color = AppColors.goldEnd;
    }

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthLabel = label;
      _passwordStrengthColor = color;
    });
  }

  String? _validateCurrentPassword(String? val) {
    if (val == null || val.isEmpty) {
      return 'Current password is required';
    }
    return null;
  }

  String? _validateNewPassword(String? val) {
    if (val == null || val.isEmpty) {
      return 'New password is required';
    }
    if (val.length < 8) {
      return 'Must be at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(val)) {
      return 'Must contain at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(val)) {
      return 'Must contain at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(val)) {
      return 'Must contain at least one number';
    }
    if (val == _currentPasswordController.text) {
      return 'New password must be different from current';
    }
    return null;
  }

  String? _validateConfirmPassword(String? val) {
    if (val == null || val.isEmpty) {
      return 'Please confirm your new password';
    }
    if (val != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _changePassword() async {
    if (_currentStep == 0) {
      // Step 0: Validate form and send OTP
      setState(() => _autoValidate = true);
      if (!_formKey.currentState!.validate()) return;

      // If OTP was already sent and cooldown is active, just go to OTP step
      if (_otpSent && _resendSecondsLeft > 0) {
        setState(() => _currentStep = 1);
        return;
      }

      setState(() => _isLoading = true);

      try {
        final httpService = HTTPService();
        await httpService.post(
          path: ApiEndpoints.changePasswordSendOtp,
          body: {'currentPassword': _currentPasswordController.text},
          expectedResponseModel: (data) => data,
        );

        if (!mounted) return;

        _otpSent = true;
        _otpController.clear();
        _startResendTimer();
        setState(() {
          _currentStep = 1;
          _isLoading = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        String errorMessage = 'Something went wrong. Please try again.';

        if (e is DioException) {
          final responseData = e.response?.data;
          if (responseData is Map<String, dynamic>) {
            final serverMessage = responseData['message']?.toString() ?? '';
            if (serverMessage.isNotEmpty) {
              errorMessage = serverMessage;
            }
          } else if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.connectionError) {
            errorMessage =
                'No internet connection. Please check and try again.';
          }
        }

        _showErrorSnackBar(errorMessage);
      }
    } else {
      // Step 1: Submit with OTP
      final otp = _otpController.text.trim();
      if (otp.isEmpty || otp.length != 6) {
        _showErrorSnackBar('Please enter the 6-digit verification code.');
        return;
      }

      setState(() => _isLoading = true);

      try {
        final httpService = HTTPService();
        await httpService.post(
          path: ApiEndpoints.changePassword,
          body: {
            'currentPassword': _currentPasswordController.text,
            'newPassword': _newPasswordController.text,
            'otpCode': otp,
          },
          expectedResponseModel: (data) => data,
        );

        if (!mounted) return;

        _showSuccessDialog();
      } catch (e) {
        if (!mounted) return;
        String errorMessage = 'Something went wrong. Please try again.';

        if (e is DioException) {
          final responseData = e.response?.data;
          if (responseData is Map<String, dynamic>) {
            final serverMessage = responseData['message']?.toString() ?? '';
            if (serverMessage.toLowerCase().contains('current password')) {
              errorMessage = 'The current password you entered is incorrect';
            } else if (serverMessage.isNotEmpty) {
              errorMessage = serverMessage;
            }
          } else if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.connectionError) {
            errorMessage =
                'No internet connection. Please check and try again.';
          }
        }

        _showErrorSnackBar(errorMessage);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resendOtp() async {
    if (_resendSecondsLeft > 0) return;

    setState(() => _isLoading = true);

    try {
      final httpService = HTTPService();
      await httpService.post(
        path: ApiEndpoints.changePasswordSendOtp,
        body: {'currentPassword': _currentPasswordController.text},
        expectedResponseModel: (data) => data,
      );

      if (!mounted) return;

      _otpController.clear();
      _startResendTimer();
      _showSuccessSnackBar('A new verification code has been sent.');
    } catch (e) {
      if (!mounted) return;
      String errorMessage = 'Failed to resend code. Please try again.';

      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final serverMessage = responseData['message']?.toString() ?? '';
          if (serverMessage.isNotEmpty) {
            errorMessage = serverMessage;
          }
        }
      }

      _showErrorSnackBar(errorMessage);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline,
                color: AppColors.whiteColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.whiteColor),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.goldMiddle,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.goldMiddle.withValues(alpha: 0.15),
              ),
              child: const Icon(Icons.check_circle,
                  color: AppColors.goldMiddle, size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Password Changed!',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your password has been updated successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.6),
                  fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradientVertical,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldMiddle.withValues(alpha: 0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                  child: const Text(
                    'DONE',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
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

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline,
                color: AppColors.whiteColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.whiteColor),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.goldMiddle),
          onPressed: () {
            if (_currentStep == 1) {
              setState(() {
                _currentStep = 0;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text(
          'CHANGE PASSWORD',
          style: TextStyle(
            color: AppColors.goldMiddle,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.goldMiddle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _currentStep == 0 ? _buildPasswordForm() : _buildOtpStep(),
        ),
      ),
    );
  }

  Widget _buildPasswordForm() {
    return Form(
      key: _formKey,
      autovalidateMode: _autoValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Security icon header
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.goldMiddle.withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.lock_outline,
                color: AppColors.goldMiddle,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Update Your Password',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Choose a strong password to keep\nyour account secure.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.54),
                  fontSize: 14),
            ),
          ),
          const SizedBox(height: 32),

          // Current Password
          _buildPasswordField(
            controller: _currentPasswordController,
            focusNode: _currentPasswordFocus,
            label: 'Current Password',
            hint: 'Enter your current password',
            obscure: _obscureCurrent,
            onToggle: () =>
                setState(() => _obscureCurrent = !_obscureCurrent),
            validator: _validateCurrentPassword,
          ),
          const SizedBox(height: 20),

          // New Password
          _buildPasswordField(
            controller: _newPasswordController,
            focusNode: _newPasswordFocus,
            label: 'New Password',
            hint: 'Enter your new password',
            obscure: _obscureNew,
            onToggle: () =>
                setState(() => _obscureNew = !_obscureNew),
            validator: _validateNewPassword,
          ),

          // Password strength indicator
          if (_newPasswordController.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _passwordStrength,
                      backgroundColor:
                          AppColors.whiteColor.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                          _passwordStrengthColor),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _passwordStrengthLabel,
                  style: TextStyle(
                    color: _passwordStrengthColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildRequirement(
              'At least 8 characters',
              _newPasswordController.text.length >= 8,
            ),
            _buildRequirement(
              'One uppercase letter (A-Z)',
              RegExp(r'[A-Z]').hasMatch(_newPasswordController.text),
            ),
            _buildRequirement(
              'One lowercase letter (a-z)',
              RegExp(r'[a-z]').hasMatch(_newPasswordController.text),
            ),
            _buildRequirement(
              'One number (0-9)',
              RegExp(r'[0-9]').hasMatch(_newPasswordController.text),
            ),
          ],

          const SizedBox(height: 20),

          // Confirm Password
          _buildPasswordField(
            controller: _confirmPasswordController,
            focusNode: _confirmPasswordFocus,
            label: 'Confirm New Password',
            hint: 'Re-enter your new password',
            obscure: _obscureConfirm,
            onToggle: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
            validator: _validateConfirmPassword,
          ),
          const SizedBox(height: 40),

          // Submit button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.goldGradientVertical,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldMiddle.withValues(alpha: 0.3),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _changePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.textColor),
                        ),
                      )
                    : const Text(
                        'UPDATE PASSWORD',
                        style: TextStyle(
                          color: AppColors.textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 20),

        // Verified user icon
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.goldMiddle.withValues(alpha: 0.12),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.goldMiddle,
              size: 36,
            ),
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Verify Your Identity',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        Text(
          'We sent a 6-digit code to your email\nto confirm the password change.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.whiteColor.withValues(alpha: 0.54),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),

        // OTP TextField
        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: const TextStyle(
            color: AppColors.whiteColor,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: 6,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: TextStyle(
              color: AppColors.whiteColor.withValues(alpha: 0.2),
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 6,
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: AppColors.whiteColor.withValues(alpha: 0.1), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.goldMiddle, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.errorColor, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.errorColor, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          ),
          cursorColor: AppColors.goldMiddle,
        ),
        const SizedBox(height: 20),

        // Resend button with countdown
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Didn't receive the code? ",
              style: TextStyle(
                color: AppColors.whiteColor.withValues(alpha: 0.54),
                fontSize: 14,
              ),
            ),
            GestureDetector(
              onTap: _resendSecondsLeft > 0 || _isLoading ? null : _resendOtp,
              child: Text(
                _resendSecondsLeft > 0
                    ? 'Resend in ${_resendSecondsLeft}s'
                    : 'Resend',
                style: TextStyle(
                  color: _resendSecondsLeft > 0
                      ? AppColors.whiteColor.withValues(alpha: 0.3)
                      : AppColors.goldMiddle,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Tip text
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.goldMiddle.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.goldMiddle.withValues(alpha: 0.7),
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Check spam/junk if you can't find the code.",
                  style: TextStyle(
                    color: AppColors.whiteColor.withValues(alpha: 0.54),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),

        // Verify & Update button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.goldGradientVertical,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldMiddle.withValues(alpha: 0.3),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.textColor),
                      ),
                    )
                  : const Text(
                      'VERIFY & UPDATE',
                      style: TextStyle(
                        color: AppColors.textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildRequirement(String text, bool met) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle : Icons.circle_outlined,
            color: met ? AppColors.goldMiddle : AppColors.whiteColor.withValues(alpha: 0.3),
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: met
                  ? AppColors.whiteColor.withValues(alpha: 0.7)
                  : AppColors.whiteColor.withValues(alpha: 0.38),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(color: AppColors.whiteColor, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: focusNode.hasFocus
              ? AppColors.goldMiddle
              : AppColors.whiteColor.withValues(alpha: 0.7),
          fontWeight: FontWeight.w500,
        ),
        hintText: hint,
        hintStyle:
            TextStyle(color: AppColors.whiteColor.withValues(alpha: 0.38)),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color: AppColors.whiteColor.withValues(alpha: 0.54),
            size: 20,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: AppColors.whiteColor.withValues(alpha: 0.08),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppColors.whiteColor.withValues(alpha: 0.1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.goldMiddle, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.errorColor, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.errorColor, fontSize: 12),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      ),
      cursorColor: AppColors.goldMiddle,
    );
  }
}
