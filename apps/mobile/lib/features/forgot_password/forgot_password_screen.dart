import 'dart:async';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_widgets.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _currentStep = 0;
  String _email = '';

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _otpFocus = FocusNode();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _isLoading = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // Resend timer
  int _resendSecondsLeft = 0;
  Timer? _resendTimer;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = '';
  Color _passwordStrengthColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => setState(() {}));
    _otpFocus.addListener(() => setState(() {}));
    _newPasswordFocus.addListener(() => setState(() {}));
    _confirmPasswordFocus.addListener(() => setState(() {}));
    _newPasswordController.addListener(_updatePasswordStrength);
    _emailController.addListener(() => setState(() {}));
    _otpController.addListener(() => setState(() {}));
    _confirmPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _otpFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _resendTimer?.cancel();
    super.dispose();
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

  void _startResendTimer() {
    _resendSecondsLeft = 60;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSecondsLeft <= 0) {
        timer.cancel();
      } else {
        setState(() => _resendSecondsLeft--);
      }
    });
  }

  bool get _isStepValid {
    switch (_currentStep) {
      case 0:
        final email = _emailController.text.trim();
        final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$');
        return email.isNotEmpty && emailRegex.hasMatch(email);
      case 1:
        return _otpController.text.trim().length == 6;
      case 2:
        final password = _newPasswordController.text;
        final confirm = _confirmPasswordController.text;
        return password.length >= 8 &&
            RegExp(r'[A-Z]').hasMatch(password) &&
            RegExp(r'[a-z]').hasMatch(password) &&
            RegExp(r'[0-9]').hasMatch(password) &&
            confirm == password;
      default:
        return false;
    }
  }

  // --- API Calls ---

  Future<void> _sendCode() async {
    // If OTP was already sent to the same email and cooldown is active, just navigate
    final newEmail = _emailController.text.trim();
    if (_email == newEmail && _resendSecondsLeft > 0) {
      setState(() => _currentStep = 1);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final httpService = HTTPService();
      await httpService.post(
        path: ApiEndpoints.sendOtp,
        body: {
          'email': newEmail,
          'type': 'PASSWORD',
        },
        expectedResponseModel: (data) => data,
      );

      if (!mounted) return;

      // Clear OTP field if email changed
      if (_email.isNotEmpty && _email != newEmail) {
        _otpController.clear();
      }
      _email = newEmail;
      _startResendTimer();
      setState(() => _currentStep = 1);
    } catch (e) {
      if (!mounted) return;
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    setState(() => _isLoading = true);

    try {
      final httpService = HTTPService();
      await httpService.post(
        path: ApiEndpoints.resetPassword,
        body: {
          'email': _email,
          'otpCode': _otpController.text.trim(),
          'newPassword': _newPasswordController.text,
        },
        expectedResponseModel: (data) => data,
      );

      if (!mounted) return;

      _showSuccessDialog();
    } catch (e) {
      if (!mounted) return;
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendCode() async {
    setState(() => _isLoading = true);

    try {
      final httpService = HTTPService();
      await httpService.post(
        path: ApiEndpoints.sendOtp,
        body: {
          'email': _email,
          'type': 'PASSWORD',
        },
        expectedResponseModel: (data) => data,
      );

      if (!mounted) return;

      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Verification code resent successfully.'),
          backgroundColor: AppColors.goldMiddle.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleError(Object e) {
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
        errorMessage = 'No internet connection. Please check and try again.';
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline,
                color: AppColors.whiteColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                errorMessage,
                style: const TextStyle(fontSize: 14, color: AppColors.whiteColor),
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
              'Password Reset!',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your password has been reset successfully. You can now log in with your new password.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.6),
                  fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: buildGoldGradientButton(
                text: 'DONE',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onBackPressed() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _onNextPressed() {
    if (_isLoading || !_isStepValid) return;

    switch (_currentStep) {
      case 0:
        _sendCode();
        break;
      case 1:
        setState(() => _currentStep = 2);
        break;
      case 2:
        _resetPassword();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPress = _isStepValid && !_isLoading;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              "assets/images/background.gif",
              fit: BoxFit.cover,
            ),
          ),
          Container(color: Colors.black.withValues(alpha: 0.7)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _onBackPressed,
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.whiteColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "RESET PASSWORD",
                    style: TextStyle(
                      fontSize: 28,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Progress bar
                  _buildProgressBar(),
                  const SizedBox(height: 30),

                  // Step content
                  if (_currentStep == 0) _buildEmailStep(),
                  if (_currentStep == 1) _buildOtpStep(),
                  if (_currentStep == 2) _buildNewPasswordStep(),

                  const SizedBox(height: 30),

                  // Button
                  AbsorbPointer(
                    absorbing: !canPress,
                    child: Opacity(
                      opacity: canPress ? 1.0 : 0.5,
                      child: buildGoldGradientButton(
                        loading: _isLoading,
                        text: _currentStep == 0
                            ? "Send Code"
                            : _currentStep == 1
                                ? "Verify Code"
                                : "Reset Password",
                        onPressed: _onNextPressed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final percent = ((_currentStep + 1) / 3).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Step ${_currentStep + 1} of 3",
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

  // --- Step 1: Enter Email ---

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter the email address associated with your account and we\'ll send you a verification code.',
          style: TextStyle(
            color: AppColors.whiteColor.withValues(alpha: 0.54),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),
        buildModernInputField(
          context: context,
          label: 'Email',
          hintText: 'your@email.com',
          focusNode: _emailFocus,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }

  // --- Step 2: Enter OTP ---

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "We sent a 6-digit code to $_email",
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 24),
        buildModernInputField(
          context: context,
          label: 'Verification Code',
          hintText: 'Enter 6-digit code',
          focusNode: _otpFocus,
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            TextButton(
              onPressed: _resendSecondsLeft == 0 && !_isLoading ? _resendCode : null,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldMiddle,
                disabledForegroundColor: Colors.white38,
              ),
              child: Text(
                _resendSecondsLeft == 0
                    ? "Resend code"
                    : "Resend in ${_resendSecondsLeft}s",
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          "Tip: Check spam/junk if you can't find the code.",
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  // --- Step 3: New Password ---

  Widget _buildNewPasswordStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose a strong password to keep your account secure.',
          style: TextStyle(
            color: AppColors.whiteColor.withValues(alpha: 0.54),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),

        // New password
        buildModernInputField(
          context: context,
          label: 'New Password',
          hintText: 'Enter your new password',
          focusNode: _newPasswordFocus,
          controller: _newPasswordController,
          obscureText: _obscureNew,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureNew ? Icons.visibility_off : Icons.visibility,
              color: Colors.white70,
            ),
            onPressed: () => setState(() => _obscureNew = !_obscureNew),
          ),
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
                    backgroundColor: AppColors.whiteColor.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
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

        // Confirm password
        buildModernInputField(
          context: context,
          label: 'Confirm New Password',
          hintText: 'Re-enter your new password',
          focusNode: _confirmPasswordFocus,
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirm ? Icons.visibility_off : Icons.visibility,
              color: Colors.white70,
            ),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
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
            color: met
                ? AppColors.goldMiddle
                : AppColors.whiteColor.withValues(alpha: 0.3),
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
}
