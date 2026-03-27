import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('PhoneNumber', () {
    test('rejects empty string', () {
      final result = PhoneNumber.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects empty string with PhoneNumberValidationError.empty', () {
      PhoneNumber.create('').fold(
        (f) => expect(
          (f as ValidationFailure).code,
          PhoneNumberValidationError.empty,
        ),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects invalid format with PhoneNumberValidationError.invalidFormat', () {
      PhoneNumber.create('12345').fold(
        (f) => expect(
          (f as ValidationFailure).code,
          PhoneNumberValidationError.invalidFormat,
        ),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = PhoneNumber.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('rejects invalid format — too short', () {
      final result = PhoneNumber.create('12345');
      expect(result.isLeft(), isTrue);
    });

    test('rejects invalid format — starts with wrong digit', () {
      final result = PhoneNumber.create('512345678');
      expect(result.isLeft(), isTrue);
    });

    test('creates successfully with valid mobile (6xx)', () {
      final result = PhoneNumber.create('612345678');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (phone) => expect(phone.value, '612345678'),
      );
    });

    test('creates successfully with valid mobile (7xx)', () {
      final result = PhoneNumber.create('712345678');
      expect(result.isRight(), isTrue);
    });

    test('creates successfully with valid landline (9xx)', () {
      final result = PhoneNumber.create('912345678');
      expect(result.isRight(), isTrue);
    });

    test('creates successfully with valid toll-free (8xx)', () {
      final result = PhoneNumber.create('812345678');
      expect(result.isRight(), isTrue);
    });

    test('creates successfully with +34 prefix', () {
      final result = PhoneNumber.create('+34612345678');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (phone) => expect(phone.value, '+34612345678'),
      );
    });

    test('strips spaces before validation', () {
      final result = PhoneNumber.create(' 612 345 678 ');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (phone) => expect(phone.value, '612345678'),
      );
    });

    test('strips spaces from +34 prefix', () {
      final result = PhoneNumber.create('+34 612 345 678');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (phone) => expect(phone.value, '+34612345678'),
      );
    });

    test('equality holds for same value', () {
      final a =
          PhoneNumber.create('612345678').getOrElse((_) => throw Error());
      final b =
          PhoneNumber.create('612345678').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('fromTrusted returns valid PhoneNumber', () {
      final phone = PhoneNumber.fromTrusted('612345678');
      expect(phone.value, '612345678');
    });

    test('fromTrusted throws on invalid input', () {
      expect(() => PhoneNumber.fromTrusted(''), throwsA(isA<StateError>()));
    });
  });
}
