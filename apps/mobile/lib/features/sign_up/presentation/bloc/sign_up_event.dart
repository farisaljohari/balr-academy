import 'package:equatable/equatable.dart';

abstract class SignupEvent {}

class SignupNextPressed extends SignupEvent {
  final String? fullName;
  final DateTime? dob;
  final String? position;
  SignupNextPressed({this.fullName, this.dob, this.position});
}

class SignupBackPressed extends SignupEvent {}

class SignupSetDob extends SignupEvent {
  final DateTime dob;
  SignupSetDob(this.dob);
}

class SignupSetPosition extends SignupEvent {
  final String position;
  SignupSetPosition(this.position);
}

class SignupSetGender extends SignupEvent {
  final String gender;
  SignupSetGender(this.gender);
}

class SignupSetCountry extends SignupEvent {
  final String country;
  SignupSetCountry(this.country);
}

class SignupSubmitPressed extends SignupEvent {
  final String fullName;
  final DateTime dob;
  final String position;
  final String? gender;
  final String? country;
  final String email;
  final String password;
  final bool policyAgreement;
  final String otpCode;
  SignupSubmitPressed({
    required this.fullName,
    required this.dob,
    required this.position,
    this.gender,
    this.country,
    required this.email,
    required this.password,
    required this.policyAgreement,
    required this.otpCode,
  });
}

class SignupSendOtp extends SignupEvent {
  final String email;
  SignupSendOtp(this.email);
}

class SignupVerifyOtp extends SignupEvent {
  final String email;
  final String code;
  SignupVerifyOtp({required this.email, required this.code});
}

class SignupResendOtp extends SignupEvent {
  final String email;
  SignupResendOtp(this.email);
}

class SignupOtpTick extends SignupEvent {}

class SignupStepValidityChanged extends SignupEvent {
  final bool isValid;
  SignupStepValidityChanged(this.isValid);
}
