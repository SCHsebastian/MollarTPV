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
    required String seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required double totalAmount,
    required double totalTax,
    required String nif,
    required String generatedAt,
    List<PaymentEntry> payments = const [],
  }) async {
    try {
      final invoiceId = _uuid.v4();
      final now = DateTime.now();

      final invoiceRecord = InvoiceRecord(
        id: invoiceId,
        seriesPrefix: seriesPrefix,
        sequentialNumber: 0, // Placeholder — DAO assigns the real number.
        invoiceType: invoiceType.name,
        clientId: clientId,
        totalAmount: totalAmount,
        totalTax: totalTax,
        issuedAt: now,
        generatedAt: now,
        status: InvoiceStatus.issued.name,
      );

      final lineItemRecords = lineItems
          .map(
            (item) => LineItemRecord(
              id: 0,
              invoiceId: invoiceId,
              description: item.description,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              ivaType: item.ivaType.name,
              productId: item.productId,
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
              baseImponible: b.baseImponible,
              cuotaIva: b.cuotaIva,
            ),
          )
          .toList();

      final result = await _invoiceDao.insertInvoiceWithDetails(
        invoice: invoiceRecord,
        items: lineItemRecords,
        breakdowns: breakdownRecords,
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
          );
        },
        hashData: HashInsertData(
          nif: nif,
          generatedAtIso: generatedAt,
        ),
      );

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
          status: InvoiceStatus.issued,
          clientId: clientId,
          currentHash: result.currentHash,
          previousHash: result.previousHash,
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

        domainInvoices.add(
          _toDomain(
            record,
            lineItemRecords,
            breakdownRecords,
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

      return Right(_toDomain(
        record,
        lineItemRecords,
        breakdownRecords,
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
    // TODO(sp5-7): Full implementation — insert anulación hash record.
    throw UnimplementedError('Will be implemented in Task 7');
  }

  @override
  Future<Either<Failure, RectificativaResult>> issueRectificativa({
    required String originalInvoiceId,
    required CorrectionMethod correctionMethod,
    required InvoiceType rectificativaType,
    required List<InvoiceLineItem> lineItems,
    required List<PaymentEntry> payments,
    required String seriesPrefix,
    required List<TaxBreakdown> taxBreakdowns,
    required double totalAmount,
    required double totalTax,
    required String nif,
    required String generatedAt,
    String? clientId,
  }) async {
    // TODO(sp5-7): Full implementation — insert rectificativa into hash chain.
    throw UnimplementedError('Will be implemented in Task 7');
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
    String seriesPrefix,
  ) async {
    try {
      final lastHash =
          await _invoiceDao.getLastHashForSeries(seriesPrefix);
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
    String? currentHash,
    String? previousHash,
  }) {
    final lineItems = lineItemRecords
        .map(
          (item) => InvoiceLineItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            ivaType: IvaType.values.byName(item.ivaType),
            productId: item.productId,
          ),
        )
        .toList();

    final taxBreakdowns = breakdownRecords
        .map(
          (b) => TaxBreakdown(
            ivaType: IvaType.values.byName(b.ivaType),
            tipoImpositivo: b.tipoImpositivo,
            baseImponible: b.baseImponible,
            cuotaIva: b.cuotaIva,
          ),
        )
        .toList();

    return Invoice(
      id: record.id,
      seriesPrefix: record.seriesPrefix,
      sequentialNumber: record.sequentialNumber,
      invoiceType: InvoiceType.values.byName(record.invoiceType),
      lineItems: lineItems,
      taxBreakdowns: taxBreakdowns,
      totalAmount: record.totalAmount,
      totalTax: record.totalTax,
      issuedAt: record.issuedAt,
      generatedAt: record.generatedAt,
      status: InvoiceStatus.values.byName(record.status),
      clientId: record.clientId,
      currentHash: currentHash,
      previousHash: previousHash,
    );
  }
}
