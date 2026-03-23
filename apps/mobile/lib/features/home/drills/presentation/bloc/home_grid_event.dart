import 'package:equatable/equatable.dart';

abstract class HomeGridEvent extends Equatable {
  const HomeGridEvent();
  @override
  List<Object?> get props => [];
}

class HomeGridLoadCategories extends HomeGridEvent {
  const HomeGridLoadCategories();
}

class HomeGridLoadDrillsForMain extends HomeGridEvent {
  final String mainId;
  final String mainTitle;
  const HomeGridLoadDrillsForMain({
    required this.mainId,
    required this.mainTitle,
  });

  @override
  List<Object?> get props => [mainId, mainTitle];
}
