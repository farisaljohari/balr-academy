import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:bloc/bloc.dart';
import '../../data/repositories/user_progress_repository.dart';
import 'user_progress_event.dart';
import 'user_progress_state.dart';

class UserProgressBloc extends Bloc<UserProgressEvent, UserProgressState> {
  final UserProgressRepository repository;
  int? _previousLevel;

  UserProgressBloc({required this.repository}) : super(const UserProgressInitial()) {
    on<LoadUserProgress>(_onLoadUserProgress);
    on<RefreshUserProgress>(_onRefreshUserProgress);
  }

  Future<void> _onLoadUserProgress(
    LoadUserProgress event,
    Emitter<UserProgressState> emit,
  ) async {
    emit(const UserProgressLoading());

    try {
      final progress = await repository.getUserProgress();
      _previousLevel = progress.currentLevel;
      emit(UserProgressLoaded(progress: progress));
    } catch (e) {
      emit(UserProgressError(message: extractErrorMessage(e)));
    }
  }

  Future<void> _onRefreshUserProgress(
    RefreshUserProgress event,
    Emitter<UserProgressState> emit,
  ) async {
    // Don't show loading state on refresh, keep current data visible
    final currentState = state;

    try {
      final progress = await repository.getUserProgress();

      // Check if level increased
      int? previousLevel;
      if (currentState is UserProgressLoaded) {
        previousLevel = currentState.progress.currentLevel;
      }

      _previousLevel = progress.currentLevel;
      emit(UserProgressLoaded(
        progress: progress,
        previousLevel: previousLevel,
      ));
    } catch (e) {
      // On refresh error, keep showing current data if available
      if (currentState is UserProgressLoaded) {
        emit(currentState);
      } else {
        emit(UserProgressError(message: extractErrorMessage(e)));
      }
    }
  }
}
