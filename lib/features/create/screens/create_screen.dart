import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../logic/create_controller.dart';
import '../widgets/ai_prompt_card.dart';
import '../widgets/import_preview_sheet.dart';
import '../widgets/json_paste_field.dart';

class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key});

  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _jsonController = TextEditingController();
  final _urlController = TextEditingController();
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(createControllerProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _jsonController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickZip() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final bytes = result.files.first.bytes;
    if (bytes == null) {
      _showError('Tidak bisa membaca file.');
      return;
    }
    await ref.read(createControllerProvider.notifier).importFromZipBytes(
          Uint8List.fromList(bytes),
        );
    _handleStateChange();
  }

  Future<void> _importUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showError('URL masih kosong.');
      return;
    }
    await ref.read(createControllerProvider.notifier).importFromUrl(url);
    _handleStateChange();
  }

  void _handleStateChange() {
    final state = ref.read(createControllerProvider);
    if (state.stage == CreateStage.preview &&
        state.preview != null &&
        !_sheetOpen) {
      _showPreviewSheet();
    } else if (state.stage == CreateStage.error &&
        state.errorMessage != null) {
      _showError(state.errorMessage!);
    }
  }

  void _validatePasted() {
    final text = _jsonController.text;
    if (text.trim().isEmpty) {
      _showError('JSON masih kosong.');
      return;
    }
    ref.read(createControllerProvider.notifier).updateJson(text);
    ref.read(createControllerProvider.notifier).validate();
    _handleStateChange();
  }

  Future<void> _showPreviewSheet() async {
    final preview = ref.read(createControllerProvider).preview;
    if (preview == null) return;
    _sheetOpen = true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg),
        ),
      ),
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final saving =
              ref.watch(createControllerProvider).stage == CreateStage.saving;
          return ImportPreviewSheet(
            exercise: preview,
            saving: saving,
            onConfirm: () async {
              await ref.read(createControllerProvider.notifier).save();
              final state = ref.read(createControllerProvider);
              if (state.stage == CreateStage.done && context.mounted) {
                Navigator.pop(context);
                if (mounted) {
                  Navigator.pop(this.context, true);
                }
              } else if (state.stage == CreateStage.error &&
                  state.errorMessage != null &&
                  context.mounted) {
                Navigator.pop(context);
                _showError(state.errorMessage!);
              }
            },
          );
        },
      ),
    );

    _sheetOpen = false;
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, maxLines: 6, overflow: TextOverflow.ellipsis),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createControllerProvider);
    final busy = state.stage == CreateStage.validating ||
        state.stage == CreateStage.saving;

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Latihan')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AiPromptCard(),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    'Tempel JSON',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  JsonPasteField(
                    controller: _jsonController,
                    enabled: !busy,
                    onChanged: (v) {
                      ref
                          .read(createControllerProvider.notifier)
                          .updateJson(v);
                    },
                  ),
                  const SizedBox(height: AppSizes.sm),
                  SizedBox(
                    height: AppSizes.buttonHeight,
                    child: ElevatedButton(
                      onPressed: busy ? null : _validatePasted,
                      child: busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : const Text('Periksa JSON'),
                    ),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  const _OrDivider(),
                  const SizedBox(height: AppSizes.xl),
                  OutlinedButton.icon(
                    onPressed: busy ? null : _pickZip,
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: const Text('Import dari File ZIP'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
                    ),
                  ),
                  const SizedBox(height: AppSizes.lg),
                  const Text(
                    'Atau import dari URL GitHub',
                    style: TextStyle(
                      fontSize: AppSizes.fontLabel,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  TextField(
                    controller: _urlController,
                    enabled: !busy,
                    decoration: InputDecoration(
                      hintText:
                          'https://github.com/user/repo/blob/main/latihan.json',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.base,
                        vertical: AppSizes.base,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        borderSide:
                            const BorderSide(color: AppColors.hairline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        borderSide:
                            const BorderSide(color: AppColors.hairline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        borderSide: const BorderSide(
                            color: AppColors.primary, width: 1.6),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  SizedBox(
                    height: AppSizes.buttonHeight,
                    child: OutlinedButton(
                      onPressed: busy ? null : _importUrl,
                      child: const Text('Ambil dari URL'),
                    ),
                  ),
                  const SizedBox(height: AppSizes.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: Divider(color: AppColors.hairline)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.sm),
          child: Text(
            'atau',
            style: TextStyle(
              fontSize: AppSizes.fontLabel,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.hairline)),
      ],
    );
  }
}
