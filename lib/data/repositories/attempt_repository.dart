import '../models/attempt.dart';
import '../services/database_service.dart';

class AttemptRepository {
  final DatabaseService _db;

  AttemptRepository({DatabaseService? db})
      : _db = db ?? DatabaseService.instance;

  Future<int> save(Attempt attempt) => _db.insertAttempt(attempt);
  Future<List<Attempt>> getHistory({int? exerciseSetId}) =>
      _db.getAttempts(exerciseSetId: exerciseSetId);
  Future<void> delete(int id) => _db.deleteAttempt(id);
}
