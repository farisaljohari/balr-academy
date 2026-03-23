import 'package:equatable/equatable.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/entities/plan_summary.dart';

abstract class PlansState extends Equatable {
  const PlansState();

  @override
  List<Object?> get props => [];
}

class PlansInitial extends PlansState {
  const PlansInitial();
}

class PlansLoading extends PlansState {
  const PlansLoading();
}

class PlansNoPlan extends PlansState {
  const PlansNoPlan();
}

class PlansLoaded extends PlansState {
  final TrainingPlan plan;

  const PlansLoaded(this.plan);

  @override
  List<Object?> get props => [plan];
}

class PlansCreating extends PlansState {
  const PlansCreating();
}

class PlansCompleted extends PlansState {
  final TrainingPlan plan;
  final PlanSummary summary;

  const PlansCompleted({required this.plan, required this.summary});

  @override
  List<Object?> get props => [plan, summary];
}

class PlansEditing extends PlansState {
  const PlansEditing();
}

class PlansError extends PlansState {
  final String message;

  const PlansError(this.message);

  @override
  List<Object?> get props => [message];
}
