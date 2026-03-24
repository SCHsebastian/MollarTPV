import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// All data needed to render a receipt PDF.
///
/// Decouples PDF generation from Drift/BLoC/repository concerns.
/// Built by the repository before passing to `ReceiptPdfBuilder`.
class ReceiptData {
  const ReceiptData({
    required this.businessName,
    required this.businessNif,
    required this.businessAddress,
    required this.invoice,
    required this.qrUrl,
  });

  final String businessName;
  final String businessNif;
  final String businessAddress;
  final Invoice invoice;
  final String qrUrl;
}
