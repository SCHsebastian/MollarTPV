import 'dart:io';

import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/services/receipt_data.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Concrete implementation of [InvoiceRepository].
///
/// Coordinates between domain expectations and the drift DAO.
class InvoiceRepositoryImpl implements InvoiceRepository {
  InvoiceRepositoryImpl({
    required InvoiceDao invoiceDao,
    required InvoiceHashService hashService,
    required BusinessConfigRepository configRepository,
    required InvoiceQrService qrService,
    required ReceiptPdfBuilder pdfBuilder,
    Uuid? uuid,
  })  : _invoiceDao = invoiceDao,
        _hashService = hashService,
        _configRepository = configRepository,
        _qrService = qrService,
        _pdfBuilder = pdfBuilder,
        _uuid = uuid ?? const Uuid();

  final InvoiceDao _invoiceDao;
  final InvoiceHashService _hashService;
  final BusinessConfigRepository _configRepository;
  final InvoiceQrService _qrService;
  final ReceiptPdfBuilder _pdfBuilder;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
    required InvoiceType invoiceType,
    required String? clientId,
    required InvoiceSeries seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required Money totalAmount,
    required Money totalTax,
    required String nif,
    required String generatedAt,
    List<PaymentEntry> payments = const [],
  }) async {
    try {
      final invoiceId = _uuid.v4();
      final now = DateTime.now();

      final invoiceRecord = InvoiceRecord(
        id: invoiceId,
        seriesPrefix: seriesPrefix.value,
        sequentialNumber: 0, // Placeholder — DAO assigns the real number.
        invoiceType: invoiceType.name,
        clientId: clientId,
        totalAmount: totalAmount.value,
        totalTax: totalTax.value,
        issuedAt: now,
        generatedAt: now,
        status: payments.isEmpty
            ? InvoiceStatus.issued.name
            : InvoiceStatus.paid.name,
        updatedAt: now,
        deviceOrigin: 'D01',
      );

      final lineItemRecords = lineItems
          .map(
            (item) => LineItemRecord(
              id: 0,
              invoiceId: invoiceId,
              description: item.description,
              quantity: item.quantity,
              unitPrice: item.unitPrice.value,
              ivaType: item.ivaType.name,
              productId: item.productId,
              updatedAt: now,
              deviceOrigin: 'D01',
            ),
          )
          .toList();

      final breakdownRecords = taxBreakdowns
          .map(
            (b) => TaxBreakdownRecord(
              id: 0,
              invoiceId: invoiceId,
              ivaType: b.ivaType.name,
              tipoImpositivo: b.tipoImpositivo,
              baseImponible: b.baseImponible.value,
              cuotaIva: b.cuotaIva.value,
              updatedAt: now,
              deviceOrigin: 'D01',
            ),
          )
          .toList();

      final paymentRecords = payments
          .map((p) => PaymentRecord(
                id: 0,
                invoiceId: invoiceId,
                method: p.method.name,
                amount: p.amount.value,
                updatedAt: now,
                deviceOrigin: 'D01',
              ))
          .toList();

      final result = await _invoiceDao.insertInvoiceWithDetails(
        invoice: invoiceRecord,
        items: lineItemRecords,
        breakdowns: breakdownRecords,
        payments: paymentRecords,
        computeHash: (sequenceNumber, previousHash) {
          return _hashService.computeAltaHash(
            nif: nif,
            seriesPrefix: seriesPrefix,
            issuedAt: now,
            invoiceType: invoiceType,
            totalTax: totalTax,
            totalAmount: totalAmount,
            previousHash: previousHash ?? '',
            generatedAt: generatedAt,
          ).value;
        },
        hashData: HashInsertData(
          nif: nif,
          generatedAtIso: generatedAt,
        ),
      );

      final issuedStatus =
          payments.isEmpty ? InvoiceStatus.issued : InvoiceStatus.paid;

      return Right(
        Invoice(
          id: invoiceId,
          seriesPrefix: seriesPrefix,
          sequentialNumber: result.sequentialNumber,
          invoiceType: invoiceType,
          lineItems: lineItems,
          taxBreakdowns: taxBreakdowns,
          totalAmount: totalAmount,
          totalTax: totalTax,
          issuedAt: now,
          generatedAt: now,
          status: issuedStatus,
          clientId: clientId,
          currentHash: result.currentHash != null
              ? InvoiceHash.fromTrusted(result.currentHash!)
              : null,
          previousHash: result.previousHash != null
              ? InvoiceHash.fromTrusted(result.previousHash!)
              : null,
          payments: payments,
        ),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to issue invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Invoice>>> getInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus> statuses,
  }) async {
    try {
      final invoiceRecords = await _invoiceDao.fetchInvoices(
        startDate: startDate,
        endDate: endDate,
        statuses: statuses.isNotEmpty ? statuses : null,
      );

      final domainInvoices = <Invoice>[];

      for (final record in invoiceRecords) {
        final lineItemRecords =
            await _invoiceDao.getLineItemsByInvoiceId(record.id);
        final breakdownRecords =
            await _invoiceDao.getTaxBreakdownsByInvoiceId(record.id);
        final hashRecord = await _invoiceDao.getHashByInvoiceId(record.id);
        final paymentRecords =
            await _invoiceDao.getPaymentsByInvoiceId(record.id);

        domainInvoices.add(
          _toDomain(
            record,
            lineItemRecords,
            breakdownRecords,
            paymentRecords: paymentRecords,
            currentHash: hashRecord?.currentHash,
            previousHash: hashRecord?.previousHash,
          ),
        );
      }

      return Right(domainInvoices);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to fetch invoices: $e'));
    }
  }

  @override
  Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId) async {
    try {
      final record = await _invoiceDao.getInvoiceById(invoiceId);
      if (record == null) {
        return Left(CacheFailure('Invoice not found: $invoiceId'));
      }

      final lineItemRecords =
          await _invoiceDao.getLineItemsByInvoiceId(invoiceId);
      final breakdownRecords =
          await _invoiceDao.getTaxBreakdownsByInvoiceId(invoiceId);
      final hashRecord = await _invoiceDao.getHashByInvoiceId(invoiceId);
      final paymentRecords =
          await _invoiceDao.getPaymentsByInvoiceId(invoiceId);

      return Right(_toDomain(
        record,
        lineItemRecords,
        breakdownRecords,
        paymentRecords: paymentRecords,
        currentHash: hashRecord?.currentHash,
        previousHash: hashRecord?.previousHash,
      ));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, VoidResult>> voidInvoice({
    required String invoiceId,
    required String nif,
    required String generatedAt,
  }) async {
    try {
      final invoice = await _invoiceDao.getInvoiceById(invoiceId);
      if (invoice == null) {
        return Left(CacheFailure('Invoice not found: $invoiceId'));
      }

      final result = await _invoiceDao.insertAnulacionRecord(
        invoiceId: invoiceId,
        seriesPrefix: invoice.seriesPrefix,
        nif: nif,
        generatedAtIso: generatedAt,
        computeHash: (previousHash) => _hashService.computeAnulacionHash(
          nif: nif,
          seriesPrefix: InvoiceSeries.fromTrusted(invoice.seriesPrefix),
          issuedAt: invoice.issuedAt.toLocal(),
          previousHash: previousHash ?? '',
          generatedAt: generatedAt,
        ).value,
      );

      // Re-fetch to get updated status and full domain object.
      final updatedResult = await getInvoiceById(invoiceId);
      return updatedResult.fold(
        Left.new,
        (updatedInvoice) => Right(VoidResult(
          voidedInvoice: updatedInvoice,
          anulacionHash: InvoiceHash.fromTrusted(result.currentHash),
        )),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to void invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, RectificativaResult>> issueRectificativa({
    required String originalInvoiceId,
    required CorrectionMethod correctionMethod,
    required InvoiceType rectificativaType,
    required List<InvoiceLineItem> lineItems,
    required List<PaymentEntry> payments,
    required InvoiceSeries seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required Money totalAmount,
    required Money totalTax,
    required String nif,
    required String generatedAt,
    String? clientId,
  }) async {
    try {
      final invoiceId = _uuid.v4();
      final now = DateTime.now();

      final invoiceRecord = InvoiceRecord(
        id: invoiceId,
        seriesPrefix: seriesPrefix.value,
        sequentialNumber: 0,
        invoiceType: rectificativaType.name,
        clientId: clientId,
        totalAmount: totalAmount.value,
        totalTax: totalTax.value,
        issuedAt: now,
        generatedAt: now,
        status: payments.isEmpty
            ? InvoiceStatus.issued.name
            : InvoiceStatus.paid.name,
        rectifiedInvoiceId: originalInvoiceId,
        correctionMethod: correctionMethod.name,
        updatedAt: now,
        deviceOrigin: 'D01',
      );

      final lineItemRecords = lineItems
          .map((item) => LineItemRecord(
                id: 0,
                invoiceId: invoiceId,
                description: item.description,
                quantity: item.quantity,
                unitPrice: item.unitPrice.value,
                ivaType: item.ivaType.name,
                productId: item.productId,
                updatedAt: now,
                deviceOrigin: 'D01',
              ))
          .toList();

      final breakdownRecords = taxBreakdowns
          .map((b) => TaxBreakdownRecord(
                id: 0,
                invoiceId: invoiceId,
                ivaType: b.ivaType.name,
                tipoImpositivo: b.tipoImpositivo,
                baseImponible: b.baseImponible.value,
                cuotaIva: b.cuotaIva.value,
                updatedAt: now,
                deviceOrigin: 'D01',
              ))
          .toList();

      final paymentRecords = payments
          .map((p) => PaymentRecord(
                id: 0,
                invoiceId: invoiceId,
                method: p.method.name,
                amount: p.amount.value,
                updatedAt: now,
                deviceOrigin: 'D01',
              ))
          .toList();

      final result = await _invoiceDao.insertInvoiceWithDetails(
        invoice: invoiceRecord,
        items: lineItemRecords,
        breakdowns: breakdownRecords,
        payments: paymentRecords,
        computeHash: (sequenceNumber, previousHash) {
          return _hashService.computeAltaHash(
            nif: nif,
            seriesPrefix: seriesPrefix,
            issuedAt: now,
            invoiceType: rectificativaType,
            totalTax: totalTax,
            totalAmount: totalAmount,
            previousHash: previousHash ?? '',
            generatedAt: generatedAt,
          ).value;
        },
        hashData: HashInsertData(
          nif: nif,
          generatedAtIso: generatedAt,
        ),
      );

      // Mark original invoice as corrected.
      await _invoiceDao.updateInvoiceStatus(originalInvoiceId, 'corrected');

      // Build the rectificativa domain object directly from inserted data.
      final rectificativaStatus =
          payments.isEmpty ? InvoiceStatus.issued : InvoiceStatus.paid;

      final rectificativa = Invoice(
        id: invoiceId,
        seriesPrefix: seriesPrefix,
        sequentialNumber: result.sequentialNumber,
        invoiceType: rectificativaType,
        lineItems: lineItems,
        taxBreakdowns: taxBreakdowns,
        totalAmount: totalAmount,
        totalTax: totalTax,
        issuedAt: now,
        generatedAt: now,
        status: rectificativaStatus,
        clientId: clientId,
        currentHash: result.currentHash != null
            ? InvoiceHash.fromTrusted(result.currentHash!)
            : null,
        previousHash: result.previousHash != null
            ? InvoiceHash.fromTrusted(result.previousHash!)
            : null,
        payments: payments,
        rectifiedInvoiceId: originalInvoiceId,
        correctionMethod: correctionMethod,
      );

      // Re-fetch original to get its updated 'corrected' status.
      final originalResult = await getInvoiceById(originalInvoiceId);
      return originalResult.fold(
        Left.new,
        (originalInvoice) => Right(RectificativaResult(
          rectificativa: rectificativa,
          originalInvoice: originalInvoice,
        )),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to issue rectificativa: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportInvoiceToPdf(
    String invoiceId,
  ) async {
    try {
      // 1. Get invoice with full data
      final invoiceResult = await getInvoiceById(invoiceId);
      return invoiceResult.fold(
        Left.new,
        (invoice) async {
          // 2. Get business config
          final configResult = await _configRepository.getConfig();
          return configResult.fold(
            Left.new,
            (config) async {
              if (config == null) {
                return const Left(
                  CacheFailure('Business config required for PDF export'),
                );
              }

              // 3. Build QR URL
              final qrUrl = _qrService.generateVerificationUrl(
                nif: config.nif.value,
                seriesPrefix: invoice.seriesPrefix,
                sequentialNumber: invoice.sequentialNumber,
                issuedAt: invoice.issuedAt,
                invoiceType: invoice.invoiceType,
                totalAmount: invoice.totalAmount,
              );

              // 4. Build receipt data
              final receiptData = ReceiptData(
                businessName: config.nombreRazon,
                businessNif: config.nif.value,
                businessAddress:
                    '${config.street}, ${config.postalCode} ${config.city}',
                invoice: invoice,
                qrUrl: qrUrl,
              );

              // 5. Generate PDF
              final pdfBytes = await _pdfBuilder.build(receiptData);

              // 6. Save to file
              final dir = await getApplicationDocumentsDirectory();
              final fileName = 'invoice_${invoice.displayNumber}'
                  '_${DateTime.now().millisecondsSinceEpoch}.pdf';
              final file = File('${dir.path}/$fileName');
              await file.writeAsBytes(pdfBytes);

              return Right(file.path);
            },
          );
        },
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to export invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, DateTime?>> getLastInvoiceTimestamp(
    InvoiceSeries seriesPrefix,
  ) async {
    try {
      final lastHash =
          await _invoiceDao.getLastHashForSeries(seriesPrefix.value);
      if (lastHash == null) return const Right(null);

      final invoice =
          await _invoiceDao.getInvoiceById(lastHash.invoiceId);
      return Right(invoice?.generatedAt);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get last timestamp: $e'));
    }
  }

  Invoice _toDomain(
    InvoiceRecord record,
    List<LineItemRecord> lineItemRecords,
    List<TaxBreakdownRecord> breakdownRecords, {
    List<PaymentRecord> paymentRecords = const [],
    String? currentHash,
    String? previousHash,
  }) {
    final lineItems = lineItemRecords
        .map(
          (item) => InvoiceLineItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: Money.fromTrusted(item.unitPrice),
            ivaType: IvaType.values.byName(item.ivaType),
            productId: item.productId,
            parentLineIndex: item.parentLineIndex,
          ),
        )
        .toList();

    final taxBreakdowns = breakdownRecords
        .map(
          (b) => TaxBreakdown(
            ivaType: IvaType.values.byName(b.ivaType),
            tipoImpositivo: b.tipoImpositivo,
            baseImponible: Money.fromTrusted(b.baseImponible),
            cuotaIva: Money.fromTrusted(b.cuotaIva),
          ),
        )
        .toList();

    final payments = paymentRecords
        .map((p) => PaymentEntry(
              method: PaymentMethod.values.byName(p.method),
              amount: Money.fromTrusted(p.amount),
            ))
        .toList();

    return Invoice(
      id: record.id,
      seriesPrefix: InvoiceSeries.fromTrusted(record.seriesPrefix),
      sequentialNumber: record.sequentialNumber,
      invoiceType: InvoiceType.values.byName(record.invoiceType),
      lineItems: lineItems,
      taxBreakdowns: taxBreakdowns,
      totalAmount: Money.fromTrusted(record.totalAmount),
      totalTax: Money.fromTrusted(record.totalTax),
      issuedAt: record.issuedAt,
      generatedAt: record.generatedAt,
      status: InvoiceStatus.values.byName(record.status),
      clientId: record.clientId,
      currentHash: currentHash != null
          ? InvoiceHash.fromTrusted(currentHash)
          : null,
      previousHash: previousHash != null
          ? InvoiceHash.fromTrusted(previousHash)
          : null,
      payments: payments,
      rectifiedInvoiceId: record.rectifiedInvoiceId,
      correctionMethod: record.correctionMethod != null
          ? CorrectionMethod.values.byName(record.correctionMethod!)
          : null,
    );
  }
}
