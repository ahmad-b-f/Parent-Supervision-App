import '../../../../core/constants/strings.dart';

enum UserRole {
  parent,
  child;

  String get label => switch (this) {
    parent => Strings.roleParent,
    child => Strings.roleChild,
  };

  String get value => switch (this) {
    parent => 'parent',
    child => 'child',
  };

  static UserRole fromString(String val) {
    return switch (val.trim().toLowerCase()) {
      'parent' => UserRole.parent,
      'child' => UserRole.child,
      _ => throw ArgumentError('Unknown user role: $val'),
    };
  }

  static UserRole? tryFromString(String? val) {
    if (val == null) return null;
    return switch (val.trim().toLowerCase()) {
      'parent' => UserRole.parent,
      'child' => UserRole.child,
      _ => null,
    };
  }
}
