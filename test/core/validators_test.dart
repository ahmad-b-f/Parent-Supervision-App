import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/core/constants/strings.dart';
import 'package:safescreen/core/utils/validators.dart';
import 'package:safescreen/features/auth/domain/user_role.dart';

void main() {
  group('Validators.email', () {
    test('empty or null returns required', () {
      expect(Validators.email(null), Strings.valEmailRequired);
      expect(Validators.email(''), Strings.valEmailRequired);
      expect(Validators.email('   '), Strings.valEmailRequired);
    });

    test('invalid email format returns invalid', () {
      expect(Validators.email('invalid'), Strings.valEmailInvalid);
      expect(Validators.email('invalid@'), Strings.valEmailInvalid);
      expect(Validators.email('invalid@domain'), Strings.valEmailInvalid);
      expect(Validators.email('@domain.com'), Strings.valEmailInvalid);
    });

    test('valid email returns null', () {
      expect(Validators.email('test@example.com'), isNull);
      expect(Validators.email(' user.name+tag@sub.domain.org '), isNull);
    });
  });

  group('Validators.password', () {
    test('empty or null returns required', () {
      expect(Validators.password(null), Strings.valPasswordRequired);
      expect(Validators.password(''), Strings.valPasswordRequired);
    });

    test('less than 8 chars returns too short', () {
      expect(Validators.password('1234567'), Strings.valPasswordTooShort);
    });

    test('8 or more chars returns null', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('very_secure_password!'), isNull);
    });
  });

  group('Validators.fullName', () {
    test('empty or null returns required', () {
      expect(Validators.fullName(null), Strings.valNameRequired);
      expect(Validators.fullName(''), Strings.valNameRequired);
      expect(Validators.fullName('   '), Strings.valNameRequired);
    });

    test('less than 2 chars returns length error', () {
      expect(Validators.fullName('a'), Strings.valNameLength);
      expect(Validators.fullName(' a '), Strings.valNameLength);
    });

    test('more than 60 chars returns length error', () {
      final longName = 'a' * 61;
      expect(Validators.fullName(longName), Strings.valNameLength);
    });

    test('2 to 60 chars returns null', () {
      expect(Validators.fullName('Ab'), isNull);
      expect(Validators.fullName('John Doe'), isNull);
      expect(Validators.fullName('a' * 60), isNull);
    });
  });

  group('Validators.role', () {
    test('null returns role required', () {
      expect(Validators.role(null), Strings.valRoleRequired);
    });

    test('selected role returns null', () {
      expect(Validators.role(UserRole.parent), isNull);
      expect(Validators.role(UserRole.child), isNull);
    });
  });
}
