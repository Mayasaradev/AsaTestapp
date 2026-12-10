import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/user_profile.dart';
import '../../../data/services/profile_service.dart';

class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() {
    return ProfileService.load();
  }

  Future<void> save(String name, String? avatar) async {
    final trimmed = name.trim();
    final profile = UserProfile(
      name: trimmed.isEmpty ? UserProfile.defaultProfile.name : trimmed,
      avatarPath: (avatar != null && avatar.isNotEmpty) ? avatar : null,
    );
    await ProfileService.save(profile);
    state = AsyncData(profile);
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);
