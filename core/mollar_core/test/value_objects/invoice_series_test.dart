import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('InvoiceSeries', () {
    group('create', () {
      test('rejects empty string', () {
        final result = InvoiceSeries.create('');
        expect(result.isLeft(), true);
        result.fold(
          (f) => expect(f.code, InvoiceSeriesValidationError.empty),
          (_) => fail('Expected failure'),
        );
      });

      test('rejects whitespace-only string', () {
        final result = InvoiceSeries.create('   ');
        expect(result.isLeft(), true);
        result.fold(
          (f) => expect(f.code, InvoiceSeriesValidationError.empty),
          (_) => fail('Expected failure'),
        );
      });

      test('rejects special characters', () {
        final result = InvoiceSeries.create('A-1');
        expect(result.isLeft(), true);
        result.fold(
          (f) => expect(
            f.code,
            InvoiceSeriesValidationError.invalidCharacters,
          ),
          (_) => fail('Expected failure'),
        );
      });

      test('rejects spaces inside', () {
        final result = InvoiceSeries.create('A B');
        expect(result.isLeft(), true);
        result.fold(
          (f) => expect(
            f.code,
            InvoiceSeriesValidationError.invalidCharacters,
          ),
          (_) => fail('Expected failure'),
        );
      });

      test('normalizes lowercase to uppercase', () {
        final result = InvoiceSeries.create('af2');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, 'AF2'),
        );
      });

      test('trims whitespace', () {
        final result = InvoiceSeries.create('  A  ');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, 'A'),
        );
      });

      test('accepts single letter', () {
        final result = InvoiceSeries.create('A');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, 'A'),
        );
      });

      test('accepts alphanumeric prefix', () {
        final result = InvoiceSeries.create('AF2');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, 'AF2'),
        );
      });

      test('accepts rectificativa series prefix', () {
        final result = InvoiceSeries.create('RA');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, 'RA'),
        );
      });

      test('accepts numeric-only prefix', () {
        final result = InvoiceSeries.create('123');
        expect(result.isRight(), true);
        result.fold(
          (_) => fail('Expected success'),
          (series) => expect(series.value, '123'),
        );
      });
    });

    group('fromTrusted', () {
      test('returns InvoiceSeries for valid input', () {
        final series = InvoiceSeries.fromTrusted('A');
        expect(series.value, 'A');
      });

      test('throws StateError for invalid input', () {
        expect(() => InvoiceSeries.fromTrusted(''), throwsStateError);
      });
    });

    group('equality', () {
      test('two series with same value are equal', () {
        final a = InvoiceSeries.fromTrusted('AF2');
        final b = InvoiceSeries.fromTrusted('AF2');
        expect(a, equals(b));
        expect(a.hashCode, b.hashCode);
      });

      test('two series with different values are not equal', () {
        final a = InvoiceSeries.fromTrusted('A');
        final b = InvoiceSeries.fromTrusted('B');
        expect(a, isNot(equals(b)));
      });

      test('lowercase and uppercase create equal series', () {
        final a = InvoiceSeries.fromTrusted('af2');
        final b = InvoiceSeries.fromTrusted('AF2');
        expect(a, equals(b));
      });
    });

    group('toString', () {
      test('returns the value', () {
        final series = InvoiceSeries.fromTrusted('AF2');
        expect(series.toString(), 'AF2');
      });
    });
  });
}
