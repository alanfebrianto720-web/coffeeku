class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'salt': salt,
      };

  factory User.fromMap(Map<String, Object?> map) => User(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        salt: map['salt'] as String,
      );
}