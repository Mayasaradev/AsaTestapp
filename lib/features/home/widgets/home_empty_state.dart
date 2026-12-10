import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({super.key});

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
          Icon(Icons.auto_stories_outlined,
              size: 44, color: AppColors.onSurfaceVariant),
          SizedBox(height: AppSizes.md),
          Text(
            'Belum ada latihan',
            style: TextStyle(
              fontSize: AppSizes.fontBodyLg,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            'Tekan tombol Buat Latihan di bawah untuk mulai.',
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
