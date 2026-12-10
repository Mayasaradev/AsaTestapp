import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Kartu skor besar di bagian atas Result Screen. Angka pakai Inter
/// supaya konsisten dengan DESIGN.md Clearday (figure size).
class ScoreDisplay extends StatelessWidget {
  final int score;
  final int total;

  const ScoreDisplay({super.key, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    final isGood = percentage >= 70;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: isGood ? AppColors.successContainer : AppColors.surfaceTray,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        children: [
          Text(
            '$percentage%',
            style: TextStyle(
              fontSize: AppSizes.fontHeadline,
              fontWeight: FontWeight.w600,
              color: isGood ? AppColors.success : AppColors.onSurface,
              letterSpacing: -0.03,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            '$score dari $total soal benar',
            style: const TextStyle(
              fontSize: AppSizes.fontBody,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
