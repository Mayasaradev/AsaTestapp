enum QuestionType { multipleChoice, shortAnswer }

/// Satu soal latihan. Mendukung pilihan ganda dan isian singkat.
class Question {
  final int? id;
  final int? exerciseSetId;
  final QuestionType type;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String? explanation;
  final int order;

  Question({
    this.id,
    this.exerciseSetId,
    required this.type,
    required this.question,
    this.options = const [],
    required this.correctAnswer,
    this.explanation,
    this.order = 0,
  });

  factory Question.fromJson(Map<String, dynamic> json, {int order = 0}) {
    final typeStr =
        (json['tipe'] ?? json['type'] ?? 'multiple_choice').toString().toLowerCase();
    final type = typeStr == 'short_answer' || typeStr == 'isian_singkat'
        ? QuestionType.shortAnswer
        : QuestionType.multipleChoice;

    final optionsRaw = (json['pilihan'] ?? json['options'] ?? []) as List;
    return Question(
      type: type,
      question: (json['pertanyaan'] ?? json['question'] ?? '').toString(),
      options: optionsRaw.map((e) => e.toString()).toList(),
      correctAnswer:
          (json['jawaban_benar'] ?? json['correct_answer'] ?? '').toString(),
      explanation: (json['pembahasan'] ?? json['explanation'])?.toString(),
      order: order,
    );
  }

  Map<String, dynamic> toJson() => {
        'tipe':
            type == QuestionType.shortAnswer ? 'short_answer' : 'multiple_choice',
        'pertanyaan': question,
        'pilihan': options,
        'jawaban_benar': correctAnswer,
        if (explanation != null) 'pembahasan': explanation,
      };

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        if (exerciseSetId != null) 'exercise_set_id': exerciseSetId,
        'tipe':
            type == QuestionType.shortAnswer ? 'short_answer' : 'multiple_choice',
        'pertanyaan': question,
        'pilihan': options.join('|||'),
        'jawaban_benar': correctAnswer,
        'pembahasan': explanation,
        'urutan': order,
      };

  factory Question.fromMap(Map<String, dynamic> map) {
    final pilihanRaw = (map['pilihan'] as String?) ?? '';
    return Question(
      id: map['id'] as int?,
      exerciseSetId: map['exercise_set_id'] as int?,
      type: map['tipe'] == 'short_answer'
          ? QuestionType.shortAnswer
          : QuestionType.multipleChoice,
      question: map['pertanyaan'] as String,
      options: pilihanRaw.isEmpty ? const [] : pilihanRaw.split('|||'),
      correctAnswer: map['jawaban_benar'] as String,
      explanation: map['pembahasan'] as String?,
      order: (map['urutan'] as int?) ?? 0,
    );
  }

  /// Dipakai di Sesi 3 oleh json_validator.
  bool isValid() {
    if (question.trim().isEmpty) return false;
    if (correctAnswer.trim().isEmpty) return false;
    if (type == QuestionType.multipleChoice) {
      if (options.length < 2) return false;
      if (!options.contains(correctAnswer)) return false;
    }
    return true;
  }
}
