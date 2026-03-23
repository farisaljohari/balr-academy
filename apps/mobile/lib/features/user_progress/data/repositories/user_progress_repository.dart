import '../datasources/user_progress_remote_data_source.dart';
import '../models/user_progress_model.dart';

abstract class UserProgressRepository {
  Future<UserProgressModel> getUserProgress();
  Future<Map<String, dynamic>> completeDrillSession(Map<String, dynamic> sessionData);
  Future<List<Map<String, dynamic>>> getDrillHistory(int limit);
}

class UserProgressRepositoryImpl implements UserProgressRepository {
  final UserProgressRemoteDataSource remoteDataSource;

  UserProgressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserProgressModel> getUserProgress() async {
    try {
      return await remoteDataSource.getUserProgress();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> completeDrillSession(Map<String, dynamic> sessionData) async {
    try {
      return await remoteDataSource.completeDrillSession(sessionData);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getDrillHistory(int limit) async {
    try {
      return await remoteDataSource.getDrillHistory(limit);
    } catch (e) {
      rethrow;
    }
  }
}
