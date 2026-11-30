import '../../domain/user_role.dart';

class Profile {
  const Profile({
    required this.id,
    required this.role,
    required this.fullName,
    required this.createdAt,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final DateTime createdAt;

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      role: UserRole.fromString(map['role'] as String),
      fullName: map['full_name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'role': role.value,
      'full_name': fullName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
