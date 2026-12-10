import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/attempt.dart';
import '../logic/history_controller.dart';
import '../widgets/history_list_tile.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Attempt attempt,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus riwayat'),
        content: Text(
          'Hapus riwayat "${attempt.exerciseTitle}" tanggal ${attempt.startedAt.toLocal()}?',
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
    if (ok == true && attempt.id != null) {
      await ref.read(historyControllerProvider.notifier).delete(attempt.id!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyControllerProvider);

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(historyControllerProvider.notifier).refresh(),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Text(
              'Gagal memuat riwayat: $e',
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ),
        ),
        data: (attempts) {
          if (attempts.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(AppSizes.base),
              children: const [
                _EmptyHistory(),
              ],
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSizes.base),
                itemCount: attempts.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.sm),
                itemBuilder: (_, i) => HistoryListTile(
                  attempt: attempts[i],
                  onDelete: () => _confirmDelete(context, ref, attempts[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: const [
          Icon(Icons.history,
              size: 44, color: AppColors.onSurfaceVariant),
          SizedBox(height: AppSizes.md),
          Text(
            'Belum ada riwayat',
            style: TextStyle(
              fontSize: AppSizes.fontBodyLg,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            'Riwayat muncul setelah kamu menyelesaikan satu latihan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.fontLabel,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
