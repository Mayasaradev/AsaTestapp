import 'dart:convert';

import '../errors/app_exception.dart';
import '../../data/models/exercise_set.dart';
import '../../data/models/question.dart';

/// Satu baris kesalahan validasi, ditampilkan ke user apa adanya.
class ValidationError {
  final String location;
  final String message;

  ValidationError(this.location, this.message);

  @override
  String toString() => '$location: $message';
}

/// Memvalidasi JSON latihan sebelum disimpan. Menolak dengan daftar error
/// terstruktur supaya user tahu soal mana yang salah, bukan hanya "invalid".
class JsonValidator {
  JsonValidator._();

  static ExerciseSet parse(String raw) {
    if (raw.trim().isEmpty) {
      throw AppException(AppExceptionType.validation, 'JSON masih kosong.');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      throw AppException(
        AppExceptionType.validation,
        'JSON tidak bisa dibaca: ${e.message}. Periksa tanda kutip dan kurung.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw AppException(
        AppExceptionType.validation,
        'JSON harus berupa objek dengan kurung kurawal { }.',
      );
    }

    final errors = <ValidationError>[];

    final title =
        (decoded['judul'] ?? decoded['title'] ?? '').toString().trim();
    if (title.isEmpty) {
      errors.add(ValidationError('judul', 'Judul latihan wajib diisi.'));
    }

    final questionsRaw = decoded['questions'] ?? decoded['soal'];
    if (questionsRaw is! List || questionsRaw.isEmpty) {
      errors.add(ValidationError(
          'questions', 'Harus ada minimal 1 soal dalam daftar questions.'));
    } else {
      for (var i = 0; i < questionsRaw.length; i++) {
        final q = questionsRaw[i];
        if (q is! Map) {
          errors.add(
              ValidationError('questions[$i]', 'Setiap soal harus objek { }.'));
          continue;
        }
        final qMap = Map<String, dynamic>.from(q);
        final question = Question.fromJson(qMap, order: i);

        if (question.question.trim().isEmpty) {
          errors.add(ValidationError(
              'questions[$i].pertanyaan', 'Teks pertanyaan wajib diisi.'));
        }
        if (question.correctAnswer.trim().isEmpty) {
          errors.add(ValidationError('questions[$i].jawaban_benar',
              'Jawaban benar wajib diisi.'));
        }
        if (question.type == QuestionType.multipleChoice) {
          if (question.options.length < 2) {
            errors.add(ValidationError('questions[$i].pilihan',
                'Pilihan ganda butuh minimal 2 opsi.'));
          } else if (!question.options.contains(question.correctAnswer)) {
            errors.add(ValidationError('questions[$i].jawaban_benar',
                'Jawaban benar harus salah satu dari pilihan.'));
          }
        }
      }
    }

    if (errors.isNotEmpty) {
      throw AppException(
        AppExceptionType.validation,
        errors.map((e) => e.toString()).join('\n'),
        errors,
      );
    }

    return ExerciseSet.fromJson(decoded);
  }

  /// Ringkasan singkat untuk preview sebelum simpan.
  static Map<String, dynamic> summarize(ExerciseSet set) {
    final mc = set.questions
        .where((q) => q.type == QuestionType.multipleChoice)
        .length;
    final sa =
        set.questions.where((q) => q.type == QuestionType.shortAnswer).length;
    return {
      'judul': set.title,
      'deskripsi': set.description ?? '',
      'topik': set.topic ?? '',
      'total': set.totalQuestions,
      'multipleChoice': mc,
      'shortAnswer': sa,
      'contohPertanyaan': set.questions.isNotEmpty
          ? set.questions.first.question
          : '',
    };
  }
}
