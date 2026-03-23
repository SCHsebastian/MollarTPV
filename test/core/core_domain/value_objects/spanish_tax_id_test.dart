import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

void main() {
  group('SpanishTaxId.parse — NIF', () {
    test('valid NIF 12345678Z returns Right(Nif)', () {
      final result = SpanishTaxId.parse('12345678Z');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nif>());
          expect(taxId.value, '12345678Z');
        },
      );
    });

    test('valid NIF 00000000T returns Right(Nif)', () {
      final result = SpanishTaxId.parse('00000000T');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('valid NIF 99999999R returns Right(Nif)', () {
      final result = SpanishTaxId.parse('99999999R');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('NIF with wrong control letter returns Left', () {
      final result = SpanishTaxId.parse('12345678A');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('control letter')),
        (_) => fail('Expected Left'),
      );
    });

    test('NIF too short returns Left', () {
      final result = SpanishTaxId.parse('1234567Z');
      expect(result.isLeft(), isTrue);
    });

    test('NIF too long returns Left', () {
      final result = SpanishTaxId.parse('123456789Z');
      expect(result.isLeft(), isTrue);
    });

    test('empty string returns Left', () {
      final result = SpanishTaxId.parse('');
      expect(result.isLeft(), isTrue);
    });

    test('lowercase NIF is normalized and accepted', () {
      final result = SpanishTaxId.parse('12345678z');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });

    test('NIF with surrounding whitespace is trimmed', () {
      final result = SpanishTaxId.parse('  12345678Z  ');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });
  });

  group('SpanishTaxId equality', () {
    test('same value string produces equal instances', () {
      final a = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final b = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different value strings are not equal', () {
      final a = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final b = SpanishTaxId.parse('00000000T').getOrElse((_) => throw Error());
      expect(a, isNot(equals(b)));
    });

    test('toString returns normalized value', () {
      final taxId =
          SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(taxId.toString(), '12345678Z');
    });
  });
}
