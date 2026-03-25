import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  const error = 'error';

  group('validateRequired', () {
    test('returns error for null', () {
      expect(validateRequired(null, errorMessage: error), error);
    });

    test('returns error for empty string', () {
      expect(validateRequired('', errorMessage: error), error);
    });

    test('returns error for whitespace-only', () {
      expect(validateRequired('   ', errorMessage: error), error);
    });

    test('returns null for non-empty string', () {
      expect(validateRequired('hello', errorMessage: error), isNull);
    });
  });

  group('validateMaxLength', () {
    test('returns null when within limit', () {
      expect(validateMaxLength('abc', max: 5, errorMessage: error), isNull);
    });

    test('returns error when exceeding limit', () {
      expect(validateMaxLength('abcdef', max: 5, errorMessage: error), error);
    });

    test('returns null for null input', () {
      expect(validateMaxLength(null, max: 5, errorMessage: error), isNull);
    });

    test('trims before checking length', () {
      expect(validateMaxLength('abc  ', max: 3, errorMessage: error), isNull);
    });
  });

  group('validateSpanishTaxId', () {
    test('returns null for valid NIF', () {
      expect(validateSpanishTaxId('12345678Z', errorMessage: error), isNull);
    });

    test('returns error for invalid NIF checksum', () {
      expect(validateSpanishTaxId('12345678A', errorMessage: error), error);
    });

    test('returns null for empty (use validateRequired separately)', () {
      expect(validateSpanishTaxId('', errorMessage: error), isNull);
    });

    test('returns null for null', () {
      expect(validateSpanishTaxId(null, errorMessage: error), isNull);
    });

    test('returns null for valid CIF', () {
      expect(validateSpanishTaxId('B00000018', errorMessage: error), isNull);
    });

    test('returns null for valid NIE', () {
      expect(validateSpanishTaxId('X1234567L', errorMessage: error), isNull);
    });
  });

  group('validatePostalCode', () {
    test('returns null for valid codes', () {
      expect(validatePostalCode('28001', errorMessage: error), isNull);
      expect(validatePostalCode('08010', errorMessage: error), isNull);
      expect(validatePostalCode('01000', errorMessage: error), isNull);
      expect(validatePostalCode('52001', errorMessage: error), isNull);
    });

    test('returns error for prefix 00', () {
      expect(validatePostalCode('00000', errorMessage: error), error);
    });

    test('returns error for prefix > 52', () {
      expect(validatePostalCode('53000', errorMessage: error), error);
      expect(validatePostalCode('99999', errorMessage: error), error);
    });

    test('returns error for wrong length', () {
      expect(validatePostalCode('1234', errorMessage: error), error);
      expect(validatePostalCode('123456', errorMessage: error), error);
    });

    test('returns error for non-digits', () {
      expect(validatePostalCode('1234A', errorMessage: error), error);
    });

    test('returns null for empty (use validateRequired separately)', () {
      expect(validatePostalCode('', errorMessage: error), isNull);
      expect(validatePostalCode(null, errorMessage: error), isNull);
    });
  });

  group('validatePostalCodeMatchesProvince', () {
    test('returns null when CP matches province', () {
      final madrid = Province.fromCode('28')!;
      expect(
        validatePostalCodeMatchesProvince('28001', madrid, errorMessage: error),
        isNull,
      );
    });

    test('returns error when CP does not match province', () {
      final barcelona = Province.fromCode('08')!;
      expect(
        validatePostalCodeMatchesProvince('28001', barcelona, errorMessage: error),
        error,
      );
    });

    test('returns null when province is null', () {
      expect(
        validatePostalCodeMatchesProvince('28001', null, errorMessage: error),
        isNull,
      );
    });

    test('returns null when CP is too short', () {
      final madrid = Province.fromCode('28')!;
      expect(
        validatePostalCodeMatchesProvince('2', madrid, errorMessage: error),
        isNull,
      );
    });
  });

  group('validatePositiveAmount', () {
    test('returns null for positive number', () {
      expect(validatePositiveAmount('10.50', errorMessage: error), isNull);
    });

    test('returns null for positive with comma', () {
      expect(validatePositiveAmount('10,50', errorMessage: error), isNull);
    });

    test('returns error for zero', () {
      expect(validatePositiveAmount('0', errorMessage: error), error);
    });

    test('returns error for negative', () {
      expect(validatePositiveAmount('-5', errorMessage: error), error);
    });

    test('returns error for non-numeric', () {
      expect(validatePositiveAmount('abc', errorMessage: error), error);
    });

    test('returns null for empty', () {
      expect(validatePositiveAmount('', errorMessage: error), isNull);
      expect(validatePositiveAmount(null, errorMessage: error), isNull);
    });
  });

  group('validateMaxDecimals', () {
    test('returns null for 2 decimals with max 2', () {
      expect(validateMaxDecimals('10.12', max: 2, errorMessage: error), isNull);
    });

    test('returns error for 3 decimals with max 2', () {
      expect(validateMaxDecimals('10.123', max: 2, errorMessage: error), error);
    });

    test('returns null for no decimals', () {
      expect(validateMaxDecimals('10', max: 2, errorMessage: error), isNull);
    });

    test('handles comma separator', () {
      expect(validateMaxDecimals('10,12', max: 2, errorMessage: error), isNull);
      expect(validateMaxDecimals('10,123', max: 2, errorMessage: error), error);
    });

    test('returns null for empty', () {
      expect(validateMaxDecimals(null, max: 2, errorMessage: error), isNull);
    });
  });
}
