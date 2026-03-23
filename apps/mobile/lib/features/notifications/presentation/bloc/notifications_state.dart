import 'package:equatable/equatable.dart';
import 'package:balr_mobile_app/features/notifications/domain/entities/app_notification.dart';

abstract class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<AppNotification> notifications;
  final int unreadCount;
  final int currentPage;
  final int totalPages;

  const NotificationsLoaded({
    required this.notifications,
    required this.unreadCount,
    this.currentPage = 1,
    this.totalPages = 1,
  });

  @override
  List<Object?> get props =>
      [notifications, unreadCount, currentPage, totalPages];

  NotificationsLoaded copyWith({
    List<AppNotification>? notifications,
    int? unreadCount,
    int? currentPage,
    int? totalPages,
  }) {
    return NotificationsLoaded(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError(this.message);

  @override
  List<Object?> get props => [message];
}

class UnreadCountLoaded extends NotificationsState {
  final int count;
  const UnreadCountLoaded(this.count);

  @override
  List<Object?> get props => [count];
}
