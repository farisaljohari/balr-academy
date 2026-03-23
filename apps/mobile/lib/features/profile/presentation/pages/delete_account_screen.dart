import 'dart:async';

import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/auth/screens/intro_screen.dart';
import 'package:balr_mobile_app/features/profile/data/repositories/profile_repository.dart';
import 'package:balr_mobile_app/services/auth/auth_service.dart';
import 'package:balr_mobile_app/services/notification_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _repository = ProfileRepository();
  bool _isDeleting = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  int _currentStep = 0; // 0 = password entry, 1 = OTP verification
  int _resendSecondsLeft = 0;
  bool _otpSent = false;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _otpController.dispose();
    _passwordFocus.dispose();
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

  Future<void> _handleDelete() async {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your password');
      return;
    }

    final confirmed = await _showFinalConfirmation();
    if (confirmed != true) return;

    // If OTP was already sent and cooldown is active, just go to OTP step
    if (_otpSent && _resendSecondsLeft > 0) {
      setState(() {
        _currentStep = 1;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await _repository.sendDeleteAccountOtp(password);
      _otpSent = true;
      _otpController.clear();
      _startResendTimer();
      setState(() {
        _isDeleting = false;
        _currentStep = 1;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      String errorMessage = 'Something went wrong. Please try again.';
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final serverMessage = responseData['message']?.toString() ?? '';
          if (serverMessage.toLowerCase().contains('incorrect password')) {
            errorMessage = 'Incorrect password. Please try again.';
          } else if (serverMessage.isNotEmpty) {
            errorMessage = serverMessage;
          }
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection. Please check and try again.';
        }
      }

      setState(() {
        _isDeleting = false;
        _errorMessage = errorMessage;
      });
    }
  }

  Future<void> _handleConfirmDeletion() async {
    final password = _passwordController.text.trim();
    final otpCode = _otpController.text.trim();

    if (otpCode.isEmpty || otpCode.length < 6) {
      setState(() => _errorMessage = 'Please enter the 6-digit code');
      return;
    }

    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await _repository.deleteAccount(password, otpCode);

      // Account deleted successfully on the server.
      // Cleanup is best-effort — don't let failures block navigation.
      try {
        final notificationService = NotificationService();
        await notificationService.unregisterTokenFromBackend();
        notificationService.reset();
      } catch (_) {}
      await AuthService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const IntroScreen()),
        (route) => false,
      );
      return;
    } catch (e) {
      if (!mounted) return;

      String errorMessage = 'Something went wrong. Please try again.';
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic>) {
          final serverMessage = responseData['message']?.toString() ?? '';
          if (serverMessage.toLowerCase().contains('incorrect password')) {
            errorMessage = 'Incorrect password. Please try again.';
          } else if (serverMessage.isNotEmpty) {
            errorMessage = serverMessage;
          }
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection. Please check and try again.';
        }
      }

      setState(() {
        _isDeleting = false;
        _errorMessage = errorMessage;
      });
    }
  }

  Future<void> _handleResendOtp() async {
    if (_resendSecondsLeft > 0 || _isDeleting) return;

    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      final password = _passwordController.text.trim();
      await _repository.sendDeleteAccountOtp(password);
      _otpController.clear();
      _startResendTimer();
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

      setState(() => _errorMessage = errorMessage);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Future<bool?> _showFinalConfirmation() {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.goldMiddle.withValues(alpha: 0.12),
              ),
              child: const Icon(Icons.schedule,
                  color: AppColors.goldMiddle, size: 28),
            ),
            const SizedBox(height: 16),
            const Text(
              'Confirm Account Deletion',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your account will be deactivated immediately and permanently deleted after 30 days.\n\nYou can reactivate by logging in within this period.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.whiteColor.withValues(alpha: 0.6),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.whiteColor.withValues(alpha: 0.15),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.whiteColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradientVertical,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40),
                          ),
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            color: AppColors.textColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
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
                _errorMessage = null;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text(
          'DELETE ACCOUNT',
          style: TextStyle(
            color: AppColors.goldMiddle,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.goldMiddle),
      ),
      body: SafeArea(
        child: _currentStep == 0 ? _buildPasswordStep() : _buildOtpStep(),
      ),
    );
  }

  Widget _buildPasswordStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Header icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.goldMiddle.withValues(alpha: 0.3),
                  AppColors.goldMiddle.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.person_off_outlined,
              color: AppColors.goldMiddle,
              size: 50,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'We\'re Sorry to See You Go',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Deleting your account is permanent\nand cannot be undone after 30 days.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.whiteColor.withValues(alpha: 0.54),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),

          // How it works section
          _buildSection(
            title: 'HOW IT WORKS',
            content:
                'Your account will be deactivated immediately and '
                'scheduled for permanent deletion after 30 days. '
                'During this grace period, you can reactivate your '
                'account simply by logging in again.',
          ),
          const SizedBox(height: 16),

          // What will be deleted section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WHAT WILL BE DELETED',
                  style: TextStyle(
                    color: AppColors.goldMiddle,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDeleteItem(Icons.person_outline, 'Profile and personal data'),
                _buildDeleteItem(Icons.sports_soccer, 'Training plans and progress'),
                _buildDeleteItem(Icons.notifications_none, 'Notification history'),
                _buildDeleteItem(Icons.photo_outlined, 'Profile picture'),
                _buildDeleteItem(Icons.devices, 'All active sessions'),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Password field
          Align(
            alignment: Alignment.centerLeft,
            child: TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: _obscurePassword,
              style: const TextStyle(color: AppColors.whiteColor, fontSize: 16),
              decoration: InputDecoration(
                labelText: 'Password',
                labelStyle: TextStyle(
                  color: _passwordFocus.hasFocus
                      ? AppColors.goldMiddle
                      : AppColors.whiteColor.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
                hintText: 'Enter your password to confirm',
                hintStyle: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.38),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.whiteColor.withValues(alpha: 0.54),
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                filled: true,
                fillColor: AppColors.whiteColor.withValues(alpha: 0.08),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _errorMessage != null
                        ? AppColors.errorColor
                        : AppColors.whiteColor.withValues(alpha: 0.1),
                    width: 1,
                  ),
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
                errorStyle:
                    const TextStyle(color: AppColors.errorColor, fontSize: 12),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              ),
              cursorColor: AppColors.goldMiddle,
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: AppColors.errorColor, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppColors.errorColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 40),

          // Delete button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: _isDeleting ? null : AppColors.goldGradientVertical,
                color: _isDeleting
                    ? AppColors.goldMiddle.withValues(alpha: 0.4)
                    : null,
                borderRadius: BorderRadius.circular(40),
                boxShadow: _isDeleting
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.goldMiddle.withValues(alpha: 0.3),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: ElevatedButton(
                onPressed: _isDeleting ? null : _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                child: _isDeleting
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
                        'DELETE MY ACCOUNT',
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
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // Icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.goldMiddle.withValues(alpha: 0.3),
                  AppColors.goldMiddle.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: AppColors.goldMiddle,
              size: 36,
            ),
          ),
          const SizedBox(height: 24),

          // Title
          const Text(
            'Verify Your Identity',
            style: TextStyle(
              color: AppColors.whiteColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle
          Text(
            'We sent a 6-digit code to your email to confirm account deletion.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.whiteColor.withValues(alpha: 0.54),
              fontSize: 14,
              height: 1.5,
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
              letterSpacing: 6,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '------',
              hintStyle: TextStyle(
                color: AppColors.whiteColor.withValues(alpha: 0.38),
                fontSize: 24,
                letterSpacing: 6,
              ),
              filled: true,
              fillColor: AppColors.whiteColor.withValues(alpha: 0.08),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _errorMessage != null
                      ? AppColors.errorColor
                      : AppColors.whiteColor.withValues(alpha: 0.1),
                  width: 1,
                ),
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
            onChanged: (_) {
              if (_errorMessage != null) {
                setState(() => _errorMessage = null);
              }
            },
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: AppColors.errorColor, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppColors.errorColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Resend button with timer
          TextButton(
            onPressed: _resendSecondsLeft > 0 || _isDeleting ? null : _handleResendOtp,
            child: Text(
              _resendSecondsLeft > 0
                  ? 'Resend code in ${_resendSecondsLeft}s'
                  : 'Resend code',
              style: TextStyle(
                color: _resendSecondsLeft > 0
                    ? AppColors.whiteColor.withValues(alpha: 0.38)
                    : AppColors.goldMiddle,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Tip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.goldMiddle.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.goldMiddle.withValues(alpha: 0.15),
              ),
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
                    'Check spam/junk if you can\'t find the code.',
                    style: TextStyle(
                      color: AppColors.whiteColor.withValues(alpha: 0.6),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Confirm Deletion button — red gradient
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: _isDeleting
                    ? null
                    : const LinearGradient(
                        colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                color: _isDeleting
                    ? AppColors.errorColor.withValues(alpha: 0.4)
                    : null,
                borderRadius: BorderRadius.circular(40),
                boxShadow: _isDeleting
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.errorColor.withValues(alpha: 0.3),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: ElevatedButton(
                onPressed: _isDeleting ? null : _handleConfirmDeletion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                child: _isDeleting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.whiteColor),
                        ),
                      )
                    : const Text(
                        'CONFIRM DELETION',
                        style: TextStyle(
                          color: AppColors.whiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.goldMiddle,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.goldMiddle.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.goldMiddle, size: 20),
          ),
          const SizedBox(width: 14),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
