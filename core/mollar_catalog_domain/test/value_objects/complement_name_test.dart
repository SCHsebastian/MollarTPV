import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('ComplementName', () {
    test('rejects empty string', () {
      final result = ComplementName.create('');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(f.code, ComplementNameValidationError.empty);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('rejects whitespace-only string', () {
      final result = ComplementName.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('creates valid name', () {
      final result = ComplementName.create('Extra cheese');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Extra cheese'),
      );
    });

    test('trims whitespace', () {
      final result = ComplementName.create('  Extra cheese  ');
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Extra cheese'),
      );
    });

    test('supports equality', () {
      final a =
          ComplementName.create('Extra').getOrElse((_) => throw Error());
      final b =
          ComplementName.create('Extra').getOrElse((_) => throw Error());
      expect(a, equals(b));
    });

    test('fromTrusted creates valid name', () {
      final name = ComplementName.fromTrusted('Extra cheese');
      expect(name.value, 'Extra cheese');
    });

    test('fromTrusted throws on invalid', () {
      expect(() => ComplementName.fromTrusted(''), throwsStateError);
    });
  });
}
