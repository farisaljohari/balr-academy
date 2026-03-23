import 'package:balr_mobile_app/features/notifications/domain/entities/app_notification.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.uuid,
    required super.type,
    required super.title,
    required super.body,
    super.referenceType,
    super.referenceId,
    required super.isRead,
    required super.isSent,
    required super.scheduledAt,
    super.sentAt,
    required super.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      uuid: json['uuid'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      referenceType: json['referenceType'],
      referenceId: json['referenceId'],
      isRead: json['isRead'] ?? false,
      isSent: json['isSent'] ?? false,
      scheduledAt: DateTime.parse(json['scheduledAt']),
      sentAt: json['sentAt'] != null ? DateTime.parse(json['sentAt']) : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
