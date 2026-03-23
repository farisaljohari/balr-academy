import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:balr_mobile_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository _repository;

  NotificationsBloc({NotificationsRepository? repository})
      : _repository = repository ?? NotificationsRepositoryImpl(),
        super(NotificationsInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<RefreshNotifications>(_onRefreshNotifications);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<MarkNotificationRead>(_onMarkNotificationRead);
    on<MarkAllNotificationsRead>(_onMarkAllNotificationsRead);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state is! NotificationsLoaded) {
      emit(NotificationsLoading());
    }

    try {
      final result = await _repository.getNotifications(page: event.page);
      final unreadCount = await _repository.getUnreadCount();

      emit(NotificationsLoaded(
        notifications: result.notifications,
        unreadCount: unreadCount,
        currentPage: event.page,
        totalPages: result.totalPages,
      ));
    } catch (e) {
      emit(NotificationsError(extractErrorMessage(e)));
    }
  }

  Future<void> _onRefreshNotifications(
    RefreshNotifications event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final result = await _repository.getNotifications(page: 1);
      final unreadCount = await _repository.getUnreadCount();

      emit(NotificationsLoaded(
        notifications: result.notifications,
        unreadCount: unreadCount,
        currentPage: 1,
        totalPages: result.totalPages,
      ));
    } catch (e) {
      emit(NotificationsError(extractErrorMessage(e)));
    }
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCount event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final count = await _repository.getUnreadCount();
      if (state is NotificationsLoaded) {
        emit((state as NotificationsLoaded).copyWith(unreadCount: count));
      } else {
        emit(UnreadCountLoaded(count));
      }
    } catch (_) {
      // Silently fail for unread count
    }
  }

  Future<void> _onMarkNotificationRead(
    MarkNotificationRead event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await _repository.markAsRead(event.notificationId);

      if (state is NotificationsLoaded) {
        final currentState = state as NotificationsLoaded;
        final updated = currentState.notifications
            .map((n) => n.uuid == event.notificationId
                ? n.copyWith(isRead: true)
                : n)
            .toList();

        emit(currentState.copyWith(
          notifications: updated,
          unreadCount: (currentState.unreadCount - 1).clamp(0, 999999),
        ));
      }
    } catch (_) {}
  }

  Future<void> _onMarkAllNotificationsRead(
    MarkAllNotificationsRead event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await _repository.markAllAsRead();

      if (state is NotificationsLoaded) {
        final currentState = state as NotificationsLoaded;
        final updated = currentState.notifications
            .map((n) => n.copyWith(isRead: true))
            .toList();

        emit(currentState.copyWith(notifications: updated, unreadCount: 0));
      }
    } catch (_) {}
  }
}
