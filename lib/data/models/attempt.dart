import 'dart:convert';

class AnswerRecord {
  final int questionId;
  final String userAnswer;
  final bool isCorrect;

  AnswerRecord({
    required this.questionId,
    required this.userAnswer,
    required this.isCorrect,
  });

  Map<String, dynamic> toMap() => {
        'question_id': questionId,
        'user_answer': userAnswer,
        'is_correct': isCorrect ? 1 : 0,
      };

  factory AnswerRecord.fromMap(Map<String, dynamic> map) => AnswerRecord(
        questionId: (map['question_id'] as num).toInt(),
        userAnswer: map['user_answer'] as String,
        isCorrect: (map['is_correct'] as num).toInt() == 1,
      );
}

/// Rekaman satu sesi mengerjakan latihan. Dipakai di Sesi 2 dan Riwayat.
class Attempt {
  final int? id;
  final int exerciseSetId;
  final String exerciseTitle;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int score;
  final int totalQuestions;
  final List<AnswerRecord> answers;

  Attempt({
    this.id,
    required this.exerciseSetId,
    required this.exerciseTitle,
    required this.startedAt,
    this.finishedAt,
    required this.score,
    required this.totalQuestions,
    this.answers = const [],
  });

  int get percentage =>
      totalQuestions == 0 ? 0 : ((score / totalQuestions) * 100).round();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'exercise_set_id': exerciseSetId,
        'exercise_title': exerciseTitle,
        'started_at': startedAt.toIso8601String(),
        'finished_at': finishedAt?.toIso8601String(),
        'score': score,
        'total_questions': totalQuestions,
        'answers_json': jsonEncode(answers.map((a) => a.toMap()).toList()),
      };

  factory Attempt.fromMap(Map<String, dynamic> map) {
    final raw = (map['answers_json'] as String?) ?? '[]';
    final decoded = jsonDecode(raw) as List<dynamic>;
    return Attempt(
      id: map['id'] as int?,
      exerciseSetId: map['exercise_set_id'] as int,
      exerciseTitle: map['exercise_title'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      finishedAt: map['finished_at'] != null
          ? DateTime.parse(map['finished_at'] as String)
          : null,
      score: map['score'] as int,
      totalQuestions: map['total_questions'] as int,
      answers: decoded
          .map((e) => AnswerRecord.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
