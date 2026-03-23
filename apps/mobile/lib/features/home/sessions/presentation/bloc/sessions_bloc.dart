import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/sessions_repository.dart';
import 'sessions_event.dart';
import 'sessions_state.dart';

class SessionsBloc extends Bloc<SessionsEvent, SessionsState> {
  final SessionsRepository repository;

  SessionsBloc({required this.repository}) : super(const SessionsInitial()) {
    on<LoadSessions>(_onLoadSessions);
    on<LoadSessionDetail>(_onLoadSessionDetail);
    on<RefreshSessions>(_onRefreshSessions);
  }

  Future<void> _onLoadSessions(LoadSessions event, Emitter<SessionsState> emit) async {
    emit(const SessionsLoading());
    try {
      final sessions = await repository.getSessionPlans();
      emit(SessionsLoaded(sessions));
    } catch (e) {
      emit(SessionsError(extractErrorMessage(e)));
    }
  }

  Future<void> _onLoadSessionDetail(
      LoadSessionDetail event, Emitter<SessionsState> emit) async {
    emit(const SessionDetailLoading());
    try {
      final session = await repository.getSessionPlan(event.sessionId);
      emit(SessionDetailLoaded(session));
    } catch (e) {
      emit(SessionDetailError(extractErrorMessage(e)));
    }
  }

  Future<void> _onRefreshSessions(RefreshSessions event, Emitter<SessionsState> emit) async {
    try {
      final sessions = await repository.getSessionPlans();
      emit(SessionsLoaded(sessions));
    } catch (e) {
      emit(SessionsError(extractErrorMessage(e)));
    }
  }
}

