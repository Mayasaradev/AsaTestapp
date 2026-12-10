import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../../core/errors/app_exception.dart';
import '../models/attempt.dart';
import '../models/exercise_set.dart';
import '../models/question.dart';

/// SQLite lewat sqflite. Di web pakai sqflite_common_ffi_web (IndexedDB),
/// di desktop pakai FFI, di Android pakai sqflite native.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const String _dbName = 'exercise_app.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    try {
      databaseFactory = _resolveFactory();
      final path = await _resolvePath();

      return await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _onCreate,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
      );
    } catch (e) {
      throw AppException(AppExceptionType.storage, 'Gagal membuka database', e);
    }
  }

  DatabaseFactory _resolveFactory() {
    if (kIsWeb) {
      return databaseFactoryFfiWeb;
    }
    if (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      return databaseFactoryFfi;
    }
    return databaseFactory;
  }

  Future<String> _resolvePath() async {
    if (kIsWeb) return _dbName;
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, _dbName);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercise_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT,
        topik TEXT,
        author_name TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_set_id INTEGER NOT NULL,
        tipe TEXT NOT NULL,
        pertanyaan TEXT NOT NULL,
        pilihan TEXT NOT NULL,
        jawaban_benar TEXT NOT NULL,
        pembahasan TEXT,
        urutan INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (exercise_set_id) REFERENCES exercise_sets (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_set_id INTEGER NOT NULL,
        exercise_title TEXT NOT NULL,
        started_at TEXT NOT NULL,
        finished_at TEXT,
        score INTEGER NOT NULL,
        total_questions INTEGER NOT NULL,
        answers_json TEXT NOT NULL
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_questions_set ON questions(exercise_set_id)');
    await db.execute(
        'CREATE INDEX idx_attempts_set ON attempts(exercise_set_id)');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<int> insertExerciseSet(ExerciseSet set) async {
    final db = await database;
    return await db.transaction((txn) async {
      final map = set.toMap()..remove('id');
      final setId = await txn.insert('exercise_sets', map);
      for (var i = 0; i < set.questions.length; i++) {
        final qMap = set.questions[i].toMap()
          ..remove('id')
          ..['exercise_set_id'] = setId
          ..['urutan'] = i;
        await txn.insert('questions', qMap);
      }
      return setId;
    });
  }

  Future<List<ExerciseSet>> getAllExerciseSets() async {
    final db = await database;
    final rows = await db.query('exercise_sets', orderBy: 'updated_at DESC');
    final result = <ExerciseSet>[];
    for (final row in rows) {
      final id = row['id'] as int;
      final questions = await _getQuestionsFor(db, id);
      result.add(ExerciseSet.fromMap(row, questions: questions));
    }
    return result;
  }

  Future<ExerciseSet?> getExerciseSetById(int id) async {
    final db = await database;
    final rows =
        await db.query('exercise_sets', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final questions = await _getQuestionsFor(db, id);
    return ExerciseSet.fromMap(rows.first, questions: questions);
  }

  Future<List<Question>> _getQuestionsFor(Database db, int setId) async {
    final rows = await db.query(
      'questions',
      where: 'exercise_set_id = ?',
      whereArgs: [setId],
      orderBy: 'urutan ASC',
    );
    return rows.map(Question.fromMap).toList();
  }

  Future<void> deleteExerciseSet(int id) async {
    final db = await database;
    await db.delete('exercise_sets', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertAttempt(Attempt attempt) async {
    final db = await database;
    return await db.insert('attempts', attempt.toMap()..remove('id'));
  }

  Future<List<Attempt>> getAttempts({int? exerciseSetId}) async {
    final db = await database;
    final rows = await db.query(
      'attempts',
      where: exerciseSetId != null ? 'exercise_set_id = ?' : null,
      whereArgs: exerciseSetId != null ? [exerciseSetId] : null,
      orderBy: 'started_at DESC',
    );
    return rows.map(Attempt.fromMap).toList();
  }

  Future<void> deleteAttempt(int id) async {
    final db = await database;
    await db.delete('attempts', where: 'id = ?', whereArgs: [id]);
  }
}
