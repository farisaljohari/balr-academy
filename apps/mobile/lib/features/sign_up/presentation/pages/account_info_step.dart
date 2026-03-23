import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class AccountInfoStep extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final FocusNode confirmPasswordFocus;
  final bool agreedToTerms;
  final ValueChanged<bool>? onAgreedToTermsChanged;
  final ValueChanged<bool>? onValidityChanged;

  const AccountInfoStep({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.confirmPasswordFocus,
    required this.agreedToTerms,
    this.onAgreedToTermsChanged,
    this.onValidityChanged,
  });

  @override
  AccountInfoStepState createState() => AccountInfoStepState();
}

class AccountInfoStepState extends State<AccountInfoStep> {
  bool _obscurePassword = true;

  // Email validation
  String? _emailError;
  bool _emailValid = false;
  bool _emailTouched = false;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = '';
  Color _passwordStrengthColor = Colors.transparent;

  void _showTerms(String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            expand: false,
            builder:
                (_, controller) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView(
                    controller: controller,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        content,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  bool validateStep() {
    final email = widget.emailController.text.trim();
    final password = widget.passwordController.text;
    final confirmPassword = widget.confirmPasswordController.text;
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

    if (email.isEmpty) {
      _showError('Please enter your email.');
      return false;
    }

    if (!emailRegex.hasMatch(email)) {
      _showError('Please enter a valid email address.');
      return false;
    }

    if (password.isEmpty) {
      _showError('Please enter your password.');
      return false;
    }

    if (password.length < 8) {
      _showError('Password must be at least 8 characters.');
      return false;
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      _showError('Password must contain at least one uppercase letter.');
      return false;
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      _showError('Password must contain at least one lowercase letter.');
      return false;
    }

    if (!RegExp(r'[0-9]').hasMatch(password)) {
      _showError('Password must contain at least one number.');
      return false;
    }

    if (confirmPassword.isEmpty) {
      _showError('Please confirm your password.');
      return false;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match.');
      return false;
    }

    if (!widget.agreedToTerms) {
      _showError('You must agree to the Terms and Privacy Policy.');
      return false;
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    widget.emailController.addListener(_notifyValidity);
    widget.emailController.addListener(_validateEmail);
    widget.passwordController.addListener(_notifyValidity);
    widget.passwordController.addListener(_updatePasswordStrength);
    widget.confirmPasswordController.addListener(_notifyValidity);

    // Mark as already touched if returning to this step with a filled email.
    if (widget.emailController.text.isNotEmpty) {
      _emailTouched = true;
    }

    // Re-report validity when returning to this step (widget recreated fresh
    // but fields already filled in from a previous visit).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyValidity();
      _updatePasswordStrength();
      if (_emailTouched) _validateEmail();
    });
  }

  @override
  void didUpdateWidget(covariant AccountInfoStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.agreedToTerms != widget.agreedToTerms) {
      _notifyValidity();
    }
  }

  @override
  void dispose() {
    widget.emailController.removeListener(_notifyValidity);
    widget.emailController.removeListener(_validateEmail);
    widget.passwordController.removeListener(_notifyValidity);
    widget.passwordController.removeListener(_updatePasswordStrength);
    widget.confirmPasswordController.removeListener(_notifyValidity);
    super.dispose();
  }

  static final _emailRegex = RegExp(r"^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$");

  void _validateEmail() {
    final email = widget.emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _emailError = null;
        _emailValid = false;
        _emailTouched = false;
      });
      return;
    }

    _emailTouched = true;

    setState(() {
      if (!email.contains('@')) {
        _emailError = 'Email must contain @';
        _emailValid = false;
      } else if (!_emailRegex.hasMatch(email)) {
        _emailError = 'Enter a valid email address';
        _emailValid = false;
      } else {
        _emailError = null;
        _emailValid = true;
      }
    });
  }

  void _updatePasswordStrength() {
    final password = widget.passwordController.text;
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

  void _notifyValidity() {
    widget.onValidityChanged?.call(_silentValid());
  }

  bool _silentValid() {
    final email = widget.emailController.text.trim();
    final password = widget.passwordController.text;
    final confirmPassword = widget.confirmPasswordController.text;
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

    if (email.isEmpty || !emailRegex.hasMatch(email)) return false;
    if (password.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
    if (!RegExp(r'[a-z]').hasMatch(password)) return false;
    if (!RegExp(r'[0-9]').hasMatch(password)) return false;
    if (confirmPassword.isEmpty || password != confirmPassword) return false;
    if (!widget.agreedToTerms) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildModernInputField(
          context: context,
          label: "Email",
          hintText: "your@email.com",
          focusNode: widget.emailFocus,
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        if (_emailTouched && widget.emailController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                _emailValid ? Icons.check_circle : Icons.error_outline,
                color: _emailValid ? AppColors.goldMiddle : AppColors.errorColor,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                _emailValid ? 'Valid email address' : _emailError ?? '',
                style: TextStyle(
                  color: _emailValid
                      ? AppColors.whiteColor.withValues(alpha: 0.7)
                      : AppColors.errorColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        buildModernInputField(
          context: context,
          label: "Password",
          hintText: "••••••••",
          focusNode: widget.passwordFocus,
          controller: widget.passwordController,
          keyboardType: TextInputType.visiblePassword,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.white70,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),

        // Password strength indicator
        if (widget.passwordController.text.isNotEmpty) ...[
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
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_passwordStrengthColor),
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
            widget.passwordController.text.length >= 8,
          ),
          _buildRequirement(
            'One uppercase letter (A-Z)',
            RegExp(r'[A-Z]').hasMatch(widget.passwordController.text),
          ),
          _buildRequirement(
            'One lowercase letter (a-z)',
            RegExp(r'[a-z]').hasMatch(widget.passwordController.text),
          ),
          _buildRequirement(
            'One number (0-9)',
            RegExp(r'[0-9]').hasMatch(widget.passwordController.text),
          ),
        ],

        const SizedBox(height: 20),
        buildModernInputField(
          context: context,
          label: "Confirm Password",
          hintText: "••••••••",
          focusNode: widget.confirmPasswordFocus,
          controller: widget.confirmPasswordController,
          keyboardType: TextInputType.visiblePassword,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.white70,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),

        // Passwords match indicator
        if (widget.confirmPasswordController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildRequirement(
            'Passwords match',
            widget.passwordController.text == widget.confirmPasswordController.text,
          ),
        ],
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: InkWell(
                onTap: () {
                  widget.onAgreedToTermsChanged?.call(!widget.agreedToTerms);
                },
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(4),
                    gradient:
                        widget.agreedToTerms ? AppColors.goldGradientHorizontal : null,
                    border:
                        widget.agreedToTerms
                            ? null
                            : Border.all(
                              color: Colors.grey.shade400,
                              width: 1.5,
                            ),
                  ),
                  child:
                      widget.agreedToTerms
                          ? const Icon(
                            Icons.check,
                            size: 18,
                            color: Colors.white,
                          )
                          : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.4),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms of Service',
                      style: const TextStyle(
                        color: AppColors.goldMiddle,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                      recognizer:
                          TapGestureRecognizer()
                            ..onTap =
                                () => _showTerms(
                                  'Terms of Service',
                                  'By using this app, you agree to the following terms and conditions...',
                                ),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(
                        color: AppColors.goldMiddle,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                      recognizer:
                          TapGestureRecognizer()
                            ..onTap =
                                () => _showTerms(
                                  'Privacy Policy',
                                  'We value your privacy. This policy outlines how we collect and use your information...',
                                ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
          ],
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
