import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/scoring_utils.dart';
import '../../../data/models/attempt.dart';
import '../../../data/models/exercise_set.dart';
import '../../../data/models/question.dart';
import '../../../data/repositories/attempt_repository.dart';

/// State satu sesi latihan. Semua field immutable, diubah lewat copyWith.
class ExerciseState {
  final ExerciseSet exercise;
  final int currentIndex;
  final Map<int, String> answers;
  final Map<int, bool> correctness;
  final DateTime startedAt;
  final bool submitted;
  final Attempt? result;

  const ExerciseState({
    required this.exercise,
    required this.currentIndex,
    required this.answers,
    required this.correctness,
    required this.startedAt,
    this.submitted = false,
    this.result,
  });

  Question get currentQuestion => exercise.questions[currentIndex];
  int get totalQuestions => exercise.questions.length;
  bool get isLast => currentIndex >= totalQuestions - 1;
  bool get hasAnsweredCurrent => answers.containsKey(currentIndex);
  bool get isCurrentCorrect => correctness[currentIndex] ?? false;

  ExerciseState copyWith({
    int? currentIndex,
    Map<int, String>? answers,
    Map<int, bool>? correctness,
    bool? submitted,
    Attempt? result,
  }) =>
      ExerciseState(
        exercise: exercise,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
        correctness: correctness ?? this.correctness,
        startedAt: startedAt,
        submitted: submitted ?? this.submitted,
        result: result ?? this.result,
      );
}

class ExerciseController extends Notifier<ExerciseState?> {
  @override
  ExerciseState? build() => null;

  void start(ExerciseSet exercise) {
    state = ExerciseState(
      exercise: exercise,
      currentIndex: 0,
      answers: const {},
      correctness: const {},
      startedAt: DateTime.now(),
    );
  }

  /// Dipanggil setiap kali user memilih opsi atau menekan Periksa.
  /// Menyimpan jawaban sekaligus menilai, agar feedback bisa tampil langsung.
  void answer(String value) {
    final s = state;
    if (s == null) return;
    final question = s.currentQuestion;
    final isCorrect =
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: value);
    final nextAnswers = Map<int, String>.from(s.answers)..[s.currentIndex] = value;
    final nextCorrectness =
        Map<int, bool>.from(s.correctness)..[s.currentIndex] = isCorrect;
    state = s.copyWith(answers: nextAnswers, correctness: nextCorrectness);
  }

  void next() {
    final s = state;
    if (s == null || s.isLast) return;
    state = s.copyWith(currentIndex: s.currentIndex + 1);
  }

  void previous() {
    final s = state;
    if (s == null || s.currentIndex == 0) return;
    state = s.copyWith(currentIndex: s.currentIndex - 1);
  }

  /// Menghitung skor akhir dan menyimpannya ke riwayat.
  Future<Attempt> finish() async {
    final s = state;
    if (s == null) {
      throw StateError('finish() dipanggil tanpa state latihan.');
    }
    final correctCount = s.correctness.values.where((v) => v).length;
    final records = <AnswerRecord>[];
    for (var i = 0; i < s.exercise.questions.length; i++) {
      final q = s.exercise.questions[i];
      records.add(AnswerRecord(
        questionId: q.id ?? i,
        userAnswer: s.answers[i] ?? '',
        isCorrect: s.correctness[i] ?? false,
      ));
    }
    final attempt = Attempt(
      exerciseSetId: s.exercise.id ?? 0,
      exerciseTitle: s.exercise.title,
      startedAt: s.startedAt,
      finishedAt: DateTime.now(),
      score: correctCount,
      totalQuestions: s.totalQuestions,
      answers: records,
    );
    await AttemptRepository().save(attempt);
    state = s.copyWith(submitted: true, result: attempt);
    return attempt;
  }

  void reset() {
    state = null;
  }
}

final exerciseControllerProvider =
    NotifierProvider<ExerciseController, ExerciseState?>(
  ExerciseController.new,
);
