import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/exercise_set.dart';
import '../../result/screens/result_screen.dart';
import '../logic/exercise_controller.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/exercise_progress.dart';
import '../widgets/question_view.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  final ExerciseSet exercise;

  const ExerciseScreen({super.key, required this.exercise});

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(exerciseControllerProvider.notifier).start(widget.exercise);
    });
  }

  Future<bool> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari latihan'),
        content: const Text('Progres yang belum selesai akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjutkan Latihan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _handleFinish() async {
    setState(() => _finishing = true);
    try {
      final attempt = await ref.read(exerciseControllerProvider.notifier).finish();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            attempt: attempt,
            exercise: widget.exercise,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan hasil: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exerciseControllerProvider);

    if (state == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final question = state.currentQuestion;
    final answered = state.hasAnsweredCurrent;
    final correct = state.isCurrentCorrect;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await _confirmExit();
        if (leave && mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.exercise.title,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.base),
                    child: ExerciseProgress(
                      current: state.currentIndex,
                      total: state.totalQuestions,
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.base,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          QuestionView(
                            question: question,
                            currentAnswer: state.answers[state.currentIndex],
                            onAnswer: (value) {
                              if (value.trim().isEmpty) return;
                              ref
                                  .read(exerciseControllerProvider.notifier)
                                  .answer(value);
                            },
                          ),
                          if (answered) ...[
                            const SizedBox(height: AppSizes.base),
                            AnswerFeedback(
                              isCorrect: correct,
                              correctAnswer: question.correctAnswer,
                              explanation: question.explanation,
                            ),
                          ],
                          const SizedBox(height: AppSizes.xl),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomBar(state, answered),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ExerciseState state, bool answered) {
    final isLast = state.isLast;
    final label = isLast ? 'Selesai' : 'Lanjut';
    final enabled = answered && !_finishing;

    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight,
          child: ElevatedButton(
            onPressed: enabled
                ? () {
                    if (isLast) {
                      _handleFinish();
                    } else {
                      ref.read(exerciseControllerProvider.notifier).next();
                    }
                  }
                : null,
            child: _finishing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.onPrimary,
                    ),
                  )
                : Text(label),
          ),
        ),
      ),
    );
  }
}
