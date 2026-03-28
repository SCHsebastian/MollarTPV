import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('ProductName', () {
    test('rejects empty string', () {
      final result = ProductName.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.code, ProductNameValidationError.empty);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = ProductName.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('creates valid name', () {
      final result = ProductName.create('Corte caballero');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Corte caballero'),
      );
    });

    test('trims whitespace', () {
      final result = ProductName.create('  Corte  ');
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Corte'),
      );
    });

    test('supports equality', () {
      final a = ProductName.create('Corte').getOrElse((_) => throw Error());
      final b = ProductName.create('Corte').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('fromTrusted creates valid name', () {
      final name = ProductName.fromTrusted('Corte');
      expect(name.value, 'Corte');
    });

    test('fromTrusted throws on invalid', () {
      expect(() => ProductName.fromTrusted(''), throwsStateError);
    });
  });
}
