import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

/// Domain contract for invoice persistence.
///
/// The domain layer defines WHAT it needs; the data layer decides HOW.
/// Returns `Either<Failure, T>` for explicit, composable error handling.
abstract class InvoiceRepository {
  /// Creates and persists a new invoice with status [InvoiceStatus.issued].
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
  });

  /// Retrieves invoices matching the given filters.
  Future<Either<Failure, List<Invoice>>> getInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus> statuses,
  });

  /// Retrieves a single invoice by [invoiceId].
  Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId);

  /// Marks an invoice as cancelled (voided).
  Future<Either<Failure, void>> voidInvoice(String invoiceId);

  /// Exports an invoice to PDF and returns the file path.
  Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId);
}
