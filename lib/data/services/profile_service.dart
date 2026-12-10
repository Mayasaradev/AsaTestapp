import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

/// Menyimpan profil di SharedPreferences, bukan server.
/// `avatarPath` dipakai untuk menyimpan emoji avatar karena MVP tidak
/// butuh upload foto.
class ProfileService {
  ProfileService._();

  static const String _keyName = 'profile_name';
  static const String _keyAvatar = 'profile_avatar';

  static Future<UserProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    return UserProfile(
      name: prefs.getString(_keyName) ?? UserProfile.defaultProfile.name,
      avatarPath: prefs.getString(_keyAvatar),
    );
  }

  static Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, profile.name);
    if (profile.avatarPath != null && profile.avatarPath!.isNotEmpty) {
      await prefs.setString(_keyAvatar, profile.avatarPath!);
    } else {
      await prefs.remove(_keyAvatar);
    }
  }
}
