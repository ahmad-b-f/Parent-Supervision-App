import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/auth/data/models/profile.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';

void main() {
  group('Profile Model', () {
    test('fromMap and toMap round-trip correctly', () {
      final now = DateTime(2026, 11, 30, 10, 0, 0);
      final map = {
        'id': 'user-123',
        'role': 'parent',
        'full_name': 'Jane Doe',
        'created_at': now.toIso8601String(),
      };

      final profile = Profile.fromMap(map);
      expect(profile.id, 'user-123');
      expect(profile.role, UserRole.parent);
      expect(profile.fullName, 'Jane Doe');
      expect(profile.createdAt, now);

      final outMap = profile.toMap();
      expect(outMap['id'], 'user-123');
      expect(outMap['role'], 'parent');
      expect(outMap['full_name'], 'Jane Doe');
      expect(outMap['created_at'], now.toIso8601String());
    });

    test('UserRole parsing', () {
      expect(UserRole.fromString('parent'), UserRole.parent);
      expect(UserRole.fromString('PARENT'), UserRole.parent);
      expect(UserRole.fromString('child'), UserRole.child);
      expect(UserRole.fromString('CHILD'), UserRole.child);
      expect(() => UserRole.fromString('unknown'), throwsArgumentError);

      expect(UserRole.tryFromString('parent'), UserRole.parent);
      expect(UserRole.tryFromString('child'), UserRole.child);
      expect(UserRole.tryFromString('other'), isNull);
      expect(UserRole.tryFromString(null), isNull);
    });
  });
}
