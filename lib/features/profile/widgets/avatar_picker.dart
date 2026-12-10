import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Grid pilihan emoji avatar. MVP tidak butuh upload foto,
/// jadi emoji cukup untuk memberi identitas lokal.
class AvatarPicker extends StatelessWidget {
  static const List<String> presets = [
    '🦊', '🐼', '🐧', '🦉', '🐙', '🦄', '🌱', '⭐',
  ];

  final String? selected;
  final ValueChanged<String> onSelected;

  const AvatarPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children: [
        for (final emoji in presets)
          _AvatarOption(
            emoji: emoji,
            isSelected: selected == emoji,
            onTap: () => onSelected(emoji),
          ),
      ],
    );
  }
}

class _AvatarOption extends StatelessWidget {
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _AvatarOption({
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.tint : AppColors.surfaceTray,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
  }
}
