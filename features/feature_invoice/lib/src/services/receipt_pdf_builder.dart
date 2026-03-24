import 'dart:typed_data';

import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Builds a receipt PDF from [ReceiptData].
///
/// Returns raw PDF bytes. The caller decides whether to save to file,
/// print, or share.
class ReceiptPdfBuilder {
  const ReceiptPdfBuilder();

  Future<Uint8List> build(ReceiptData data) async {
    final regular = await PdfGoogleFonts.robotoRegular();
    final bold = await PdfGoogleFonts.robotoBold();
    final symbolFont = await PdfGoogleFonts.notoSansSymbols2Regular();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: bold,
        fontFallback: [symbolFont],
      ),
    );
    final invoice = data.invoice;

    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          80 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Business header
            pw.Center(
              child: pw.Text(
                data.businessName,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Center(
              child: pw.Text(
                'NIF: ${data.businessNif}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.Center(
              child: pw.Text(
                data.businessAddress,
                style: const pw.TextStyle(fontSize: 9),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Invoice info
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  invoice.displayNumber,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _formatDate(invoice.issuedAt),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
            pw.Text(
              invoice.invoiceType == InvoiceType.f1
                  ? 'Factura completa (F1)'
                  : 'Factura simplificada (F2)',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Line items
            ...invoice.lineItems.map(
              (item) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        item.description,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.Text(
                      'x${item.quantity}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '${item.totalPrice.toStringAsFixed(2)} \u20ac',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Tax breakdown
            pw.Row(
              children: [
                _headerCell('IVA', flex: 2),
                _headerCell('Base'),
                _headerCell('Cuota'),
              ],
            ),
            ...invoice.taxBreakdowns.map(
              (b) => pw.Row(
                children: [
                  _cell(
                    '${b.tipoImpositivo.toStringAsFixed(0)}%',
                    flex: 2,
                  ),
                  _cell(
                    '${b.baseImponible.toStringAsFixed(2)} \u20ac',
                  ),
                  _cell(
                    '${b.cuotaIva.toStringAsFixed(2)} \u20ac',
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Totals
            _totalRow(
              'Base imponible',
              (invoice.totalAmount - invoice.totalTax).toStringAsFixed(2),
            ),
            _totalRow(
              'Impuestos',
              invoice.totalTax.toStringAsFixed(2),
            ),
            pw.SizedBox(height: 4),
            _totalRow(
              'TOTAL',
              invoice.totalAmount.toStringAsFixed(2),
              bold: true,
              fontSize: 14,
            ),
            pw.SizedBox(height: 12),

            // QR code
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: data.qrUrl,
                width: 35 * PdfPageFormat.mm,
                height: 35 * PdfPageFormat.mm,
              ),
            ),
            pw.SizedBox(height: 8),

            // VERI*FACTU legend
            pw.Center(
              child: pw.Text(
                'VERI*FACTU',
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            if (invoice.currentHash != null)
              pw.Center(
                child: pw.Text(
                  'Hash: ${invoice.currentHash!.substring(0, 8)}...',
                  style: const pw.TextStyle(fontSize: 7),
                ),
              ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static pw.Widget _headerCell(String text, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _cell(String text, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(text, style: const pw.TextStyle(fontSize: 8)),
    );
  }

  static pw.Widget _totalRow(
    String label,
    String amount, {
    bool bold = false,
    double fontSize = 10,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : null,
          ),
        ),
        pw.Text(
          '$amount \u20ac',
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : null,
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
