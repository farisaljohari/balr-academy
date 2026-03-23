import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_grid_event.dart';
import 'home_grid_state.dart';
import '../../data/repositories/main_drills_repository_impl.dart';
import '../../domain/repositories/main_drills_repository.dart';

class HomeGridBloc extends Bloc<HomeGridEvent, HomeGridState> {
  final MainDrillsRepository repo;

  HomeGridBloc({MainDrillsRepository? repository})
    : repo = repository ?? MainDrillsRepositoryImpl(),
      super(const HomeGridState(isLoading: true)) {
    on<HomeGridLoadCategories>(_onLoadCategories);
    on<HomeGridLoadDrillsForMain>(_onLoadDrillsForMain);
  }

  Future<void> _onLoadCategories(
    HomeGridLoadCategories event,
    Emitter<HomeGridState> emit,
  ) async {
    try {
      emit(
        state.copyWith(isLoading: true, isFailure: false, errorMessage: null),
      );
      final items = await repo.getMainDrills();

      final categories = items
          .map((e) => {'id': e.id, 'title': e.title, 'image': e.image})
          .toList(growable: false);

      emit(state.copyWith(isLoading: false, categories: categories));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isFailure: true,
          errorMessage: 'Failed to load main drills: $e',
        ),
      );
    }
  }

  Future<void> _onLoadDrillsForMain(
    HomeGridLoadDrillsForMain event,
    Emitter<HomeGridState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          drillsLoading: true,
          currentMainId: event.mainId,
          currentMainTitle: event.mainTitle,
          errorMessage: null,
        ),
      );
      final list = await repo.getDrillsForMain(event.mainId);

      // Debug: Print API response
      print('========== DRILLS API RESPONSE ==========');
      print('Total drills loaded: ${list.length}');
      for (var drill in list) {
        print('---');
        print('Drill Title: ${drill['title']}');
        print('Show Title: ${drill['showTitle']}');
        print('Show Title Type: ${drill['showTitle'].runtimeType}');
      }
      print('=========================================');

      emit(state.copyWith(drillsLoading: false, drills: list));
    } catch (e) {
      emit(
        state.copyWith(
          drillsLoading: false,
          drills: const [],
          isFailure: true,
          errorMessage: 'Failed to load drills: $e',
        ),
      );
    }
  }
}
