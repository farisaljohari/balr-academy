import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/plans_repository.dart';
import 'plans_event.dart';
import 'plans_state.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final PlansRepository repository;

  PlansBloc({required this.repository}) : super(const PlansInitial()) {
    on<LoadActivePlan>(_onLoadActivePlan);
    on<CreatePlan>(_onCreatePlan);
    on<DeletePlan>(_onDeletePlan);
    on<MarkDayComplete>(_onMarkDayComplete);
    on<AddEvent>(_onAddEvent);
    on<DeleteEvent>(_onDeleteEvent);
    on<RefreshPlan>(_onRefreshPlan);
    on<DismissCompletedPlan>(_onDismissCompletedPlan);
    on<EditPlan>(_onEditPlan);
  }

  Future<void> _onLoadActivePlan(
    LoadActivePlan event,
    Emitter<PlansState> emit,
  ) async {
    emit(const PlansLoading());
    try {
      final plan = await repository.getActivePlan();
      if (plan != null) {
        // Check if plan end date has passed
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final endDate = DateTime(plan.endDate.year, plan.endDate.month, plan.endDate.day);
        if (today.isAfter(endDate)) {
          // End date passed — finalize and show summary
          await repository.finalizePlan(plan.uuid);
          final summary = await repository.getPlanSummary(plan.uuid);
          emit(PlansCompleted(plan: plan, summary: summary));
        } else {
          emit(PlansLoaded(plan));
        }
        return;
      }

      // No active plan — check for recently completed plan
      final completedPlan = await repository.getLastCompletedPlan();
      if (completedPlan != null) {
        final summary = await repository.getPlanSummary(completedPlan.uuid);
        emit(PlansCompleted(plan: completedPlan, summary: summary));
      } else {
        emit(const PlansNoPlan());
      }
    } catch (e) {
      emit(PlansError(extractErrorMessage(e)));
    }
  }

  Future<void> _onCreatePlan(
    CreatePlan event,
    Emitter<PlansState> emit,
  ) async {
    emit(const PlansCreating());
    try {
      final plan = await repository.createTrainingPlan(
        durationDays: event.durationDays,
        daysPerWeek: event.daysPerWeek,
        preferredDays: event.preferredDays,
        level: event.level,
      );
      emit(PlansLoaded(plan));
    } catch (e) {
      emit(PlansError(extractErrorMessage(e)));
    }
  }

  Future<void> _onDeletePlan(
    DeletePlan event,
    Emitter<PlansState> emit,
  ) async {
    try {
      await repository.cancelTrainingPlan(event.planId);
      emit(const PlansNoPlan());
    } catch (e) {
      emit(PlansError(extractErrorMessage(e)));
    }
  }

  Future<void> _onMarkDayComplete(
    MarkDayComplete event,
    Emitter<PlansState> emit,
  ) async {
    final currentState = state;
    try {
      await repository.markDayComplete(event.planId, event.dayId);
      // Reload the plan to get fresh data
      final plan = await repository.getActivePlan();
      if (plan != null) {
        emit(PlansLoaded(plan));
      }
    } catch (e) {
      // Restore current state on error
      if (currentState is PlansLoaded) {
        emit(currentState);
      }
    }
  }

  Future<void> _onAddEvent(
    AddEvent event,
    Emitter<PlansState> emit,
  ) async {
    final currentState = state;
    try {
      await repository.addEvent(
        title: event.title,
        date: event.date,
        note: event.note,
        color: event.color,
      );
      // Reload plan to get fresh events
      final plan = await repository.getActivePlan();
      if (plan != null) {
        emit(PlansLoaded(plan));
      }
    } catch (e) {
      if (currentState is PlansLoaded) {
        emit(currentState);
      }
    }
  }

  Future<void> _onDeleteEvent(
    DeleteEvent event,
    Emitter<PlansState> emit,
  ) async {
    final currentState = state;
    try {
      await repository.deleteEvent(event.eventId);
      final plan = await repository.getActivePlan();
      if (plan != null) {
        emit(PlansLoaded(plan));
      }
    } catch (e) {
      if (currentState is PlansLoaded) {
        emit(currentState);
      }
    }
  }

  Future<void> _onRefreshPlan(
    RefreshPlan event,
    Emitter<PlansState> emit,
  ) async {
    try {
      final plan = await repository.getActivePlan();
      if (plan != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final endDate = DateTime(plan.endDate.year, plan.endDate.month, plan.endDate.day);
        if (today.isAfter(endDate)) {
          await repository.finalizePlan(plan.uuid);
          final summary = await repository.getPlanSummary(plan.uuid);
          emit(PlansCompleted(plan: plan, summary: summary));
        } else {
          emit(PlansLoaded(plan));
        }
        return;
      }

      final completedPlan = await repository.getLastCompletedPlan();
      if (completedPlan != null) {
        final summary = await repository.getPlanSummary(completedPlan.uuid);
        emit(PlansCompleted(plan: completedPlan, summary: summary));
      } else {
        emit(const PlansNoPlan());
      }
    } catch (e) {
      emit(PlansError(extractErrorMessage(e)));
    }
  }

  Future<void> _onDismissCompletedPlan(
    DismissCompletedPlan event,
    Emitter<PlansState> emit,
  ) async {
    final currentState = state;
    if (currentState is PlansCompleted) {
      try {
        await repository.dismissCompletedPlan(currentState.plan.uuid);
      } catch (_) {
        // Even if dismiss fails, move to no plan state
      }
    }
    emit(const PlansNoPlan());
  }

  Future<void> _onEditPlan(
    EditPlan event,
    Emitter<PlansState> emit,
  ) async {
    final currentState = state;
    emit(const PlansEditing());
    try {
      final plan = await repository.editTrainingPlan(
        planId: event.planId,
        durationDays: event.durationDays,
        daysPerWeek: event.daysPerWeek,
        preferredDays: event.preferredDays,
      );
      emit(PlansLoaded(plan));
    } catch (e) {
      if (currentState is PlansLoaded) {
        emit(currentState);
      }
      emit(PlansError(extractErrorMessage(e)));
    }
  }
}
