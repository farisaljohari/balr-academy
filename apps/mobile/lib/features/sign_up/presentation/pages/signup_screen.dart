// =============================
// lib/features/sign_up/presentation/widgets/signup_widgets.dart
// =============================
import 'package:flutter/material.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_widgets.dart';

// Bloc + Repo
import 'package:balr_mobile_app/features/sign_up/presentation/bloc/sign_up_bloc.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/bloc/sign_up_state.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/bloc/sign_up_event.dart';
import 'package:balr_mobile_app/features/sign_up/domain/repositories/sign_up_repository.dart';
import 'package:balr_mobile_app/features/sign_up/data/datasources/sign_up_repository_impl.dart';
import 'package:balr_mobile_app/features/sign_up/data/datasources/sign_up_remote_ds.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/signup_controller.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/widgets/dob_picker.dart';
// Auth (for auto-login)
import 'package:balr_mobile_app/features/sign_in/domain/repositories/auth_repository.dart';
import 'package:balr_mobile_app/features/sign_in/data/datasources/auth_remote_data_source.dart';
import 'package:balr_mobile_app/features/sign_in/data/repositories/auth_repository_impl.dart';
// Home navigation after success
import 'package:balr_mobile_app/features/home/screens/home_screen.dart';
import 'account_info_step.dart';
import 'personal_info_step.dart';
import 'postion_selection_step.dart';
import 'otp_verify_step.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _controller = SignupController();
  final _formKey = GlobalKey<FormState>();
  final _accountStepKey = GlobalKey<AccountInfoStepState>();
  final _otpController = TextEditingController();
  String? _lastOtpEmail;
  BuildContext? _blocContext;

  @override
  void initState() {
    super.initState();
    _controller.nameController.addListener(_onFieldsChanged);
    _controller.dobController.addListener(_onFieldsChanged);
    _controller.emailController.addListener(_onFieldsChanged);
    _controller.passwordController.addListener(_onFieldsChanged);
    _otpController.addListener(_onFieldsChanged);
  }

  @override
  void dispose() {
    _controller.nameController.removeListener(_onFieldsChanged);
    _controller.dobController.removeListener(_onFieldsChanged);
    _controller.emailController.removeListener(_onFieldsChanged);
    _controller.passwordController.removeListener(_onFieldsChanged);
    _otpController.removeListener(_onFieldsChanged);
    _controller.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _onFieldsChanged() {
    final c = _blocContext;
    if (c == null) return; // Not built under BlocProvider yet
    final bloc = c.read<SignupBloc>();
    _recomputeStepValidity(c, bloc.state);
  }

  void _recomputeStepValidity(BuildContext context, SignupState state) {
    if (state.step == 2) return;
    bool valid = false;
    if (state.step == 0) {
      final nameOk = _controller.nameController.text.trim().isNotEmpty;
      final dobOk =
          _controller.dobController.text.trim().isNotEmpty || state.dob != null;
      final genderOk = state.gender != null;
      final countryOk = state.country != null;
      valid = nameOk && dobOk && genderOk && countryOk;
    } else if (state.step == 1) {
      valid = (state.position?.trim().isNotEmpty ?? false);
    } else if (state.step == 3) {
      valid = _otpController.text.trim().length == 6;
    }

    context.read<SignupBloc>().add(SignupStepValidityChanged(valid));
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.black,
            title: const Text(
              "Account Created",
              style: TextStyle(color: AppColors.whiteColor),
            ),
            content: const Text(
              "You have successfully signed up!",
              style: TextStyle(color: AppColors.whiteColor),
            ),
            actions: [
              buildGoldGradientButton(
                text: "OK",
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SignUpRepository>(
          create: (_) => SignUpRepositoryImpl(SignUpRemoteDataSource()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(remote: AuthRemoteDataSourceImpl()),
        ),
      ],
      child: BlocProvider(
        create:
            (ctx) => SignupBloc(
              ctx.read<SignUpRepository>(),
              ctx.read<AuthRepository>(),
            ),
        child: Builder(
          builder: (innerContext) {
            _blocContext = innerContext;
            return Scaffold(
              backgroundColor: Colors.black,
              body: BlocConsumer<SignupBloc, SignupState>(
                listenWhen:
                    (p, c) =>
                        p.error != c.error ||
                        p.success != c.success ||
                        p.dob != c.dob ||
                        p.gender != c.gender ||
                        p.country != c.country ||
                        p.position != c.position ||
                        p.step != c.step ||
                        p.otpEmail != c.otpEmail,
                listener: (context, state) {
                  // Clear OTP field when a new OTP is sent to a different email
                  if (state.otpEmail != null &&
                      state.otpEmail != _lastOtpEmail) {
                    _otpController.clear();
                    _lastOtpEmail = state.otpEmail;
                  }
                  if (state.error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.error!),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                  if (state.success) {
                    if (state.autoLoginFailed) {
                      // Account created but auto-login failed — go back to sign-in
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Account created! Please sign in.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      );
                    }
                  }
                  _recomputeStepValidity(context, state);
                },

                builder: (context, state) {
                  final canPress = state.isStepValid && !state.loading;

                  return Stack(
                    children: [
                      SizedBox.expand(
                        child: Image.asset(
                          "assets/images/background.gif",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Container(color: Colors.black.withOpacity(0.7)),

                      SafeArea(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),
                                GestureDetector(
                                  onTap: () {
                                    if (state.step > 0) {
                                      context.read<SignupBloc>().add(SignupBackPressed());
                                      _recomputeStepValidity(context, context.read<SignupBloc>().state);
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Icon(
                                    Icons.arrow_back_ios,
                                    color: AppColors.whiteColor,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "CREATE YOUR ACCOUNT",
                                  style: TextStyle(
                                    fontSize: 28,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                buildProgressBar(state.step),
                                const SizedBox(height: 30),
                                if (state.step == 0)
                                  PersonalInfoStep(
                                    nameController: _controller.nameController,
                                    dobController: _controller.dobController,
                                    nameFocus: _controller.nameFocus,
                                    dobFocus: _controller.dobFocus,
                                    selectedGender: state.gender,
                                    onGenderChanged: (gender) {
                                      context.read<SignupBloc>().add(
                                        SignupSetGender(gender),
                                      );
                                      _recomputeStepValidity(
                                        context,
                                        context.read<SignupBloc>().state,
                                      );
                                    },
                                    selectedCountry: state.country,
                                    onCountryChanged: (country) {
                                      context.read<SignupBloc>().add(
                                        SignupSetCountry(country),
                                      );
                                      _recomputeStepValidity(
                                        context,
                                        context.read<SignupBloc>().state,
                                      );
                                    },
                                    onDatePickerPressed: (_) async {
                                      final picked = await showDobPicker(
                                        context,
                                        initialDate: state.dob,
                                      );
                                      if (picked != null) {
                                        context.read<SignupBloc>().add(
                                          SignupSetDob(picked),
                                        );
                                        _controller.dobController.text =
                                            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                        _recomputeStepValidity(
                                          context,
                                          context.read<SignupBloc>().state,
                                        );
                                      }
                                    },
                                  )
                                else if (state.step == 1)
                                  SelectPositionsStep(
                                    selectedPosition: state.position,
                                    onChanged: (pos) {
                                      context.read<SignupBloc>().add(
                                        SignupSetPosition(pos ?? ""),
                                      );
                                      _recomputeStepValidity(
                                        context,
                                        context.read<SignupBloc>().state,
                                      );
                                    },
                                  )
                                else if (state.step == 2)
                                  AccountInfoStep(
                                    key: _accountStepKey,
                                    emailController:
                                        _controller.emailController,
                                    passwordController:
                                        _controller.passwordController,
                                    confirmPasswordController:
                                        _controller.confirmPasswordController,
                                    emailFocus: _controller.emailFocus,
                                    passwordFocus: _controller.passwordFocus,
                                    confirmPasswordFocus:
                                        _controller.confirmPasswordFocus,
                                    agreedToTerms: _controller.agreedToTerms,
                                    onAgreedToTermsChanged: (value) {
                                      setState(() {
                                        _controller.agreedToTerms = value;
                                      });
                                      _onFieldsChanged();
                                    },
                                    onValidityChanged: (isValid) {
                                      context.read<SignupBloc>().add(
                                        SignupStepValidityChanged(isValid),
                                      );
                                    },
                                  )
                                else if (state.step == 3)
                                  OtpVerifyStep(
                                    otpController: _otpController,
                                    email:
                                        _controller.emailController.text.trim(),
                                    resendSecondsLeft: state.resendSecondsLeft,
                                    onResendPressed: () {
                                      final email =
                                          _controller.emailController.text
                                              .trim();
                                      context.read<SignupBloc>().add(
                                        SignupResendOtp(email),
                                      );
                                    },
                                  ),

                                const SizedBox(height: 30),
                                AbsorbPointer(
                                  absorbing: !canPress,
                                  child: Opacity(
                                    opacity: canPress ? 1.0 : 0.5,
                                    child: buildGoldGradientButton(
                                      loading: state.loading,
                                      text: () {
                                        if (state.step < 2) return "Next";
                                        if (state.step == 2) return "Send Code";
                                        return "Create Account";
                                      }(),
                                      onPressed: () {
                                        final bloc = context.read<SignupBloc>();

                                        if (state.step == 0) {
                                          bloc.add(
                                            SignupNextPressed(
                                              fullName: _controller.nameController.text,
                                              dob: state.dob,
                                            ),
                                          );
                                        } else if (state.step == 1) {
                                          bloc.add(
                                            SignupNextPressed(
                                              position: state.position,
                                            ),
                                          );
                                        } else if (state.step == 2) {
                                          final ok = _accountStepKey.currentState
                                                  ?.validateStep() ??
                                              false;
                                          if (!ok) return;
                                          final email = _controller
                                              .emailController.text
                                              .trim();
                                          bloc.add(SignupSendOtp(email));
                                        } else {
                                          final email = _controller
                                              .emailController.text
                                              .trim();
                                          final code =
                                              _otpController.text.trim();
                                          bloc.add(
                                            SignupSubmitPressed(
                                              email: email,
                                              password: _controller
                                                  .passwordController.text,
                                              fullName: _controller
                                                  .nameController.text,
                                              dob: state.dob!,
                                              position: state.position!,
                                              gender: state.gender,
                                              country: state.country,
                                              policyAgreement: true,
                                              otpCode: code,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
