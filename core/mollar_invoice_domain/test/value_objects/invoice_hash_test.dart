import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  group('InvoiceHash.create', () {
    test('valid 64-char lowercase hex returns Right', () {
      final hash = 'a' * 64;
      final result = InvoiceHash.create(hash);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (h) => expect(h.value, hash),
      );
    });

    test('trims whitespace and lowercases input', () {
      final hash = '  ${'A' * 64}  ';
      final result = InvoiceHash.create(hash);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (h) => expect(h.value, 'a' * 64),
      );
    });

    test('mixed-case hex is normalized to lowercase', () {
      const hash = 'aBcDeF1234567890aBcDeF1234567890'
          'aBcDeF1234567890aBcDeF1234567890';
      final result = InvoiceHash.create(hash);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected Right'),
        (h) => expect(
          h.value,
          'abcdef1234567890abcdef1234567890'
          'abcdef1234567890abcdef1234567890',
        ),
      );
    });

    test('empty string returns Left with empty error', () {
      final result = InvoiceHash.create('');

      expect(result.isLeft(), true);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.code, InvoiceHashValidationError.empty);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('blank string returns Left with empty error', () {
      final result = InvoiceHash.create('   ');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.code, InvoiceHashValidationError.empty),
        (_) => fail('Expected Left'),
      );
    });

    test('too short string returns Left with invalidLength error', () {
      final result = InvoiceHash.create('abcdef1234567890');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.code, InvoiceHashValidationError.invalidLength),
        (_) => fail('Expected Left'),
      );
    });

    test('too long string returns Left with invalidLength error', () {
      final hash = 'a' * 65;
      final result = InvoiceHash.create(hash);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.code, InvoiceHashValidationError.invalidLength),
        (_) => fail('Expected Left'),
      );
    });

    test('non-hex characters return Left with invalidFormat error', () {
      // 'g' is not a valid hex char
      final hash = 'g' * 64;
      final result = InvoiceHash.create(hash);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.code, InvoiceHashValidationError.invalidFormat),
        (_) => fail('Expected Left'),
      );
    });

    test('valid hex with special chars returns Left with invalidFormat', () {
      // Contains '-' which is not hex
      final hash = '${'a' * 32}-${'b' * 31}';
      final result = InvoiceHash.create(hash);

      expect(result.isLeft(), true);
      // Length check happens before format check; this is 64 chars with a '-'
      result.fold(
        (f) => expect(f.code, InvoiceHashValidationError.invalidFormat),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('InvoiceHash.fromTrusted', () {
    test('returns InvoiceHash for valid input', () {
      final hash = 'a' * 64;
      final result = InvoiceHash.fromTrusted(hash);

      expect(result.value, hash);
    });

    test('throws StateError for invalid input', () {
      expect(
        () => InvoiceHash.fromTrusted('invalid'),
        throwsA(isA<StateError>()),
      );
    });

    test('throws StateError for empty input', () {
      expect(
        () => InvoiceHash.fromTrusted(''),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('InvoiceHash equality', () {
    test('two InvoiceHash with same value are equal', () {
      final h1 = InvoiceHash.fromTrusted('a' * 64);
      final h2 = InvoiceHash.fromTrusted('a' * 64);

      expect(h1, equals(h2));
      expect(h1.hashCode, h2.hashCode);
    });

    test('two InvoiceHash with different values are not equal', () {
      final h1 = InvoiceHash.fromTrusted('a' * 64);
      final h2 = InvoiceHash.fromTrusted('b' * 64);

      expect(h1, isNot(equals(h2)));
    });

    test('toString returns the raw value', () {
      const hash = 'abcdef1234567890abcdef1234567890'
          'abcdef1234567890abcdef1234567890';
      final h = InvoiceHash.fromTrusted(hash);

      expect(h.toString(), hash);
    });
  });
}
