/// Data profil milik pengguna yang sedang login (tabel public.profiles).
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    this.fullName,
    this.createdAt,
  });

  final String id;
  final String username;
  final String? fullName;
  final String? createdAt;

  String get displayName {
    final name = fullName?.trim() ?? '';
    return name.isEmpty ? username : name;
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id']?.toString() ?? '',
      username: map['username']?.toString() ?? '',
      fullName: map['full_name']?.toString(),
      createdAt: map['created_at']?.toString(),
    );
  }
}
