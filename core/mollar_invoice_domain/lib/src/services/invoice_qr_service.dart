import 'package:mollar_core/mollar_core.dart';

/// Pure service that generates the AEAT Verifactu verification URL
/// for QR codes.
///
/// The [baseUrl] is injected at construction time so different
/// environments (sandbox vs production) can use different endpoints
/// without the domain layer depending on network configuration.
class InvoiceQrService {
  const InvoiceQrService({
    this.baseUrl = defaultBaseUrl,
  });

  /// AEAT sandbox (pre-production) URL — used as default.
  static const defaultBaseUrl = 'https://prewww2.aeat.es'
      '/wlpl/TIKE-CONT/ValidarQR';

  /// The AEAT QR verification base URL for the current environment.
  final String baseUrl;

  /// Generates the AEAT verification URL to embed in the invoice
  /// QR code.
  String generateVerificationUrl({
    required String nif,
    required InvoiceSeries seriesPrefix,
    required int sequentialNumber,
    required DateTime issuedAt,
    required InvoiceType invoiceType,
    required Money totalAmount,
  }) {
    final numSerie =
        '${seriesPrefix.value}${sequentialNumber.toString().padLeft(6, '0')}';
    final fecha = _formatDate(issuedAt);
    final tipo = switch (invoiceType) {
      InvoiceType.f1 => 'F1',
      InvoiceType.f2 => 'F2',
      InvoiceType.f3 => 'F3',
      InvoiceType.r1 => 'R1',
      InvoiceType.r5 => 'R5',
    };
    final importe = totalAmount.toFixedString();

    return '$baseUrl'
        '?nif=$nif'
        '&numserie=$numSerie'
        '&fecha=$fecha'
        '&tipo=$tipo'
        '&importe=$importe';
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
