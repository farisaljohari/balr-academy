import 'package:balr_mobile_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:balr_mobile_app/features/notifications/domain/entities/app_notification.dart';
import 'package:balr_mobile_app/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource _remoteDataSource;

  NotificationsRepositoryImpl({
    NotificationsRemoteDataSource? remoteDataSource,
  }) : _remoteDataSource = remoteDataSource ?? NotificationsRemoteDataSource();

  @override
  Future<({List<AppNotification> notifications, int total, int totalPages})>
      getNotifications({int page = 1, int limit = 20}) {
    return _remoteDataSource.getNotifications(page: page, limit: limit);
  }

  @override
  Future<int> getUnreadCount() {
    return _remoteDataSource.getUnreadCount();
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return _remoteDataSource.markAsRead(notificationId);
  }

  @override
  Future<void> markAllAsRead() {
    return _remoteDataSource.markAllAsRead();
  }
}
