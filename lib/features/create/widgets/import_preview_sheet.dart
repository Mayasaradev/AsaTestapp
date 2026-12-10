import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/json_validator.dart';
import '../../../data/models/exercise_set.dart';

/// Bottom sheet preview sebelum simpan. Menampilkan ringkasan supaya
/// user bisa memastikan tidak salah tempel JSON dari latihan lain.
class ImportPreviewSheet extends StatelessWidget {
  final ExerciseSet exercise;
  final Future<void> Function() onConfirm;
  final bool saving;

  const ImportPreviewSheet({
    super.key,
    required this.exercise,
    required this.onConfirm,
    required this.saving,
  });

  @override
  Widget build(BuildContext context) {
    final summary = JsonValidator.summarize(exercise);
    final mc = summary['multipleChoice'] as int;
    final sa = summary['shortAnswer'] as int;
    final total = summary['total'] as int;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSizes.base,
          right: AppSizes.base,
          top: AppSizes.base,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.base,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSizes.base),
                  decoration: BoxDecoration(
                    color: AppColors.hairline,
                    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  ),
                ),
              ),
              Text(
                summary['judul'] as String,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if ((summary['deskripsi'] as String).isNotEmpty) ...[
                const SizedBox(height: AppSizes.xs),
                Text(
                  summary['deskripsi'] as String,
                  style: const TextStyle(
                    fontSize: AppSizes.fontLabel,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.lg),
              _InfoRow(
                icon: Icons.help_outline,
                label: 'Total soal',
                value: '$total',
              ),
              const SizedBox(height: AppSizes.sm),
              _InfoRow(
                icon: Icons.radio_button_checked,
                label: 'Pilihan ganda',
                value: '$mc',
              ),
              const SizedBox(height: AppSizes.sm),
              _InfoRow(
                icon: Icons.edit_outlined,
                label: 'Isian singkat',
                value: '$sa',
              ),
              if ((summary['contohPertanyaan'] as String).isNotEmpty) ...[
                const SizedBox(height: AppSizes.lg),
                const Text(
                  'Contoh soal pertama',
                  style: TextStyle(
                    fontSize: AppSizes.fontLabel,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTray,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Text(
                    summary['contohPertanyaan'] as String,
                    style: const TextStyle(
                      fontSize: AppSizes.fontBody,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.xl),
              SizedBox(
                height: AppSizes.buttonHeight,
                child: ElevatedButton(
                  onPressed: saving ? null : onConfirm,
                  child: saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Text('Simpan Latihan'),
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              SizedBox(
                height: AppSizes.buttonHeight,
                child: OutlinedButton(
                  onPressed: saving ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppSizes.fontBody,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppSizes.fontBody,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
