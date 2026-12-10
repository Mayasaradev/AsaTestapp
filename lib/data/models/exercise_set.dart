import 'question.dart';

/// Satu set latihan berisi kumpulan soal dengan urutan tertentu.
class ExerciseSet {
  final int? id;
  final String title;
  final String? description;
  final String? topic;
  final String? authorName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Question> questions;

  ExerciseSet({
    this.id,
    required this.title,
    this.description,
    this.topic,
    this.authorName,
    required this.createdAt,
    required this.updatedAt,
    this.questions = const [],
  });

  int get totalQuestions => questions.length;

  factory ExerciseSet.fromJson(Map<String, dynamic> json) {
    final questionsRaw =
        (json['questions'] ?? json['soal'] ?? []) as List<dynamic>;
    final questions = <Question>[];
    for (var i = 0; i < questionsRaw.length; i++) {
      questions.add(
        Question.fromJson(questionsRaw[i] as Map<String, dynamic>, order: i),
      );
    }

    final now = DateTime.now();
    return ExerciseSet(
      title: (json['judul'] ?? json['title'] ?? '').toString(),
      description: (json['deskripsi'] ?? json['description'])?.toString(),
      topic: (json['topik'] ?? json['topic'])?.toString(),
      authorName: json['author_name']?.toString(),
      createdAt: now,
      updatedAt: now,
      questions: questions,
    );
  }

  Map<String, dynamic> toJson() => {
        'judul': title,
        if (description != null) 'deskripsi': description,
        if (topic != null) 'topik': topic,
        if (authorName != null) 'author_name': authorName,
        'questions': questions.map((q) => q.toJson()).toList(),
      };

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'judul': title,
        'deskripsi': description,
        'topik': topic,
        'author_name': authorName,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory ExerciseSet.fromMap(
    Map<String, dynamic> map, {
    List<Question>? questions,
  }) =>
      ExerciseSet(
        id: map['id'] as int?,
        title: map['judul'] as String,
        description: map['deskripsi'] as String?,
        topic: map['topik'] as String?,
        authorName: map['author_name'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
        questions: questions ?? const [],
      );

  ExerciseSet copyWith({
    int? id,
    String? title,
    String? description,
    String? topic,
    String? authorName,
    DateTime? updatedAt,
    List<Question>? questions,
  }) =>
      ExerciseSet(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        topic: topic ?? this.topic,
        authorName: authorName ?? this.authorName,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        questions: questions ?? this.questions,
      );
}
