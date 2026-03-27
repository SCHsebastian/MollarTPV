import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('ClientName', () {
    test('rejects empty string', () {
      final result = ClientName.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('rejects empty string with ClientNameValidationError.empty', () {
      ClientName.create('').fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect((f as ValidationFailure).code, ClientNameValidationError.empty);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = ClientName.create('   ');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('creates successfully with valid name', () {
      final result = ClientName.create('Juan García');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Juan García'),
      );
    });

    test('trims whitespace from input', () {
      final result = ClientName.create('  Juan García  ');
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Juan García'),
      );
    });

    test('equality holds for same value', () {
      final a = ClientName.create('Juan').getOrElse((_) => throw Error());
      final b = ClientName.create('Juan').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('inequality for different values', () {
      final a = ClientName.create('Juan').getOrElse((_) => throw Error());
      final b = ClientName.create('Pedro').getOrElse((_) => throw Error());
      expect(a, isNot(equals(b)));
    });

    test('fromTrusted returns valid ClientName', () {
      final name = ClientName.fromTrusted('Juan García');
      expect(name.value, 'Juan García');
    });

    test('fromTrusted throws on invalid input', () {
      expect(() => ClientName.fromTrusted(''), throwsA(isA<StateError>()));
    });

    test('toString contains the value', () {
      final name = ClientName.fromTrusted('Juan');
      expect(name.toString(), contains('Juan'));
    });
  });
}
