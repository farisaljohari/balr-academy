import 'package:equatable/equatable.dart';
import '../../domain/entities/session_plan.dart';

abstract class SessionsState extends Equatable {
  const SessionsState();

  @override
  List<Object?> get props => [];
}

class SessionsInitial extends SessionsState {
  const SessionsInitial();
}

class SessionsLoading extends SessionsState {
  const SessionsLoading();
}

class SessionsLoaded extends SessionsState {
  final List<SessionPlan> sessions;

  const SessionsLoaded(this.sessions);

  @override
  List<Object?> get props => [sessions];
}

class SessionsError extends SessionsState {
  final String message;

  const SessionsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SessionDetailLoading extends SessionsState {
  const SessionDetailLoading();
}

class SessionDetailLoaded extends SessionsState {
  final SessionPlan session;

  const SessionDetailLoaded(this.session);

  @override
  List<Object?> get props => [session];
}

class SessionDetailError extends SessionsState {
  final String message;

  const SessionDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

