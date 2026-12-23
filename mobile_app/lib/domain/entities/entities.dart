class PanoramaResult {
  final String id;
  final String image1Path;
  final String image2Path;
  final String panoramaPath;
  final DateTime createdAt;
  final int image1Size;
  final int image2Size;

  const PanoramaResult({
    required this.id,
    required this.image1Path,
    required this.image2Path,
    required this.panoramaPath,
    required this.createdAt,
    required this.image1Size,
    required this.image2Size,
  });
}

class AppUser {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final String? provider;
  final String? avatarPath;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.provider,
    this.avatarPath,
  });

  AppUser copyWith({
    String? name,
    String? photoUrl,
    String? provider,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return AppUser(
      id: id,
      email: email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      provider: provider ?? this.provider,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  /// Returns [name] when available, falling back to [email].
  String get displayName => name.trim().isNotEmpty ? name : email;

  factory AppUser.fromGoogle(dynamic googleUser) {
    return AppUser(
      id: googleUser.id as String,
      email: (googleUser.email as String?) ?? '',
      name: (googleUser.displayName as String?) ?? 'Google User',
      photoUrl: googleUser.photoUrl as String?,
      provider: 'google',
    );
  }
}
