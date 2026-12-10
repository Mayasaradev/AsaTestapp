import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/attempt.dart';
import '../../../data/models/exercise_set.dart';
import '../../exercise/screens/exercise_screen.dart';
import '../widgets/answer_review_list.dart';
import '../widgets/score_display.dart';

class ResultScreen extends StatelessWidget {
  final Attempt attempt;
  final ExerciseSet exercise;

  const ResultScreen({
    super.key,
    required this.attempt,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Latihan'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScoreDisplay(
                    score: attempt.score,
                    total: attempt.totalQuestions,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    'Review Jawaban',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  AnswerReviewList(exercise: exercise, attempt: attempt),
                  const SizedBox(height: AppSizes.xl),
                  SizedBox(
                    height: AppSizes.buttonHeight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ExerciseScreen(exercise: exercise),
                          ),
                        );
                      },
                      child: const Text('Ulangi Latihan'),
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  SizedBox(
                    height: AppSizes.buttonHeight,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Kembali ke Daftar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
