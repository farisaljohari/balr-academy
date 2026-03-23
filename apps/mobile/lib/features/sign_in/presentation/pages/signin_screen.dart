import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import '../bloc/sign_in_bloc.dart';
import '../bloc/sign_in_event.dart';
import '../bloc/sign_in_state.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';

import 'package:balr_mobile_app/features/home/screens/home_screen.dart';
import 'package:balr_mobile_app/features/forgot_password/forgot_password_screen.dart';
import 'package:balr_mobile_app/services/storage/secure_storage_service.dart';
import '../widgets/signin_widgets.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => setState(() {}));
    _passwordFocus.addListener(() => setState(() {}));
    _emailController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context, bool isLoading) {
    if (isLoading) return;
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    context.read<SignInBloc>().add(
      SignInSubmitted(email: email, password: password),
    );
  }

  Future<void> _showReactivationDialog(
    BuildContext context,
    int daysLeft,
  ) async {
    final shouldReactivate = await showModalBottomSheet<bool>(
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
              child: const Icon(Icons.restore,
                  color: AppColors.goldMiddle, size: 28),
            ),
            const SizedBox(height: 16),
            const Text(
              'Account Scheduled for Deletion',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your account is scheduled to be permanently deleted in $daysLeft day${daysLeft != 1 ? 's' : ''}.\n\nWould you like to reactivate your account?',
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
                          'Reactivate',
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

    if (shouldReactivate == true && mounted) {
      await _reactivateAccount();
    }
  }

  Future<void> _reactivateAccount() async {
    try {
      final httpService = HTTPService();
      final result = await httpService.post(
        path: ApiEndpoints.reactivateAccount,
        body: {
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        },
        expectedResponseModel: (data) => data,
      );

      if (!mounted) return;

      // Extract tokens from nested response: {statusCode, data: {token, refreshToken}, message}
      String? token;
      String? refreshToken;

      if (result is Map<String, dynamic>) {
        final inner = result['data'];
        if (inner is Map<String, dynamic>) {
          token = inner['token'] as String?;
          refreshToken = inner['refreshToken'] as String?;
        }
      }

      if (token != null && token.isNotEmpty) {
        await SecureStorageService.writeAccessToken(token);
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await SecureStorageService.writeRefreshToken(refreshToken);
        }

        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
        return;
      }

      // Fallback: tokens missing — auto sign in
      if (!mounted) return;
      context.read<SignInBloc>().add(
        SignInSubmitted(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to reactivate. Please try again.'),
          backgroundColor: AppColors.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => SignInBloc(
            repository: AuthRepositoryImpl(remote: AuthRemoteDataSourceImpl()),
          ),
      child: Scaffold(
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
                child: BlocConsumer<SignInBloc, SignInState>(
                  listener: (context, state) {
                    if (state.status == SignInStatus.success) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const HomeScreen(),
                        ),
                        (route) => false,
                      );
                    }
                    if (state.status == SignInStatus.accountPendingDeletion) {
                      _showReactivationDialog(
                        context,
                        state.deletionDaysLeft ?? 30,
                      );
                    }
                    if (state.status == SignInStatus.failure &&
                        (state.errorMessage?.isNotEmpty ?? false)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.errorMessage!),
                          backgroundColor: AppColors.errorColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    final isLoading = state.status == SignInStatus.loading;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: AppColors.whiteColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "WELCOME BACK",
                          style: TextStyle(
                            fontSize: 32,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Email
                        buildFloatingLabelField(
                          context: context,
                          label: "Email",
                          hintText: "your@email.com",
                          focusNode: _emailFocus,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 24),

                        // Password
                        buildFloatingLabelField(
                          context: context,
                          label: "Password",
                          hintText: "••••••••",
                          focusNode: _passwordFocus,
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          suffixIcon: GestureDetector(
                            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                            child: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: Colors.white.withOpacity(0.5),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: isLoading ? null : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: AppColors.goldMiddle,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),

                        buildGoldGradientButton(
                          context: context,
                          text: "Sign In",
                          loading: isLoading,
                          onPressed: () => _submit(context, isLoading),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
