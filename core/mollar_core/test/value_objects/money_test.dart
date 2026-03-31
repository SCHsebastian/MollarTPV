import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Money.create', () {
    test('returns Right for zero', () {
      Money.create(0).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, 0.0),
      );
    });

    test('returns Right for positive amount', () {
      Money.create(19.99).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, 19.99),
      );
    });

    test('returns Right for negative amount (rectificativa totals)', () {
      Money.create(-1.0).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, -1.0),
      );
    });

    test('returns Left for NaN', () {
      Money.create(double.nan).fold(
        (f) => expect(
          (f as ValidationFailure).code,
          MoneyValidationError.invalidFormat,
        ),
        (_) => fail('Expected Left'),
      );
    });

    test('returns Left for infinity', () {
      Money.create(double.infinity).fold(
        (f) => expect(
          (f as ValidationFailure).code,
          MoneyValidationError.invalidFormat,
        ),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('Money.createPositive', () {
    test('returns Right for positive amount', () {
      Money.createPositive(19.99).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, 19.99),
      );
    });

    test('returns Left for negative amount', () {
      Money.createPositive(-1.0).fold(
        (f) => expect(
          (f as ValidationFailure).code,
          MoneyValidationError.negative,
        ),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('Money.fromTrusted', () {
    test('creates Money from valid value', () {
      final money = Money.fromTrusted(25.50);
      expect(money.value, 25.50);
    });

    test('creates Money from negative value', () {
      final money = Money.fromTrusted(-10.0);
      expect(money.value, -10.0);
    });

    test('throws StateError for NaN', () {
      expect(() => Money.fromTrusted(double.nan), throwsStateError);
    });
  });

  group('Money.zero', () {
    test('has value 0.0', () {
      expect(Money.zero.value, 0.0);
    });
  });

  group('Money arithmetic', () {
    test('addition', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(5.25);
      expect((a + b).value, 15.75);
    });

    test('subtraction', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(5.25);
      expect((a - b).value, 5.25);
    });

    test('subtraction resulting in negative returns Money with negative value',
        () {
      final a = Money.fromTrusted(5.00);
      final b = Money.fromTrusted(10.00);
      expect((a - b).value, -5.00);
    });
  });

  group('Money comparison', () {
    test('greater than or equal', () {
      final a = Money.fromTrusted(10.00);
      final b = Money.fromTrusted(5.00);
      final c = Money.fromTrusted(10.00);
      expect(a >= b, isTrue);
      expect(a >= c, isTrue);
      expect(b >= a, isFalse);
    });
  });

  group('Money equality', () {
    test('same value amounts are equal', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(10.50);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different value amounts are not equal', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(10.51);
      expect(a, isNot(equals(b)));
    });
  });

  group('Money formatting', () {
    test('toFixedString returns 2 decimal places', () {
      expect(Money.fromTrusted(10.5).toFixedString(), '10.50');
      expect(Money.fromTrusted(10.0).toFixedString(), '10.00');
      expect(Money.fromTrusted(0.1).toFixedString(), '0.10');
    });

    test('toString includes currency', () {
      expect(Money.fromTrusted(10.50).toString(), '10.50 EUR');
    });
  });
}
