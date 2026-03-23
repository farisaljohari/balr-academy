import 'package:equatable/equatable.dart';

abstract class SessionsEvent extends Equatable {
  const SessionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSessions extends SessionsEvent {
  const LoadSessions();
}

class LoadSessionDetail extends SessionsEvent {
  final String sessionId;

  const LoadSessionDetail(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class RefreshSessions extends SessionsEvent {
  const RefreshSessions();
}

