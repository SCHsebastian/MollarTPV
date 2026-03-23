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

  group('SpanishTaxId.parse — NIE', () {
    test('valid NIE X0000000T returns Right(Nie)', () {
      final result = SpanishTaxId.parse('X0000000T');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'X0000000T');
        },
      );
    });

    test('valid NIE Y1234567X returns Right(Nie)', () {
      // Y → 1, so number = 11234567, 11234567 % 23 = 10 → X
      final result = SpanishTaxId.parse('Y1234567X');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nie>()),
      );
    });

    test('valid NIE Z0000000M returns Right(Nie)', () {
      // Z → 2, number = 20000000, 20000000 % 23 = 5 → M
      final result = SpanishTaxId.parse('Z0000000M');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'Z0000000M');
        },
      );
    });

    test('NIE with wrong control letter returns Left', () {
      final result = SpanishTaxId.parse('X0000000A');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('control letter')),
        (_) => fail('Expected Left'),
      );
    });

    test('NIE with invalid format returns Left', () {
      final result = SpanishTaxId.parse('X12345Z');
      expect(result.isLeft(), isTrue);
    });

    test('lowercase NIE is normalized', () {
      final result = SpanishTaxId.parse('x0000000t');
      result.fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, 'X0000000T'),
      );
    });
  });

  group('CIF validation', () {
    // B prefix → numeric control only
    // Body: 0000001 → odd(1,3,5,7)=0,0,0,1 →*2=0,0,0,2 → sum=2
    //                  even(2,4,6)=0,0,0 → sum=0; total=2; (10-2)%10=8
    test('valid CIF B00000018 returns Right(Cif)', () {
      final result = SpanishTaxId.parse('B00000018');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // K prefix → letter control only; control=8 → JABCDEFGHI[8]='H'
    test('valid CIF K0000001H returns Right(Cif)', () {
      final result = SpanishTaxId.parse('K0000001H');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // C prefix → accepts either; control=8 → digit '8' accepted
    test('valid CIF with numeric control (prefix C) returns Right(Cif)', () {
      final result = SpanishTaxId.parse('C00000018');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // C prefix → accepts either; control=8 → letter 'H' accepted
    test('valid CIF with letter control (prefix C) returns Right(Cif)', () {
      final result = SpanishTaxId.parse('C0000001H');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // B00000018 is valid (control=8), so B00000019 should fail
    test('CIF with wrong control character returns Left', () {
      final result = SpanishTaxId.parse('B00000019');
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('incorrect control character')),
        (_) => fail('Expected Left'),
      );
    });

    test('CIF with invalid format returns Left', () {
      final result = SpanishTaxId.parse('B2879048'); // too short
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f.message, contains('CIF format')),
        (_) => fail('Expected Left'),
      );
    });

    test('lowercase CIF is normalized and accepted', () {
      final result = SpanishTaxId.parse('b00000018');
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (id) => expect(id.value, 'B00000018'),
      );
    });

    // A prefix → numeric only; 'I' is a letter control → rejected
    test('CIF with letter control when numeric required returns Left', () {
      final result = SpanishTaxId.parse('A0000001I');
      expect(result.isLeft(), isTrue);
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
