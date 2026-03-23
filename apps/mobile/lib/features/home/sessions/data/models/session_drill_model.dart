import '../../domain/entities/session_drill.dart';

class SessionDrillModel {
  final String uuid;
  final String sessionId;
  final String drillId;
  final int order;
  final Map<String, dynamic>? drill;

  const SessionDrillModel({
    required this.uuid,
    required this.sessionId,
    required this.drillId,
    required this.order,
    this.drill,
  });

  factory SessionDrillModel.fromJson(Map<String, dynamic> json) {
    return SessionDrillModel(
      uuid: json['uuid'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      drillId: json['drillId'] as String,
      order: json['order'] as int,
      drill: json['drill'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'sessionId': sessionId,
        'drillId': drillId,
        'order': order,
        'drill': drill,
      };

  SessionDrill get entity => SessionDrill(
        uuid: uuid,
        sessionId: sessionId,
        drillId: drillId,
        order: order,
        drill: drill,
      );
}

