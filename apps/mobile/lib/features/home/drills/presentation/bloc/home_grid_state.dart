import 'package:equatable/equatable.dart';

class HomeGridState extends Equatable {
  final bool isLoading;
  final bool isFailure;
  final String? errorMessage;

  /// Grid categories: كل عنصر فيه title, image, id
  final List<Map<String, String>> categories;

  /// درلز الصفحة الثانية (لـ mainId الحالي)
  final bool drillsLoading;
  final List<Map<String, dynamic>> drills;
  final String? currentMainId;
  final String? currentMainTitle;

  const HomeGridState({
    this.isLoading = false,
    this.isFailure = false,
    this.errorMessage,
    this.categories = const [],
    this.drillsLoading = false,
    this.drills = const [],
    this.currentMainId,
    this.currentMainTitle,
  });

  HomeGridState copyWith({
    bool? isLoading,
    bool? isFailure,
    String? errorMessage,
    List<Map<String, String>>? categories,
    bool? drillsLoading,
    List<Map<String, dynamic>>? drills,
    String? currentMainId,
    String? currentMainTitle,
  }) {
    return HomeGridState(
      isLoading: isLoading ?? this.isLoading,
      isFailure: isFailure ?? this.isFailure,
      errorMessage: errorMessage,
      categories: categories ?? this.categories,
      drillsLoading: drillsLoading ?? this.drillsLoading,
      drills: drills ?? this.drills,
      currentMainId: currentMainId ?? this.currentMainId,
      currentMainTitle: currentMainTitle ?? this.currentMainTitle,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isFailure,
    errorMessage,
    categories,
    drillsLoading,
    drills,
    currentMainId,
    currentMainTitle,
  ];
}
