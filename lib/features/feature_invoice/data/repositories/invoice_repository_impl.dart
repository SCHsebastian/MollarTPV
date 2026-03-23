import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/data/datasources/invoice_dao.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:uuid/uuid.dart';

/// Concrete implementation of [InvoiceRepository].
///
/// Coordinates between domain expectations and the drift DAO.
/// All infrastructure concerns (ID generation, record mapping, error handling)
/// are encapsulated here — the domain stays clean.
class InvoiceRepositoryImpl implements InvoiceRepository {
  InvoiceRepositoryImpl({
    required InvoiceDao invoiceDao,
    Uuid? uuid,
  })  : _invoiceDao = invoiceDao,
        _uuid = uuid ?? const Uuid();

  final InvoiceDao _invoiceDao;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
  }) async {
    try {
      final invoiceId = _uuid.v4();
      final now = DateTime.now();

      final invoiceRecord = InvoiceRecord(
        id: invoiceId,
        issuedAt: now,
        status: InvoiceStatus.issued.name,
      );

      final lineItemRecords = lineItems
          .map(
            (item) => LineItemRecord(
              id: 0, // Auto-incremented by drift.
              invoiceId: invoiceId,
              description: item.description,
              quantity: item.quantity,
              unitPrice: item.unitPrice,
              ivaType: item.ivaType.name,
              productId: item.productId,
            ),
          )
          .toList();

      await _invoiceDao.insertInvoiceWithItems(
        invoice: invoiceRecord,
        items: lineItemRecords,
      );

      return Right(
        Invoice(
          id: invoiceId,
          lineItems: lineItems,
          issuedAt: now,
          status: InvoiceStatus.issued,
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

        domainInvoices.add(
          Invoice(
            id: record.id,
            lineItems: lineItems,
            issuedAt: record.issuedAt,
            status: InvoiceStatus.values.byName(record.status),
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

      return Right(
        Invoice(
          id: record.id,
          lineItems: lineItems,
          issuedAt: record.issuedAt,
          status: InvoiceStatus.values.byName(record.status),
        ),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> voidInvoice(String invoiceId) async {
    try {
      await _invoiceDao.updateInvoiceStatus(
        invoiceId,
        InvoiceStatus.cancelled.name,
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to void invoice: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId) async {
    try {
      // Placeholder: integrate with pdf generation service later
      return const Right('Invoice exported successfully');
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to export invoice: $e'));
    }
  }
}
