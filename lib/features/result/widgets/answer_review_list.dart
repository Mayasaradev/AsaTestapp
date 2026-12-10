import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/attempt.dart';
import '../../../data/models/exercise_set.dart';

class AnswerReviewList extends StatelessWidget {
  final ExerciseSet exercise;
  final Attempt attempt;

  const AnswerReviewList({
    super.key,
    required this.exercise,
    required this.attempt,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < exercise.questions.length; i++) ...[
          _ReviewTile(
            index: i,
            questionText: exercise.questions[i].question,
            userAnswer: _answerFor(i),
            correctAnswer: exercise.questions[i].correctAnswer,
            isCorrect: _isCorrect(i),
          ),
          if (i < exercise.questions.length - 1)
            const SizedBox(height: AppSizes.sm),
        ],
      ],
    );
  }

  String _answerFor(int index) {
    if (index < attempt.answers.length) {
      return attempt.answers[index].userAnswer;
    }
    return '';
  }

  bool _isCorrect(int index) {
    if (index < attempt.answers.length) {
      return attempt.answers[index].isCorrect;
    }
    return false;
  }
}

class _ReviewTile extends StatelessWidget {
  final int index;
  final String questionText;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;

  const _ReviewTile({
    required this.index,
    required this.questionText,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isCorrect ? AppColors.success : AppColors.error;
    final bg =
        isCorrect ? AppColors.successContainer : AppColors.errorContainer;

    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(
                  isCorrect ? Icons.check : Icons.close,
                  size: 14,
                  color: fg,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  'Soal ${index + 1}: $questionText',
                  style: const TextStyle(
                    fontSize: AppSizes.fontBody,
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            'Jawabanmu: ${userAnswer.isEmpty ? "(kosong)" : userAnswer}',
            style: TextStyle(
              fontSize: AppSizes.fontLabel,
              color: isCorrect ? AppColors.onSurface : fg,
            ),
          ),
          if (!isCorrect) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              'Jawaban benar: $correctAnswer',
              style: const TextStyle(
                fontSize: AppSizes.fontLabel,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
