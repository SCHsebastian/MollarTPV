import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  const builder = ReceiptPdfBuilder();

  ReceiptData sampleData() => ReceiptData(
        businessName: 'Test Business S.L.',
        businessNif: '12345678Z',
        businessAddress: 'Calle Test 1, 07001 Palma',
        invoice: Invoice(
          id: 'inv-1',
          seriesPrefix: 'A',
          sequentialNumber: 1,
          invoiceType: InvoiceType.f2,
          lineItems: const [
            InvoiceLineItem(
              description: 'Haircut',
              quantity: 1,
              unitPrice: 25,
              ivaType: IvaType.general,
            ),
          ],
          taxBreakdowns: const [
            TaxBreakdown(
              ivaType: IvaType.general,
              tipoImpositivo: 21,
              baseImponible: 20.66,
              cuotaIva: 4.34,
            ),
          ],
          totalAmount: 25,
          totalTax: 4.34,
          issuedAt: DateTime(2027, 1, 15),
          generatedAt: DateTime(2027, 1, 15),
          status: InvoiceStatus.issued,
          currentHash: 'abcdef1234567890abcdef1234567890'
              'abcdef1234567890abcdef1234567890',
        ),
        qrUrl: 'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
            '?nif=12345678Z&numserie=A000001'
            '&fecha=15-01-2027&tipo=F2&importe=25.00',
      );

  test('generates non-empty PDF bytes', () async {
    final bytes = await builder.build(sampleData());
    expect(bytes, isNotEmpty);
    // PDF magic bytes: %PDF
    expect(bytes[0], 0x25); // %
    expect(bytes[1], 0x50); // P
    expect(bytes[2], 0x44); // D
    expect(bytes[3], 0x46); // F
  });

  test('generates PDF for invoice without hash', () async {
    final data = ReceiptData(
      businessName: 'Test',
      businessNif: '12345678Z',
      businessAddress: 'Address',
      invoice: Invoice(
        id: 'inv-2',
        seriesPrefix: 'A',
        sequentialNumber: 2,
        invoiceType: InvoiceType.f2,
        lineItems: const [
          InvoiceLineItem(
            description: 'Item',
            quantity: 1,
            unitPrice: 10,
            ivaType: IvaType.general,
          ),
        ],
        taxBreakdowns: const [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: 8.26,
            cuotaIva: 1.74,
          ),
        ],
        totalAmount: 10,
        totalTax: 1.74,
        issuedAt: DateTime(2027, 1, 15),
        generatedAt: DateTime(2027, 1, 15),
        status: InvoiceStatus.issued,
      ),
      qrUrl: 'https://example.com',
    );

    final bytes = await builder.build(data);
    expect(bytes, isNotEmpty);
  });
}
