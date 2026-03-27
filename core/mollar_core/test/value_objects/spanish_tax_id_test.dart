import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('SpanishTaxId.parse — NIF', () {
    test('valid NIF 12345678Z returns Right(Nif)', () {
      SpanishTaxId.parse('12345678Z').fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nif>());
          expect(taxId.value, '12345678Z');
        },
      );
    });

    test('valid NIF 00000000T returns Right(Nif)', () {
      SpanishTaxId.parse('00000000T').fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('valid NIF 99999999R returns Right(Nif)', () {
      SpanishTaxId.parse('99999999R').fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nif>()),
      );
    });

    test('NIF with wrong control letter returns Left', () {
      SpanishTaxId.parse('12345678A').fold(
        (f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidNif),
        (_) => fail('Expected Left'),
      );
    });

    test('NIF too short returns Left', () {
      expect(SpanishTaxId.parse('1234567Z').isLeft(), isTrue);
    });

    test('NIF too long returns Left', () {
      expect(SpanishTaxId.parse('123456789Z').isLeft(), isTrue);
    });

    test('empty string returns Left', () {
      expect(SpanishTaxId.parse('').isLeft(), isTrue);
    });

    test('lowercase NIF is normalized and accepted', () {
      SpanishTaxId.parse('12345678z').fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });

    test('NIF with surrounding whitespace is trimmed', () {
      SpanishTaxId.parse('  12345678Z  ').fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId.value, '12345678Z'),
      );
    });
  });

  group('SpanishTaxId.parse — NIE', () {
    test('valid NIE X0000000T returns Right(Nie)', () {
      SpanishTaxId.parse('X0000000T').fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'X0000000T');
        },
      );
    });

    test('valid NIE Y1234567X returns Right(Nie)', () {
      // Y → 1, so number = 11234567, 11234567 % 23 = 10 → X
      SpanishTaxId.parse('Y1234567X').fold(
        (_) => fail('Expected Right'),
        (taxId) => expect(taxId, isA<Nie>()),
      );
    });

    test('valid NIE Z0000000M returns Right(Nie)', () {
      // Z → 2, number = 20000000, 20000000 % 23 = 5 → M
      SpanishTaxId.parse('Z0000000M').fold(
        (_) => fail('Expected Right'),
        (taxId) {
          expect(taxId, isA<Nie>());
          expect(taxId.value, 'Z0000000M');
        },
      );
    });

    test('NIE with wrong control letter returns Left', () {
      SpanishTaxId.parse('X0000000A').fold(
        (f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidNie),
        (_) => fail('Expected Left'),
      );
    });

    test('NIE with invalid format returns Left', () {
      expect(SpanishTaxId.parse('X12345Z').isLeft(), isTrue);
    });

    test('lowercase NIE is normalized', () {
      SpanishTaxId.parse('x0000000t').fold(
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
      SpanishTaxId.parse('B00000018').fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // K prefix → letter control only; control=8 → JABCDEFGHI[8]='H'
    test('valid CIF K0000001H returns Right(Cif)', () {
      SpanishTaxId.parse('K0000001H').fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // C prefix → accepts either; control=8 → digit '8' accepted
    test('valid CIF with numeric control (prefix C) returns Right(Cif)', () {
      SpanishTaxId.parse('C00000018').fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // C prefix → accepts either; control=8 → letter 'H' accepted
    test('valid CIF with letter control (prefix C) returns Right(Cif)', () {
      SpanishTaxId.parse('C0000001H').fold(
        (_) => fail('Expected Right'),
        (id) => expect(id, isA<Cif>()),
      );
    });

    // B00000018 is valid (control=8), so B00000019 should fail
    test('CIF with wrong control character returns Left', () {
      SpanishTaxId.parse('B00000019').fold(
        (f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidCif),
        (_) => fail('Expected Left'),
      );
    });

    test('CIF with invalid format returns Left', () {
      SpanishTaxId.parse('B2879048').fold( // too short
        (f) => expect((f as ValidationFailure).code, SpanishTaxIdValidationError.invalidCif),
        (_) => fail('Expected Left'),
      );
    });

    test('lowercase CIF is normalized and accepted', () {
      SpanishTaxId.parse('b00000018').fold(
        (_) => fail('Expected Right'),
        (id) => expect(id.value, 'B00000018'),
      );
    });

    // A prefix → numeric only; 'I' is a letter control → rejected
    test('CIF with letter control when numeric required returns Left', () {
      expect(SpanishTaxId.parse('A0000001I').isLeft(), isTrue);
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
