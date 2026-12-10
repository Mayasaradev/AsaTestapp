import '../../data/models/question.dart';

/// Aturan penilaian dari PRD:
/// - Pilihan ganda: exact match.
/// - Isian singkat: case-insensitive, trim, abaikan tanda baca,
///   dan toleransi typo ringan lewat jarak Levenshtein.
class ScoringUtils {
  ScoringUtils._();

  /// Normalisasi jawaban agar "Jakarta", "jakarta.", " JAKARTA " dianggap sama.
  static String normalize(String raw) {
    final lower = raw.toLowerCase().trim();
    final withoutPunctuation = lower.replaceAll(RegExp(r'[^\w\s]'), '');
    return withoutPunctuation.replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Ambang typo berdasarkan panjang jawaban benar.
  /// Jawaban pendek terlalu rawan false positive, jadi ambangnya lebih ketat.
  static int _thresholdFor(int length) {
    if (length <= 3) return 0;
    if (length <= 7) return 1;
    return 2;
  }

  static bool isAnswerCorrect({
    required Question question,
    required String userAnswer,
  }) {
    if (question.type == QuestionType.multipleChoice) {
      return userAnswer == question.correctAnswer;
    }
    final a = normalize(userAnswer);
    final b = normalize(question.correctAnswer);
    if (a.isEmpty || b.isEmpty) return false;
    if (a == b) return true;
    return _levenshtein(a, b) <= _thresholdFor(b.length);
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0);
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final insertCost = current[j - 1] + 1;
        final deleteCost = previous[j] + 1;
        final substituteCost = previous[j - 1] + cost;
        current[j] = [insertCost, deleteCost, substituteCost]
            .reduce((x, y) => x < y ? x : y);
      }
      previous = current;
    }
    return previous[b.length];
  }
}
