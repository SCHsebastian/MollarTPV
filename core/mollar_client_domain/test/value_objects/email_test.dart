import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Email', () {
    test('rejects empty string', () {
      final result = Email.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects empty string with EmailValidationError.empty', () {
      Email.create('').fold(
        (f) => expect((f as ValidationFailure).code, EmailValidationError.empty),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects invalid format with EmailValidationError.invalidFormat', () {
      Email.create('juangmail.com').fold(
        (f) => expect(
          (f as ValidationFailure).code,
          EmailValidationError.invalidFormat,
        ),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = Email.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('rejects invalid format — no @', () {
      final result = Email.create('juangmail.com');
      expect(result.isLeft(), isTrue);
    });

    test('rejects invalid format — no domain', () {
      final result = Email.create('juan@');
      expect(result.isLeft(), isTrue);
    });

    test('creates successfully with valid email', () {
      final result = Email.create('juan@gmail.com');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (email) => expect(email.value, 'juan@gmail.com'),
      );
    });

    test('normalizes to lowercase', () {
      final result = Email.create('Juan.Garcia@Gmail.COM');
      result.fold(
        (_) => fail('Expected Right'),
        (email) => expect(email.value, 'juan.garcia@gmail.com'),
      );
    });

    test('trims whitespace', () {
      final result = Email.create('  juan@gmail.com  ');
      result.fold(
        (_) => fail('Expected Right'),
        (email) => expect(email.value, 'juan@gmail.com'),
      );
    });

    test('equality holds for same value', () {
      final a = Email.create('juan@gmail.com').getOrElse((_) => throw Error());
      final b = Email.create('juan@gmail.com').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('equality holds for different casing', () {
      final a = Email.create('Juan@Gmail.com').getOrElse((_) => throw Error());
      final b = Email.create('juan@gmail.com').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('fromTrusted returns valid Email', () {
      final email = Email.fromTrusted('juan@gmail.com');
      expect(email.value, 'juan@gmail.com');
    });

    test('fromTrusted throws on invalid input', () {
      expect(() => Email.fromTrusted(''), throwsA(isA<StateError>()));
    });
  });
}
