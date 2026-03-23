import 'package:equatable/equatable.dart';

enum SignInStatus { initial, loading, success, failure, accountPendingDeletion }

class SignInState extends Equatable {
  final String email;
  final String password;
  final SignInStatus status;
  final String? errorMessage;
  final String? token;
  final int? deletionDaysLeft;

  const SignInState({
    this.email = '',
    this.password = '',
    this.status = SignInStatus.initial,
    this.errorMessage,
    this.token,
    this.deletionDaysLeft,
  });

  bool get isValid =>
      email.trim().isNotEmpty &&
      password.isNotEmpty &&
      email.contains('@');

  SignInState copyWith({
    String? email,
    String? password,
    SignInStatus? status,
    String? errorMessage,
    String? token,
    int? deletionDaysLeft,
  }) {
    return SignInState(
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: errorMessage,
      token: token ?? this.token,
      deletionDaysLeft: deletionDaysLeft ?? this.deletionDaysLeft,
    );
  }

  @override
  List<Object?> get props =>
      [email, password, status, errorMessage, token, deletionDaysLeft];
}
