import 'package:balr_mobile_app/features/notifications/domain/entities/app_notification.dart';

abstract class NotificationsRepository {
  Future<({List<AppNotification> notifications, int total, int totalPages})>
      getNotifications({int page, int limit});
  Future<int> getUnreadCount();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
}
