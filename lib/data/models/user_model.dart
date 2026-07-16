/// Represents a single app user.
///
/// `passwordHash` is a SHA-256 hash - we never store or compare plain
/// text passwords, even though this is local-only storage for now.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final int xp;
  final int level;
  final String createdAt; // ISO-8601 string

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.xp = 0,
    this.level = 1,
    required this.createdAt,
  });

  /// Creates a copy of this user with some fields replaced.
  /// Handy for updates like "add XP" or "rename" without mutating
  /// the original object (we treat models as immutable).
  UserModel copyWith({
    String? name,
    String? passwordHash,
    int? xp,
    int? level,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash ?? this.passwordHash,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'xp': xp,
        'level': level,
        'created_at': createdAt,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        xp: map['xp'] as int? ?? 0,
        level: map['level'] as int? ?? 1,
        createdAt: map['created_at'] as String,
      );
}
