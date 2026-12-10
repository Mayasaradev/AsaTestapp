import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/exercise_set.dart';

enum ExerciseAction { export, delete }

/// Satu baris latihan di Home. Ketuk untuk buka, menu kanan untuk aksi.
class ExerciseListTile extends StatelessWidget {
  final ExerciseSet exercise;
  final VoidCallback onTap;
  final ValueChanged<ExerciseAction> onAction;

  const ExerciseListTile({
    super.key,
    required this.exercise,
    required this.onTap,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final topic = exercise.topic;
    final subtitle = [
      '${exercise.questions.length} soal',
      if (topic != null && topic.isNotEmpty) topic,
    ].join(' - ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.fromLTRB(
            AppSizes.base,
            AppSizes.base,
            AppSizes.xs,
            AppSizes.base,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.title,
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
                      subtitle,
                      style: const TextStyle(
                        fontSize: AppSizes.fontLabel,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<ExerciseAction>(
                tooltip: 'Aksi',
                icon: const Icon(Icons.more_vert, color: AppColors.onSurfaceVariant),
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: ExerciseAction.export,
                    child: Row(
                      children: [
                        Icon(Icons.download_outlined, size: 18),
                        SizedBox(width: AppSizes.sm),
                        Text('Export ZIP'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: ExerciseAction.delete,
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18),
                        SizedBox(width: AppSizes.sm),
                        Text('Hapus'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
