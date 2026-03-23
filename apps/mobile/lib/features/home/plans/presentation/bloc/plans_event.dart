import 'package:equatable/equatable.dart';

abstract class PlansEvent extends Equatable {
  const PlansEvent();

  @override
  List<Object?> get props => [];
}

class LoadActivePlan extends PlansEvent {
  const LoadActivePlan();
}

class CreatePlan extends PlansEvent {
  final int durationDays;
  final int daysPerWeek;
  final List<String> preferredDays;
  final String level;

  const CreatePlan({
    required this.durationDays,
    required this.daysPerWeek,
    required this.preferredDays,
    required this.level,
  });

  @override
  List<Object?> get props => [durationDays, daysPerWeek, preferredDays, level];
}

class DeletePlan extends PlansEvent {
  final String planId;

  const DeletePlan(this.planId);

  @override
  List<Object?> get props => [planId];
}

class MarkDayComplete extends PlansEvent {
  final String planId;
  final String dayId;

  const MarkDayComplete({required this.planId, required this.dayId});

  @override
  List<Object?> get props => [planId, dayId];
}

class AddEvent extends PlansEvent {
  final String title;
  final String date;
  final String? note;
  final String? color;

  const AddEvent({
    required this.title,
    required this.date,
    this.note,
    this.color,
  });

  @override
  List<Object?> get props => [title, date, note, color];
}

class DeleteEvent extends PlansEvent {
  final String eventId;

  const DeleteEvent(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class RefreshPlan extends PlansEvent {
  const RefreshPlan();
}

class DismissCompletedPlan extends PlansEvent {
  const DismissCompletedPlan();
}

class EditPlan extends PlansEvent {
  final String planId;
  final int? durationDays;
  final int? daysPerWeek;
  final List<String>? preferredDays;

  const EditPlan({
    required this.planId,
    this.durationDays,
    this.daysPerWeek,
    this.preferredDays,
  });

  @override
  List<Object?> get props => [planId, durationDays, daysPerWeek, preferredDays];
}
