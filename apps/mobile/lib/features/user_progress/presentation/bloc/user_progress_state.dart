import 'package:equatable/equatable.dart';
import '../../data/models/user_progress_model.dart';

abstract class UserProgressState extends Equatable {
  const UserProgressState();

  @override
  List<Object?> get props => [];
}

class UserProgressInitial extends UserProgressState {
  const UserProgressInitial();
}

class UserProgressLoading extends UserProgressState {
  const UserProgressLoading();
}

class UserProgressLoaded extends UserProgressState {
  final UserProgressModel progress;
  final int? previousLevel; // For detecting level ups

  const UserProgressLoaded({
    required this.progress,
    this.previousLevel,
  });

  @override
  List<Object?> get props => [progress, previousLevel];

  bool get hasLeveledUp =>
      previousLevel != null && progress.currentLevel > previousLevel!;
}

class UserProgressError extends UserProgressState {
  final String message;

  const UserProgressError({required this.message});

  @override
  List<Object?> get props => [message];
}
