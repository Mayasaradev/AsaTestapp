import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/exercise_set.dart';
import '../../../data/repositories/exercise_repository.dart';
import '../../../data/services/zip_service.dart';
import '../../exercise/screens/exercise_screen.dart';
import '../logic/home_controller.dart';
import '../widgets/exercise_list_tile.dart';
import '../widgets/home_empty_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _export(BuildContext context, ExerciseSet exercise) async {
    if (exercise.id == null) return;
    try {
      final full = await ExerciseRepository().getById(exercise.id!);
      if (full == null) throw 'Latihan tidak ditemukan.';
      final exported = ZipService.exportToBytes(full);
      await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan latihan',
        fileName: exported.fileName,
        bytes: exported.bytes,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal export: $e')),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ExerciseSet exercise,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus latihan'),
        content: Text(
          'Hapus "${exercise.title}"? Riwayat attempt tidak ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true && exercise.id != null) {
      await ref.read(homeControllerProvider.notifier).delete(exercise.id!);
    }
  }

  void _openExercise(BuildContext context, ExerciseSet exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExerciseScreen(exercise: exercise)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(homeControllerProvider.notifier).refresh(),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(
          message: 'Gagal memuat latihan: $e',
          onRetry: () =>
              ref.read(homeControllerProvider.notifier).refresh(),
        ),
        data: (sets) {
          if (sets.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(AppSizes.base),
              children: const [HomeEmptyState()],
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.base,
                  AppSizes.base,
                  AppSizes.base,
                  AppSizes.xxl + AppSizes.lg,
                ),
                itemCount: sets.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.sm),
                itemBuilder: (_, i) {
                  final exercise = sets[i];
                  return ExerciseListTile(
                    exercise: exercise,
                    onTap: () => _openExercise(context, exercise),
                    onAction: (action) {
                      switch (action) {
                        case ExerciseAction.export:
                          _export(context, exercise);
                          break;
                        case ExerciseAction.delete:
                          _confirmDelete(context, ref, exercise);
                          break;
                      }
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 44, color: AppColors.error),
            const SizedBox(height: AppSizes.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.lg),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
