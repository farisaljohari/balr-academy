import 'package:balr_mobile_app/features/notifications/data/models/app_notification_model.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';

class NotificationsRemoteDataSource {
  final HTTPService _httpService = HTTPService();

  Future<({List<AppNotificationModel> notifications, int total, int totalPages})>
      getNotifications({int page = 1, int limit = 20}) async {
    final response = await _httpService.get(
      path: '${ApiEndpoints.getNotifications}?page=$page&limit=$limit',
      expectedResponseModel: (data) => data,
    );

    final List<dynamic> items = response['data'] ?? [];
    final pagination = response['pagination'] ?? {};

    return (
      notifications:
          items.map((e) => AppNotificationModel.fromJson(e)).toList(),
      total: (pagination['total'] as int?) ?? 0,
      totalPages: (pagination['totalPages'] as int?) ?? 0,
    );
  }

  Future<int> getUnreadCount() async {
    final response = await _httpService.get(
      path: ApiEndpoints.getUnreadCount,
      expectedResponseModel: (data) => data,
    );
    return response['data']?['count'] ?? 0;
  }

  Future<void> markAsRead(String notificationId) async {
    await _httpService.patch(
      path: ApiEndpoints.markNotificationRead(notificationId),
      expectedResponseModel: (data) => data,
    );
  }

  Future<void> markAllAsRead() async {
    await _httpService.patch(
      path: ApiEndpoints.markAllNotificationsRead,
      expectedResponseModel: (data) => data,
    );
  }
}
