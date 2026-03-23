import '../../domain/entities/signup_data.dart';
import '../../domain/repositories/sign_up_repository.dart';
import '../datasources/sign_up_remote_ds.dart';

class SignUpRepositoryImpl implements SignUpRepository {
  final SignUpRemoteDataSource _remote;
  SignUpRepositoryImpl(this._remote);

  @override
  Future<void> createAccount({SignupData? data}) =>
      _remote.createAccount(data!);

  @override
  Future<void> sendOtp(String email) => _remote.sendOtp(email);

  @override
  Future<bool> verifyOtp(String email, String code) =>
      _remote.verifyOtp(email, code);
}
