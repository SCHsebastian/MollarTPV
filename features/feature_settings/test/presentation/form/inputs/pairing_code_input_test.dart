import 'package:feature_settings/src/presentation/form/inputs/pairing_code_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

void main() {
  group('PairingCodeInput', () {
    test('pure state is valid', () {
      expect(const PairingCodeInput.pure().isValid, isTrue);
    });

    test('dirty with valid 6-digit code is valid', () {
      expect(const PairingCodeInput.dirty('123456').isValid, isTrue);
    });

    test('dirty with 5 digits is invalid', () {
      expect(const PairingCodeInput.dirty('12345').isValid, isFalse);
    });

    test('dirty with non-numeric chars is invalid', () {
      expect(const PairingCodeInput.dirty('12345a').isValid, isFalse);
    });

    test('dirty invalid input returns invalidFormat error', () {
      expect(
        const PairingCodeInput.dirty('bad').error,
        PairingCodeValidationError.invalidFormat,
      );
    });

    test('dirty valid input returns null error', () {
      expect(const PairingCodeInput.dirty('999999').error, isNull);
    });

    test('dirty with empty string is invalid', () {
      expect(const PairingCodeInput.dirty('').isValid, isFalse);
    });
  });
}
