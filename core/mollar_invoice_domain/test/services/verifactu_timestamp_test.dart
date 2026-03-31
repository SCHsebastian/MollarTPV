import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  group('VerifactuTimestamp', () {
    test('format produces ISO 8601 with timezone offset', () {
      final dt = DateTime(2027, 1, 15, 19, 20, 30);
      final result = VerifactuTimestamp.format(dt);

      // Should match pattern: YYYY-MM-DDTHH:MM:SS±HH:MM
      expect(
        result,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$')),
      );
    });

    test('format includes correct date and time parts', () {
      final dt = DateTime(2027, 1, 15, 19, 20, 30);
      final result = VerifactuTimestamp.format(dt);

      expect(result, startsWith('2027-01-15T19:20:30'));
    });

    test('format zero-pads timezone offset hours', () {
      final dt = DateTime(2027, 6, 15, 10);
      final result = VerifactuTimestamp.format(dt);

      // Timezone part should be ±HH:MM with zero-padded hours
      final offsetPart = result.substring(result.length - 6);
      expect(offsetPart, matches(RegExp(r'^[+-]\d{2}:\d{2}$')));
    });

    test('format strips milliseconds', () {
      final dt = DateTime(2027, 1, 15, 19, 20, 30, 123);
      final result = VerifactuTimestamp.format(dt);

      // Should NOT contain a dot (which would indicate milliseconds)
      expect(result.contains('.'), false);
    });

    test('format handles midnight correctly', () {
      final dt = DateTime(2027, 1, 1);
      final result = VerifactuTimestamp.format(dt);

      expect(result, startsWith('2027-01-01T00:00:00'));
    });

    test('format handles end of day correctly', () {
      final dt = DateTime(2027, 12, 31, 23, 59, 59);
      final result = VerifactuTimestamp.format(dt);

      expect(result, startsWith('2027-12-31T23:59:59'));
    });
  });
}
