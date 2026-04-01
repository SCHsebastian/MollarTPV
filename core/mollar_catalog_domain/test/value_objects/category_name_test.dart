import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('CategoryName', () {
    test('rejects empty string', () {
      final result = CategoryName.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.code, CategoryNameValidationError.empty);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = CategoryName.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('creates valid name', () {
      final result = CategoryName.create('Cortes');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Cortes'),
      );
    });

    test('trims whitespace', () {
      final result = CategoryName.create('  Cortes  ');
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Cortes'),
      );
    });

    test('supports equality', () {
      final a = CategoryName.create('Cortes').getOrElse((_) => throw Error());
      final b = CategoryName.create('Cortes').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('fromTrusted creates valid name', () {
      final name = CategoryName.fromTrusted('Cortes');
      expect(name.value, 'Cortes');
    });

    test('fromTrusted throws on invalid', () {
      expect(() => CategoryName.fromTrusted(''), throwsStateError);
    });
  });
}
