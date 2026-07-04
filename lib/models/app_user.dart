class AppUser {
  final int? id;
  final String fullName;
  final String email;
  final String passwordHash;

  const AppUser({
    this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'password_hash': passwordHash,
    };
  }

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
    );
  }
}
