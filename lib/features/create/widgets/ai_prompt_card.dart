import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Kartu berisi prompt siap-copy untuk ditempel ke ChatGPT/AI lain.
/// Ditaruh sebagai ExpansionTile supaya tidak menutupi textarea paste.
class AiPromptCard extends StatelessWidget {
  const AiPromptCard({super.key});

  static const String _promptTemplate = '''
Buatkan saya latihan soal dalam format JSON. Balas HANYA dengan JSON, tanpa penjelasan tambahan.

Topik: (ganti dengan topik Anda)
Jumlah soal: (ganti dengan angka, misal 10)

Format JSON:
{
  "judul": "Judul Latihan",
  "deskripsi": "Deskripsi singkat",
  "topik": "Topik",
  "questions": [
    {
      "tipe": "multiple_choice",
      "pertanyaan": "Pertanyaan pilihan ganda",
      "pilihan": ["Opsi A", "Opsi B", "Opsi C", "Opsi D"],
      "jawaban_benar": "Opsi A",
      "pembahasan": "Penjelasan opsional"
    },
    {
      "tipe": "short_answer",
      "pertanyaan": "Pertanyaan isian singkat",
      "jawaban_benar": "Jawaban singkat"
    }
  ]
}

Buat campuran soal multiple_choice dan short_answer.
''';

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _promptTemplate));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Prompt disalin. Tempel ke AI, lalu paste hasilnya.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.base,
            vertical: AppSizes.xs,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.base,
            0,
            AppSizes.base,
            AppSizes.base,
          ),
          leading: const Icon(Icons.auto_awesome, color: AppColors.primary),
          title: const Text(
            'Buat soal dengan AI',
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          subtitle: const Text(
            'Copy prompt, tempel ke ChatGPT, lalu paste hasilnya di bawah.',
            style: TextStyle(
              fontSize: AppSizes.fontLabel,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceTray,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: SelectableText(
                _promptTemplate,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  fontFamily: 'monospace',
                  color: AppColors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.md),
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: () => _copy(context),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Salin Prompt'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
