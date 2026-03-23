import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotifications extends NotificationsEvent {
  final int page;
  const LoadNotifications({this.page = 1});

  @override
  List<Object?> get props => [page];
}

class RefreshNotifications extends NotificationsEvent {
  const RefreshNotifications();
}

class LoadUnreadCount extends NotificationsEvent {
  const LoadUnreadCount();
}

class MarkNotificationRead extends NotificationsEvent {
  final String notificationId;
  const MarkNotificationRead(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsRead extends NotificationsEvent {
  const MarkAllNotificationsRead();
}
