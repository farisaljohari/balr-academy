import 'package:balr_mobile_app/services/api/http_service.dart';
import '../../domain/entities/session_plan.dart';
import '../../domain/repositories/sessions_repository.dart';
import '../datasources/sessions_remote_data_source.dart';

class SessionsRepositoryImpl implements SessionsRepository {
  final SessionsRemoteDataSource remote;

  SessionsRepositoryImpl({SessionsRemoteDataSource? remote})
      : remote = remote ?? SessionsRemoteDataSourceImpl(httpService: HTTPService());

  @override
  Future<List<SessionPlan>> getSessionPlans() async {
    final list = await remote.getSessionPlans();
    return list.map((e) => e.entity).toList();
  }

  @override
  Future<SessionPlan> getSessionPlan(String sessionId) async {
    final model = await remote.getSessionPlan(sessionId);
    return model.entity;
  }

  @override
  Future<void> updateSessionProgress(String sessionId, String drillId) async {
    await remote.updateSessionProgress(sessionId, drillId);
  }
}

