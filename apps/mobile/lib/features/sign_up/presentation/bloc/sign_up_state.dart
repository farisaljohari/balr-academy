import 'package:equatable/equatable.dart';

class SignupState {
  final int step; // 0: Personal, 1: Position, 2: Account, 3: OTP
  final bool loading;
  final String? error;
  final bool success;
  final DateTime? dob;
  final String? gender; // "MALE" or "FEMALE"
  final String? country; // ISO 3166-1 alpha-2 code
  final String? position;
  final bool otpSent;
  final String? otpEmail; // email the OTP was sent to
  final bool emailVerified;
  final int resendSecondsLeft;
  final bool isStepValid;
  final bool autoLoginFailed;

  SignupState({
    this.step = 0,
    this.loading = false,
    this.error,
    this.success = false,
    this.dob,
    this.gender,
    this.country,
    this.position,
    this.otpSent = false,
    this.otpEmail,
    this.emailVerified = false,
    this.resendSecondsLeft = 0,
    this.isStepValid = false,
    this.autoLoginFailed = false,
  });

  SignupState copyWith({
    int? step,
    bool? loading,
    String? error,
    bool? success,
    DateTime? dob,
    String? gender,
    String? country,
    String? position,
    bool? otpSent,
    String? otpEmail,
    bool? emailVerified,
    int? resendSecondsLeft,
    bool? isStepValid,
    bool? autoLoginFailed,
  }) {
    return SignupState(
      step: step ?? this.step,
      loading: loading ?? this.loading,
      error: error,
      success: success ?? this.success,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      position: position ?? this.position,
      otpSent: otpSent ?? this.otpSent,
      otpEmail: otpEmail ?? this.otpEmail,
      emailVerified: emailVerified ?? this.emailVerified,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      isStepValid: isStepValid ?? this.isStepValid,
      autoLoginFailed: autoLoginFailed ?? this.autoLoginFailed,
    );
  }
}
