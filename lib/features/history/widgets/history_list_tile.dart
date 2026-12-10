import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/attempt.dart';

/// Satu baris riwayat. Menampilkan judul latihan, tanggal, dan skor.
class HistoryListTile extends StatelessWidget {
  final Attempt attempt;
  final VoidCallback onDelete;

  const HistoryListTile({
    super.key,
    required this.attempt,
    required this.onDelete,
  });

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = months[dt.month - 1];
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$d $m ${dt.year} - $h:$mi';
  }

  @override
  Widget build(BuildContext context) {
    final pct = attempt.percentage;
    final good = pct >= 70;
    final scoreColor = good ? AppColors.success : AppColors.error;
    final scoreBg =
        good ? AppColors.successContainer : AppColors.errorContainer;

    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scoreBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Text(
              '$pct%',
              style: TextStyle(
                fontSize: AppSizes.fontBody,
                fontWeight: FontWeight.w700,
                color: scoreColor,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.exerciseTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  '${attempt.score}/${attempt.totalQuestions} benar - ${_formatDate(attempt.startedAt)}',
                  style: const TextStyle(
                    fontSize: AppSizes.fontLabel,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Hapus riwayat',
            icon: const Icon(Icons.delete_outline,
                color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
