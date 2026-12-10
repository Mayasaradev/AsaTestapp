class UserProfile {
  final String name;
  final String? avatarPath;

  const UserProfile({required this.name, this.avatarPath});

  static const UserProfile defaultProfile = UserProfile(name: 'Pengguna');

  Map<String, dynamic> toMap() => {'name': name, 'avatar_path': avatarPath};

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        name: (map['name'] as String?) ?? 'Pengguna',
        avatarPath: map['avatar_path'] as String?,
      );
}
