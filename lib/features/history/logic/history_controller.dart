import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/attempt.dart';
import '../../../data/repositories/attempt_repository.dart';

class HistoryController extends AsyncNotifier<List<Attempt>> {
  @override
  Future<List<Attempt>> build() {
    return AttemptRepository().getHistory();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => AttemptRepository().getHistory());
  }

  Future<void> delete(int id) async {
    await AttemptRepository().delete(id);
    await refresh();
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<Attempt>>(
  HistoryController.new,
);
