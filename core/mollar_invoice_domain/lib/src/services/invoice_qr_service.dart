import 'package:mollar_core/mollar_core.dart';

/// Pure service that generates the AEAT Verifactu verification URL for QR codes.
///
/// Implements the URL format specified in the Verifactu regulation for the
/// pre-production validation endpoint. The URL encodes the key invoice fields
/// so the tax agency can locate and verify the invoice record.
///
/// No side effects, no state — deterministic and unit-testable.
class InvoiceQrService {
  const InvoiceQrService();

  static const _baseUrl = 'https://prewww2.aeat.es'
      '/wlpl/TIKE-CONT/ValidarQR';

  /// Generates the AEAT verification URL to embed in the invoice QR code.
  ///
  /// [seriesPrefix] and [sequentialNumber] are combined into the `numserie`
  /// parameter — the sequential number is zero-padded to 6 digits.
  /// [totalAmount] is formatted with exactly 2 decimal places.
  String generateVerificationUrl({
    required String nif,
    required String seriesPrefix,
    required int sequentialNumber,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required double totalAmount,
  }) {
    final numSerie =
        '$seriesPrefix${sequentialNumber.toString().padLeft(6, '0')}';
    final fecha = _formatDate(issuedAt);
    final tipo = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
    };
    final importe = totalAmount.toStringAsFixed(2);

    return '$_baseUrl'
        '?nif=$nif'
        '&numserie=$numSerie'
        '&fecha=$fecha'
        '&tipo=$tipo'
        '&importe=$importe';
  }

  /// Formats a [DateTime] as DD-MM-YYYY (zero-padded).
  ///
  /// The caller must ensure [date] is in local time (Spain timezone).
  /// Drift stores DateTime as UTC — convert with `.toLocal()` before passing.
  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
