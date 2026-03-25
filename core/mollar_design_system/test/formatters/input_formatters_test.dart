import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_design_system/mollar_design_system.dart';

// Helper to simulate TextInputFormatter behavior.
String _applyFormatter(TextInputFormatter formatter, String oldText, String newText) {
  final oldValue = TextEditingValue(text: oldText);
  final newValue = TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: newText.length),
  );
  return formatter.formatEditUpdate(oldValue, newValue).text;
}

void main() {
  group('PostalCodeFormatter', () {
    final formatter = PostalCodeFormatter();

    test('allows digits', () {
      expect(_applyFormatter(formatter, '', '1'), '1');
      expect(_applyFormatter(formatter, '1', '12'), '12');
      expect(_applyFormatter(formatter, '1234', '12345'), '12345');
    });

    test('rejects letters', () {
      expect(_applyFormatter(formatter, '', 'A'), '');
      expect(_applyFormatter(formatter, '123', '123A'), '123');
    });

    test('rejects more than 5 characters', () {
      expect(_applyFormatter(formatter, '12345', '123456'), '12345');
    });
  });

  group('CurrencyInputFormatter', () {
    final formatter = CurrencyInputFormatter();

    test('allows digits', () {
      expect(_applyFormatter(formatter, '', '1'), '1');
      expect(_applyFormatter(formatter, '1', '10'), '10');
    });

    test('allows one decimal separator', () {
      expect(_applyFormatter(formatter, '10', '10.'), '10.');
      expect(_applyFormatter(formatter, '10', '10,'), '10,');
    });

    test('rejects second separator', () {
      expect(_applyFormatter(formatter, '10.5', '10.5.'), '10.5');
    });

    test('limits decimal places to 2', () {
      expect(_applyFormatter(formatter, '10.1', '10.12'), '10.12');
      expect(_applyFormatter(formatter, '10.12', '10.123'), '10.12');
    });

    test('rejects negative by default', () {
      expect(_applyFormatter(formatter, '', '-'), '');
    });

    test('allows negative when configured', () {
      final signed = CurrencyInputFormatter(allowNegative: true);
      expect(_applyFormatter(signed, '', '-'), '-');
      expect(_applyFormatter(signed, '-', '-1'), '-1');
    });

    test('rejects letters', () {
      expect(_applyFormatter(formatter, '10', '10a'), '10');
    });
  });

  group('UpperCaseFormatter', () {
    final formatter = UpperCaseFormatter();

    test('converts lowercase to uppercase', () {
      expect(_applyFormatter(formatter, '', 'abc'), 'ABC');
    });

    test('preserves uppercase', () {
      expect(_applyFormatter(formatter, '', 'ABC'), 'ABC');
    });

    test('handles mixed case', () {
      expect(_applyFormatter(formatter, 'A', 'Ab'), 'AB');
    });
  });
}
