import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  test('full flow: QR URL + PDF generation', () async {
    const qrService = InvoiceQrService();
    const pdfBuilder = ReceiptPdfBuilder();

    final invoice = Invoice(
      id: 'flow-test',
      seriesPrefix: InvoiceSeries.fromTrusted('A'),
      sequentialNumber: 1,
      invoiceType: InvoiceType.f2,
      lineItems: [
        InvoiceLineItem(
          description: 'Service',
          quantity: 1,
          unitPrice: Money.fromTrusted(50),
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: Money.fromTrusted(41.32),
          cuotaIva: Money.fromTrusted(8.68),
        ),
      ],
      totalAmount: Money.fromTrusted(50),
      totalTax: Money.fromTrusted(8.68),
      issuedAt: DateTime(2027, 1, 15),
      generatedAt: DateTime(2027, 1, 15),
      status: InvoiceStatus.issued,
      currentHash: InvoiceHash.fromTrusted('a' * 64),
    );

    // Generate QR URL
    final qrUrl = qrService.generateVerificationUrl(
      nif: '12345678Z',
      seriesPrefix: invoice.seriesPrefix,
      sequentialNumber: invoice.sequentialNumber,
      issuedAt: invoice.issuedAt,
      invoiceType: invoice.invoiceType,
      totalAmount: invoice.totalAmount,
    );
    expect(qrUrl, contains('nif=12345678Z'));
    expect(qrUrl, contains('numserie=A000001'));

    // Generate PDF
    final receiptData = ReceiptData(
      businessName: 'Test S.L.',
      businessNif: '12345678Z',
      businessAddress: 'Calle Test 1, 07001 Palma',
      invoice: invoice,
      qrUrl: qrUrl,
    );

    final pdfBytes = await pdfBuilder.build(receiptData);
    expect(pdfBytes.length, greaterThan(100));
    // PDF magic bytes: %PDF
    expect(pdfBytes[0], 0x25);
    expect(pdfBytes[1], 0x50);
    expect(pdfBytes[2], 0x44);
    expect(pdfBytes[3], 0x46);
  });
}
