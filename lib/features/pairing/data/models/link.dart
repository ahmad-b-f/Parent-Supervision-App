import '../../../auth/domain/user_role.dart';

class Link {
  const Link({
    required this.id,
    required this.parentId,
    required this.childId,
    required this.parentName,
    required this.childName,
    required this.createdAt,
  });

  final String id;
  final String parentId;
  final String childId;
  final String parentName;
  final String childName;
  final DateTime createdAt;

  String otherNameFor(UserRole role) =>
      role == UserRole.parent ? childName : parentName;

  factory Link.fromMap(Map<String, dynamic> map) {
    final parentMap = map['parent'];
    final childMap = map['child'];
    final pName = parentMap is Map<String, dynamic>
        ? (parentMap['full_name'] as String?) ?? ''
        : '';
    final cName = childMap is Map<String, dynamic>
        ? (childMap['full_name'] as String?) ?? ''
        : '';

    return Link(
      id: map['id'] as String,
      parentId: map['parent_id'] as String,
      childId: map['child_id'] as String,
      parentName: pName,
      childName: cName,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
