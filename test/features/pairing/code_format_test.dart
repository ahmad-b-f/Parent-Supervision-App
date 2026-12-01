import 'package:flutter_test/flutter_test.dart';
import 'package:safescreen/features/pairing/domain/code_format.dart';

void main() {
  group('CodeFormat', () {
    test('alphabet excludes 0, O, 1, I and has 32 chars', () {
      expect(CodeFormat.alphabet.length, 32);
      expect(CodeFormat.alphabet.contains('0'), isFalse);
      expect(CodeFormat.alphabet.contains('O'), isFalse);
      expect(CodeFormat.alphabet.contains('1'), isFalse);
      expect(CodeFormat.alphabet.contains('I'), isFalse);
    });

    test('normalize trims and upper-cases', () {
      expect(CodeFormat.normalize('  ab23cd \n'), 'AB23CD');
    });

    test('isValid checks length and alphabet', () {
      expect(CodeFormat.isValid('ABCDEF'), isTrue);
      expect(CodeFormat.isValid(' ab23yz '), isTrue);
      expect(CodeFormat.isValid('ABCDE'), isFalse);
      expect(CodeFormat.isValid('ABCDEFG'), isFalse);
      expect(CodeFormat.isValid('ABCDE0'), isFalse);
      expect(CodeFormat.isValid('ABCDEO'), isFalse);
      expect(CodeFormat.isValid('ABCDE1'), isFalse);
      expect(CodeFormat.isValid('ABCDEI'), isFalse);
      expect(CodeFormat.isValid('ABCDE!'), isFalse);
    });

    test('filterInput strips invalid characters and truncates to 6', () {
      expect(CodeFormat.filterInput('ab0o1i!cd234'), 'ABCD23');
      expect(CodeFormat.filterInput('xyz-9876'), 'XYZ987');
    });

    test('buildQrPayload builds valid URI and rejects invalid codes', () {
      expect(
        CodeFormat.buildQrPayload(' ab23cd '),
        'safescreen://pair?code=AB23CD',
      );
      expect(() => CodeFormat.buildQrPayload('ABC0EF'), throwsArgumentError);
    });

    test('parseQrPayload accepts valid payloads and rejects invalid ones', () {
      expect(
        CodeFormat.parseQrPayload('safescreen://pair?code=AB23CD'),
        'AB23CD',
      );
      expect(
        CodeFormat.parseQrPayload('  safescreen://pair?code=ab23cd  '),
        'AB23CD',
      );
      expect(
        CodeFormat.parseQrPayload('safescreen://pair/?code=AB23CD'),
        'AB23CD',
      );

      expect(CodeFormat.parseQrPayload('https://pair?code=AB23CD'), isNull);
      expect(
        CodeFormat.parseQrPayload('safescreen://other?code=AB23CD'),
        isNull,
      );
      expect(
        CodeFormat.parseQrPayload('safescreen://pair/extra?code=AB23CD'),
        isNull,
      );
      expect(CodeFormat.parseQrPayload('safescreen://pair'), isNull);
      expect(
        CodeFormat.parseQrPayload('safescreen://pair?code=AB03CD'),
        isNull,
      );
      expect(CodeFormat.parseQrPayload('safescreen://pair?code=SHORT'), isNull);
      expect(CodeFormat.parseQrPayload('https://example.com'), isNull);
    });
  });
}
