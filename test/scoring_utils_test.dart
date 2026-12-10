import 'package:flutter_test/flutter_test.dart';

import 'package:asatest/core/utils/scoring_utils.dart';
import 'package:asatest/data/models/question.dart';

void main() {
  group('ScoringUtils multiple choice', () {
    final question = Question(
      type: QuestionType.multipleChoice,
      question: '2 + 2 = ?',
      options: const ['3', '4', '5'],
      correctAnswer: '4',
    );

    test('jawaban sama persis dianggap benar', () {
      expect(
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: '4'),
        isTrue,
      );
    });

    test('jawaban berbeda dianggap salah', () {
      expect(
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: '3'),
        isFalse,
      );
    });
  });

  group('ScoringUtils short answer', () {
    final question = Question(
      type: QuestionType.shortAnswer,
      question: 'Ibu kota Indonesia?',
      correctAnswer: 'Jakarta',
    );

    test('case-insensitive dianggap benar', () {
      expect(
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: 'jakarta'),
        isTrue,
      );
    });

    test('spasi berlebih dipangkas', () {
      expect(
        ScoringUtils.isAnswerCorrect(
          question: question,
          userAnswer: '  JAKARTA  ',
        ),
        isTrue,
      );
    });

    test('tanda baca diabaikan', () {
      expect(
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: 'Jakarta.'),
        isTrue,
      );
    });

    test('jawaban jauh berbeda dianggap salah', () {
      expect(
        ScoringUtils.isAnswerCorrect(question: question, userAnswer: 'Bandung'),
        isFalse,
      );
    });

    test('satu typo pada jawaban panjang masih ditoleransi', () {
      final long = Question(
        type: QuestionType.shortAnswer,
        question: 'Hewan peliharaan?',
        correctAnswer: 'kucing',
      );
      expect(
        ScoringUtils.isAnswerCorrect(question: long, userAnswer: 'kucin'),
        isTrue,
      );
    });

    test('jawaban pendek tidak toleransi typo', () {
      final short = Question(
        type: QuestionType.shortAnswer,
        question: 'Kode?',
        correctAnswer: 'abc',
      );
      expect(
        ScoringUtils.isAnswerCorrect(question: short, userAnswer: 'abd'),
        isFalse,
      );
    });
  });
}
