import '../entities/signup_data.dart';

abstract class SignUpRepository {
  Future<void> createAccount({SignupData data});
  Future<void> sendOtp(String email);
  Future<bool> verifyOtp(String email, String code);
}
