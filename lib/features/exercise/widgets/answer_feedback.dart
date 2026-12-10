import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Panel feedback setelah user menjawab. Menampilkan benar atau salah
/// plus jawaban yang diharapkan agar user bisa belajar dari kesalahan.
class AnswerFeedback extends StatelessWidget {
  final bool isCorrect;
  final String correctAnswer;
  final String? explanation;

  const AnswerFeedback({
    super.key,
    required this.isCorrect,
    required this.correctAnswer,
    this.explanation,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        isCorrect ? AppColors.successContainer : AppColors.errorContainer;
    final fg = isCorrect ? AppColors.success : AppColors.error;
    final icon = isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined;
    final title = isCorrect ? 'Jawaban benar' : 'Jawaban belum tepat';

    return Container(
      padding: const EdgeInsets.all(AppSizes.base),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: AppSizes.sm),
              Text(
                title,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontSize: AppSizes.fontBody,
                ),
              ),
            ],
          ),
          if (!isCorrect) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              'Jawaban yang benar: $correctAnswer',
              style: TextStyle(color: fg, fontSize: AppSizes.fontLabel),
            ),
          ],
          if (explanation != null && explanation!.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              explanation!,
              style: const TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: AppSizes.fontLabel,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
