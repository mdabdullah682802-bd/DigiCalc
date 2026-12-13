/// Domain model representing a DigiCalc user profile.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.emailVerified,
    required this.isDemoAccount,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
  });

  final String id;
  final String email;
  final String fullName;
  final String? photoUrl;
  final bool emailVerified;
  final bool isDemoAccount;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DC';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? email,
    String? fullName,
    String? photoUrl,
    bool? emailVerified,
    bool? isDemoAccount,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      photoUrl: photoUrl ?? this.photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      isDemoAccount: isDemoAccount ?? this.isDemoAccount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'photo_url': photoUrl,
      'email_verified': emailVerified ? 1 : 0,
      'is_demo_account': isDemoAccount ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: map['id']! as String,
      email: map['email']! as String,
      fullName: map['full_name']! as String,
      photoUrl: map['photo_url'] as String?,
      emailVerified: (map['email_verified'] as int? ?? 0) == 1,
      isDemoAccount: (map['is_demo_account'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
