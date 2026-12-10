import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/exercise_set.dart';
import '../../../data/repositories/exercise_repository.dart';

class HomeController extends AsyncNotifier<List<ExerciseSet>> {
  @override
  Future<List<ExerciseSet>> build() {
    return ExerciseRepository().getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ExerciseRepository().getAll());
  }

  Future<void> delete(int id) async {
    await ExerciseRepository().delete(id);
    await refresh();
  }
}

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, List<ExerciseSet>>(
  HomeController.new,
);
