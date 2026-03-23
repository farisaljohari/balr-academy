


import '../../domain/entities/sign_in_request.dart';

class SignInRequestModel extends SignInRequest {
  const SignInRequestModel({required super.email, required super.password});

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };

  factory SignInRequestModel.fromEntity(SignInRequest e) =>
      SignInRequestModel(email: e.email, password: e.password);
}
