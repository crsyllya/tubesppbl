class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role; // admin / organizer / visitor
  final String? joinedAt;
  final bool isBanned;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.joinedAt,
    this.isBanned = false,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'joined_at': joinedAt ?? DateTime.now().toIso8601String(),
        'is_banned': isBanned ? 1 : 0,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'],
        name: map['name'],
        email: map['email'],
        password: map['password'],
        role: map['role'],
        joinedAt: map['joined_at'],
        isBanned: map['is_banned'] == 1,
      );

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? role,
    String? joinedAt,
    bool? isBanned,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        password: password ?? this.password,
        role: role ?? this.role,
        joinedAt: joinedAt ?? this.joinedAt,
        isBanned: isBanned ?? this.isBanned,
      );
}