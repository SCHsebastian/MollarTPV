import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  group('PairingCode.create()', () {
    test('returns Right for exactly 6 digits', () {
      expect(PairingCode.create('123456').isRight(), isTrue);
    });

    test('preserves the raw value on success', () {
      final code =
          PairingCode.create('654321').getOrElse((_) => throw Exception());
      expect(code.value, '654321');
    });

    test('returns Left for empty string', () {
      expect(PairingCode.create('').isLeft(), isTrue);
    });

    test('returns Left for 5 digits', () {
      expect(PairingCode.create('12345').isLeft(), isTrue);
    });

    test('returns Left for 7 digits', () {
      expect(PairingCode.create('1234567').isLeft(), isTrue);
    });

    test('returns Left for non-numeric chars', () {
      expect(PairingCode.create('12345a').isLeft(), isTrue);
    });

    test('returns Left for a string with spaces', () {
      expect(PairingCode.create('123 56').isLeft(), isTrue);
    });
  });

  group('PairingCode.fromTrusted()', () {
    test('returns instance for valid value', () {
      expect(PairingCode.fromTrusted('123456').value, '123456');
    });

    test('throws StateError for invalid value', () {
      expect(() => PairingCode.fromTrusted('bad'), throwsA(isA<StateError>()));
    });
  });
}
