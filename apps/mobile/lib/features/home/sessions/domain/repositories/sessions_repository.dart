import '../entities/session_plan.dart';

abstract class SessionsRepository {
  Future<List<SessionPlan>> getSessionPlans();
  Future<SessionPlan> getSessionPlan(String sessionId);
  Future<void> updateSessionProgress(String sessionId, String drillId);
}

