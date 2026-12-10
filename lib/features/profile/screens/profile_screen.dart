import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/user_profile.dart';
import '../logic/profile_controller.dart';
import '../widgets/avatar_picker.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  String? _selectedAvatar;
  bool _initialized = false;
  bool _saving = false;

  void _hydrate(UserProfile profile) {
    if (_initialized) return;
    _nameController.text = profile.name;
    _selectedAvatar = profile.avatarPath;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(profileControllerProvider.notifier)
        .save(_nameController.text, _selectedAvatar);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil disimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileControllerProvider);

    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Text(
            'Gagal memuat profil: $e',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ),
      ),
      data: (profile) {
        _hydrate(profile);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.base),
              children: [
                _Header(emoji: _selectedAvatar ?? '🙂'),
                const SizedBox(height: AppSizes.lg),
                const _SectionLabel('Nama'),
                const SizedBox(height: AppSizes.sm),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Nama kamu',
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
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                const _SectionLabel('Avatar'),
                const SizedBox(height: AppSizes.sm),
                AvatarPicker(
                  selected: _selectedAvatar,
                  onSelected: (emoji) {
                    setState(() => _selectedAvatar = emoji);
                  },
                ),
                const SizedBox(height: AppSizes.xl),
                SizedBox(
                  height: AppSizes.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text('Simpan Profil'),
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                const Text(
                  'Profil disimpan hanya di perangkat ini. Tidak ada server, '
                  'tidak ada akun online.',
                  style: TextStyle(
                    fontSize: AppSizes.fontLabel,
                    color: AppColors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String emoji;

  const _Header({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceTray,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              shape: BoxShape.circle,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 44)),
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            'Profil Lokal',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.xs),
          const Text(
            'Tanpa login, tanpa server.',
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

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: AppSizes.fontLabel,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }
}
