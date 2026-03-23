import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  final String uuid;
  final String type;
  final String title;
  final String body;
  final String? referenceType;
  final String? referenceId;
  final bool isRead;
  final bool isSent;
  final DateTime scheduledAt;
  final DateTime? sentAt;
  final DateTime createdAt;

  const AppNotification({
    required this.uuid,
    required this.type,
    required this.title,
    required this.body,
    this.referenceType,
    this.referenceId,
    required this.isRead,
    required this.isSent,
    required this.scheduledAt,
    this.sentAt,
    required this.createdAt,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      uuid: uuid,
      type: type,
      title: title,
      body: body,
      referenceType: referenceType,
      referenceId: referenceId,
      isRead: isRead ?? this.isRead,
      isSent: isSent,
      scheduledAt: scheduledAt,
      sentAt: sentAt,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [uuid, isRead];
}
