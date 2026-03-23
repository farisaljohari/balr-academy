import 'package:balr_mobile_app/features/sign_in/domain/entities/sign_in_request.dart';
import 'package:balr_mobile_app/features/sign_in/domain/entities/sign_in_result.dart';

abstract class AuthRepository {
  Future<SignInResult> signIn(SignInRequest request);
}
