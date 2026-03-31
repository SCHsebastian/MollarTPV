import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  const service = InvoiceQrService();

  group('generateVerificationUrl', () {
    test('generates correct URL for F2 invoice', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalAmount: Money.fromTrusted(25.00),
      );

      expect(
        url,
        'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
        '?nif=12345678Z'
        '&numserie=A000001'
        '&fecha=15-01-2027'
        '&tipo=F2'
        '&importe=25.00',
      );
    });

    test('generates correct URL for F1 invoice', () {
      final url = service.generateVerificationUrl(
        nif: 'B12345678',
        seriesPrefix: InvoiceSeries.fromTrusted('B'),
        sequentialNumber: 42,
        issuedAt: DateTime(2027, 3, 5),
        invoiceType: InvoiceType.f1,
        totalAmount: Money.fromTrusted(3500.50),
      );

      expect(
        url,
        'https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR'
        '?nif=B12345678'
        '&numserie=B000042'
        '&fecha=05-03-2027'
        '&tipo=F1'
        '&importe=3500.50',
      );
    });

    test('zero-pads sequential number to 6 digits', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        sequentialNumber: 7,
        issuedAt: DateTime(2027, 1, 1),
        invoiceType: InvoiceType.f2,
        totalAmount: Money.fromTrusted(10),
      );

      expect(url, contains('numserie=A000007'));
    });

    test('formats amount with exactly 2 decimal places', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 1),
        invoiceType: InvoiceType.f2,
        totalAmount: Money.fromTrusted(100),
      );

      expect(url, contains('importe=100.00'));
    });

    test('formats date as DD-MM-YYYY with zero padding', () {
      final url = service.generateVerificationUrl(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        sequentialNumber: 1,
        issuedAt: DateTime(2027, 1, 5),
        invoiceType: InvoiceType.f2,
        totalAmount: Money.fromTrusted(10),
      );

      expect(url, contains('fecha=05-01-2027'));
    });
  });
}
