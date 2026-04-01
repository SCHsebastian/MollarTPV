import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/repositories/invoice_repository_impl.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class _MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

void main() {
  late InvoiceDatabase db;
  late InvoiceDao dao;
  late InvoiceRepositoryImpl repo;
  late _MockBusinessConfigRepository mockConfigRepo;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
    mockConfigRepo = _MockBusinessConfigRepository();
    repo = InvoiceRepositoryImpl(
      invoiceDao: dao,
      hashService: const InvoiceHashService(),
      configRepository: mockConfigRepo,
      qrService: const InvoiceQrService(),
      pdfBuilder: const ReceiptPdfBuilder(),
    );
  });

  tearDown(() => db.close());

  group('Hash chain integration', () {
    test('first invoice gets a hash with no previousHash', () async {
      final result = await repo.issueInvoice(
        lineItems: [
          InvoiceLineItem(
            description: 'Haircut',
            quantity: 1,
            unitPrice: Money.fromTrusted(25),
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        taxBreakdowns: [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: Money.fromTrusted(20.66),
            cuotaIva: Money.fromTrusted(4.34),
          ),
        ],
        totalAmount: Money.fromTrusted(25),
        totalTax: Money.fromTrusted(4.34),
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      expect(result.isRight(), true);
      final invoice = result.getOrElse((_) => throw Exception());
      expect(invoice.currentHash, isNotNull);
      expect(invoice.currentHash!.value.length, 64);
      expect(invoice.previousHash, isNull);
    });

    test('second invoice chains to first hash', () async {
      // Issue first invoice
      final first = await repo.issueInvoice(
        lineItems: [
          InvoiceLineItem(
            description: 'Haircut',
            quantity: 1,
            unitPrice: Money.fromTrusted(25),
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        taxBreakdowns: [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: Money.fromTrusted(20.66),
            cuotaIva: Money.fromTrusted(4.34),
          ),
        ],
        totalAmount: Money.fromTrusted(25),
        totalTax: Money.fromTrusted(4.34),
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      final firstInvoice = first.getOrElse((_) => throw Exception());

      // Issue second invoice
      final second = await repo.issueInvoice(
        lineItems: [
          InvoiceLineItem(
            description: 'Color',
            quantity: 1,
            unitPrice: Money.fromTrusted(50),
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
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
        nif: '12345678Z',
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      final secondInvoice = second.getOrElse((_) => throw Exception());
      expect(secondInvoice.previousHash, firstInvoice.currentHash);
      expect(secondInvoice.currentHash, isNot(firstInvoice.currentHash));
    });

    test('different series have independent chains', () async {
      // Issue invoice in series A
      final resultA = await repo.issueInvoice(
        lineItems: [
          InvoiceLineItem(
            description: 'Haircut',
            quantity: 1,
            unitPrice: Money.fromTrusted(25),
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        taxBreakdowns: [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: Money.fromTrusted(20.66),
            cuotaIva: Money.fromTrusted(4.34),
          ),
        ],
        totalAmount: Money.fromTrusted(25),
        totalTax: Money.fromTrusted(4.34),
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      // Issue invoice in series B
      final resultB = await repo.issueInvoice(
        lineItems: [
          InvoiceLineItem(
            description: 'Massage',
            quantity: 1,
            unitPrice: Money.fromTrusted(40),
            ivaType: IvaType.general,
          ),
        ],
        invoiceType: InvoiceType.f2,
        clientId: null,
        seriesPrefix: InvoiceSeries.fromTrusted('B'),
        taxBreakdowns: [
          TaxBreakdown(
            ivaType: IvaType.general,
            tipoImpositivo: 21,
            baseImponible: Money.fromTrusted(33.06),
            cuotaIva: Money.fromTrusted(6.94),
          ),
        ],
        totalAmount: Money.fromTrusted(40),
        totalTax: Money.fromTrusted(6.94),
        nif: '12345678Z',
        generatedAt: '2027-01-15T19:30:00+01:00',
      );

      final invoiceA = resultA.getOrElse((_) => throw Exception());
      final invoiceB = resultB.getOrElse((_) => throw Exception());

      // Both are first in their series — no previousHash
      expect(invoiceA.previousHash, isNull);
      expect(invoiceB.previousHash, isNull);

      // Hashes are different (different series, amounts)
      expect(invoiceA.currentHash, isNot(invoiceB.currentHash));
    });
  });
}
