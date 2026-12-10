import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/question.dart';

/// Menampilkan soal sesuai tipenya. Widget ini tidak menyimpan state,
/// semua jawaban dikirim ke parent lewat callback.
class QuestionView extends StatefulWidget {
  final Question question;
  final String? currentAnswer;
  final bool locked;
  final ValueChanged<String> onAnswer;

  const QuestionView({
    super.key,
    required this.question,
    required this.currentAnswer,
    required this.onAnswer,
    this.locked = false,
  });

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  late final TextEditingController _shortAnswerController;

  @override
  void initState() {
    super.initState();
    _shortAnswerController = TextEditingController(
      text: widget.question.type == QuestionType.shortAnswer
          ? (widget.currentAnswer ?? '')
          : '',
    );
  }

  @override
  void didUpdateWidget(covariant QuestionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question != widget.question) {
      _shortAnswerController.text =
          widget.question.type == QuestionType.shortAnswer
              ? (widget.currentAnswer ?? '')
              : '';
    }
  }

  @override
  void dispose() {
    _shortAnswerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.question.question,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSizes.lg),
        if (widget.question.type == QuestionType.multipleChoice)
          _buildMultipleChoice()
        else
          _buildShortAnswer(),
      ],
    );
  }

  Widget _buildMultipleChoice() {
    return Column(
      children: [
        for (var i = 0; i < widget.question.options.length; i++) ...[
          _OptionTile(
            label: String.fromCharCode(65 + i),
            text: widget.question.options[i],
            selected: widget.currentAnswer == widget.question.options[i],
            locked: widget.locked,
            onTap: () => widget.onAnswer(widget.question.options[i]),
          ),
          if (i < widget.question.options.length - 1)
            const SizedBox(height: AppSizes.sm),
        ],
      ],
    );
  }

  Widget _buildShortAnswer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _shortAnswerController,
          enabled: !widget.locked,
          decoration: InputDecoration(
            hintText: 'Ketik jawaban singkat',
            filled: true,
            fillColor: AppColors.surfaceCard,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.base,
              vertical: AppSizes.base,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
            ),
          ),
          onSubmitted: widget.locked ? null : widget.onAnswer,
        ),
        const SizedBox(height: AppSizes.sm),
        SizedBox(
          height: AppSizes.minTapTarget,
          child: OutlinedButton(
            onPressed: widget.locked
                ? null
                : () => widget.onAnswer(_shortAnswerController.text),
            child: const Text('Periksa Jawaban'),
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? AppColors.tint : AppColors.surfaceCard;
    final border = selected ? AppColors.primary : AppColors.hairline;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.all(AppSizes.base),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(color: border, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surfaceTray,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: AppSizes.fontBody,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
