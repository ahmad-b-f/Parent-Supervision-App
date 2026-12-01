import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';
import 'package:safescreen/features/pairing/data/models/link.dart';
import 'package:safescreen/features/pairing/data/models/pairing_code.dart';
import 'package:safescreen/features/pairing/data/pairing_repository.dart';

void main() {
  group('mapPairingError', () {
    test('maps every stable error code to user-safe text', () {
      expect(mapPairingError('invalid_code').message, Strings.pairErrorInvalid);
      expect(mapPairingError('expired_code').message, Strings.pairErrorExpired);
      expect(mapPairingError('used_code').message, Strings.pairErrorUsed);
      expect(
        mapPairingError('already_linked').message,
        Strings.pairErrorAlreadyLinked,
      );
      expect(
        mapPairingError('too_many_attempts').message,
        Strings.pairErrorTooManyAttempts,
      );
      expect(mapPairingError('not_a_child').message, Strings.pairErrorNotChild);
      expect(
        mapPairingError('not_a_parent').message,
        Strings.pairErrorNotParent,
      );
    });

    test('maps network errors and unknown errors safely', () {
      expect(
        mapPairingError('SocketException: failed').message,
        Strings.offlineError,
      );
      expect(
        mapPairingError('some random database detail').message,
        Strings.genericError,
      );
    });
  });

  group('Pairing models', () {
    test('PairingCode.fromMap parses fields', () {
      final exp = DateTime.utc(2026, 12, 1, 10, 15);
      final code = PairingCode.fromMap({
        'code': 'AB23CD',
        'expires_at': exp.toIso8601String(),
      });
      expect(code.code, 'AB23CD');
      expect(code.expiresAt, exp);
    });

    test('ClaimResult.fromMap parses fields', () {
      final res = ClaimResult.fromMap({
        'parent_id': 'p-1',
        'parent_name': 'Alice Parent',
      });
      expect(res.parentId, 'p-1');
      expect(res.parentName, 'Alice Parent');
    });

    test('Link.fromMap parses nested profile names and otherNameFor', () {
      final created = DateTime.utc(2026, 12, 1, 10, 0);
      final link = Link.fromMap({
        'id': 'link-1',
        'parent_id': 'p-1',
        'child_id': 'c-1',
        'created_at': created.toIso8601String(),
        'parent': {'full_name': 'Alice Parent'},
        'child': {'full_name': 'Bob Child'},
      });

      expect(link.id, 'link-1');
      expect(link.parentName, 'Alice Parent');
      expect(link.childName, 'Bob Child');
      expect(link.otherNameFor(UserRole.parent), 'Bob Child');
      expect(link.otherNameFor(UserRole.child), 'Alice Parent');
    });
  });
}
