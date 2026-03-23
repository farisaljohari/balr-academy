import '../../domain/entities/session_plan.dart';
import 'session_drill_model.dart';

class SessionPlanModel {
  final String uuid;
  final String name;
  final String image;
  final String level; // 'Beginner' or 'Advanced'
  final List<SessionDrillModel>? drills;
  final Map<String, dynamic>? userProgress;
  final String createdAt;
  final String updatedAt;

  const SessionPlanModel({
    required this.uuid,
    required this.name,
    required this.image,
    required this.level,
    this.drills,
    this.userProgress,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SessionPlanModel.fromJson(Map<String, dynamic> json) {
    List<SessionDrillModel>? drillsList;
    if (json['drills'] != null) {
      drillsList = (json['drills'] as List)
          .map((d) => SessionDrillModel.fromJson(d))
          .toList();
    }

    return SessionPlanModel(
      uuid: json['uuid'] as String,
      name: json['name'] as String,
      image: json['image'] as String,
      level: json['level'] as String? ?? 'Beginner',
      drills: drillsList,
      userProgress: json['userProgress'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'name': name,
        'image': image,
        'level': level,
        'drills': drills?.map((d) => d.toJson()).toList(),
        'userProgress': userProgress,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  SessionPlan get entity => SessionPlan(
        uuid: uuid,
        name: name,
        image: image,
        level: level,
        drills: drills?.map((d) => d.entity).toList(),
        completedDrillIds: userProgress?['completedDrillIds'] != null
            ? List<String>.from(userProgress!['completedDrillIds'] as List)
            : [],
        createdAt: createdAt,
      );
}

