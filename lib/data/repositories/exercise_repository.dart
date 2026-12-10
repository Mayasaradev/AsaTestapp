import '../models/exercise_set.dart';
import '../services/database_service.dart';

class ExerciseRepository {
  final DatabaseService _db;

  ExerciseRepository({DatabaseService? db})
      : _db = db ?? DatabaseService.instance;

  Future<List<ExerciseSet>> getAll() => _db.getAllExerciseSets();
  Future<ExerciseSet?> getById(int id) => _db.getExerciseSetById(id);
  Future<int> save(ExerciseSet set) => _db.insertExerciseSet(set);
  Future<void> delete(int id) => _db.deleteExerciseSet(id);
}
