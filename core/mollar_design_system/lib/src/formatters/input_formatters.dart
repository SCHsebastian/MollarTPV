import 'package:flutter/services.dart';

/// Allows only digits, max 5 characters. For Spanish postal codes.
class PostalCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (text.length > 5) return oldValue;
    if (!RegExp(r'^\d*$').hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Allows digits + one decimal separator (, or .), max [maxDecimals] after
/// separator. Optionally allows leading negative sign.
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter({
    this.maxDecimals = 2,
    this.allowNegative = false,
  });

  final int maxDecimals;
  final bool allowNegative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    // Build the allowed pattern dynamically.
    final sign = allowNegative ? '-?' : '';
    final pattern = '^$sign\\d*[.,]?\\d{0,$maxDecimals}\$';

    if (!RegExp(pattern).hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Forces all alphabetic input to uppercase.
class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    return newValue.copyWith(
      text: upper,
      selection: TextSelection.collapsed(offset: upper.length),
    );
  }
}
