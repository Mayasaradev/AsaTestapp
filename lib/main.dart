import 'package:flutter/material.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_sizes.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/models/attempt.dart';
import 'data/models/exercise_set.dart';
import 'data/models/question.dart';
import 'data/repositories/attempt_repository.dart';
import 'data/repositories/exercise_repository.dart';

void main() {
  runApp(const BootstrapApp());
}

class BootstrapApp extends StatelessWidget {
  const BootstrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const BootstrapScreen(),
    );
  }
}

enum BootstrapState { idle, loading, success, error }

class BootstrapScreen extends StatefulWidget {
  const BootstrapScreen({super.key});

  @override
  State<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends State<BootstrapScreen> {
  final _exerciseRepo = ExerciseRepository();
  final _attemptRepo = AttemptRepository();

  BootstrapState _state = BootstrapState.idle;
  String _message = AppStrings.stateIdle;
  List<ExerciseSet> _sets = [];
  List<Attempt> _attempts = [];

  Future<void> _runTest() async {
    setState(() {
      _state = BootstrapState.loading;
      _message = AppStrings.stateLoading;
    });

    try {
      final sample = ExerciseSet(
        title: 'Latihan Contoh Matematika',
        description: 'Dibuat dari Bootstrap Test Sesi 1',
        topic: 'Matematika',
        authorName: 'Tester',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        questions: [
          Question(
            type: QuestionType.multipleChoice,
            question: '1 + 1 = ?',
            options: const ['1', '2', '3', '4'],
            correctAnswer: '2',
            order: 0,
          ),
          Question(
            type: QuestionType.shortAnswer,
            question: 'Ibu kota Indonesia?',
            correctAnswer: 'Jakarta',
            order: 1,
          ),
        ],
      );

      final id = await _exerciseRepo.save(sample);
      final saved = await _exerciseRepo.getById(id);
      final all = await _exerciseRepo.getAll();

      final attempt = Attempt(
        exerciseSetId: id,
        exerciseTitle: sample.title,
        startedAt: DateTime.now(),
        finishedAt: DateTime.now(),
        score: 1,
        totalQuestions: 2,
      );
      await _attemptRepo.save(attempt);
      final history = await _attemptRepo.getHistory();

      setState(() {
        _sets = all;
        _attempts = history;
        _state = BootstrapState.success;
        _message = 'Berhasil. ID baru: $id, judul: ${saved?.title}, '
            'soal tersimpan: ${saved?.questions.length}, '
            'total latihan: ${all.length}, total riwayat: ${history.length}.';
      });
    } catch (e) {
      setState(() {
        _state = BootstrapState.error;
        _message = 'Error: $e';
      });
    }
  }

  Future<void> _reload() async {
    setState(() {
      _state = BootstrapState.loading;
      _message = AppStrings.stateLoading;
    });
    try {
      final all = await _exerciseRepo.getAll();
      final history = await _attemptRepo.getHistory();
      setState(() {
        _sets = all;
        _attempts = history;
        _state = all.isEmpty ? BootstrapState.idle : BootstrapState.success;
        _message = all.isEmpty
            ? AppStrings.stateEmpty
            : 'Muat ulang selesai. ${all.length} latihan dimuat.';
      });
    } catch (e) {
      setState(() {
        _state = BootstrapState.error;
        _message = 'Error: $e';
      });
    }
  }

  Future<void> _clearAll() async {
    setState(() {
      _state = BootstrapState.loading;
      _message = AppStrings.stateLoading;
    });
    try {
      for (final s in _sets) {
        if (s.id != null) await _exerciseRepo.delete(s.id!);
      }
      setState(() {
        _sets = [];
        _attempts = [];
        _state = BootstrapState.idle;
        _message = 'Database dibersihkan. Tekan Jalankan Test untuk memulai.';
      });
    } catch (e) {
      setState(() {
        _state = BootstrapState.error;
        _message = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _state == BootstrapState.loading;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.bootstrapTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatusCard(),
              const SizedBox(height: AppSizes.base),
              ElevatedButton(
                onPressed: busy ? null : _runTest,
                child: busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text(AppStrings.runTest),
              ),
              const SizedBox(height: AppSizes.sm),
              OutlinedButton(
                onPressed: busy ? null : _reload,
                child: const Text(AppStrings.reloadData),
              ),
              const SizedBox(height: AppSizes.sm),
              OutlinedButton(
                onPressed: busy ? null : _clearAll,
                child: const Text(AppStrings.clearData),
              ),
              const SizedBox(height: AppSizes.lg),
              if (_sets.isEmpty)
                _buildEmptySection()
              else
                _buildExerciseList(),
              if (_attempts.isNotEmpty) ...[
                const SizedBox(height: AppSizes.lg),
                _buildAttemptList(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    Color bg;
    Color fg;
    IconData icon;
    switch (_state) {
      case BootstrapState.idle:
        bg = AppColors.surfaceTray;
        fg = AppColors.onSurfaceVariant;
        icon = Icons.info_outline;
        break;
      case BootstrapState.loading:
        bg = AppColors.tint;
        fg = AppColors.primary;
        icon = Icons.hourglass_top;
        break;
      case BootstrapState.success:
        bg = AppColors.successContainer;
        fg = AppColors.success;
        icon = Icons.check_circle_outline;
        break;
      case BootstrapState.error:
        bg = AppColors.errorContainer;
        fg = AppColors.error;
        icon = Icons.error_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(
              _message,
              style: TextStyle(color: fg, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySection() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: const [
          Icon(Icons.library_books_outlined,
              size: 40, color: AppColors.onSurfaceVariant),
          SizedBox(height: AppSizes.md),
          Text(
            AppStrings.noExercises,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Latihan Tersimpan (${_sets.length})',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSizes.sm),
        for (final s in _sets) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          )),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    '${s.questions.length} soal'
                    '${s.topic != null ? " - ${s.topic}" : ""}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
        ],
      ],
    );
  }

  Widget _buildAttemptList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Riwayat (${_attempts.length})',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSizes.sm),
        for (final a in _attempts) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Row(
                children: [
                  Expanded(
                    child: Text(a.exerciseTitle,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  Text('${a.score}/${a.totalQuestions}',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
        ],
      ],
    );
  }
}
