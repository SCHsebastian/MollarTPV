import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/entities/tax_breakdown.dart';

/// Domain contract for invoice persistence.
///
/// The domain layer defines WHAT it needs; the data layer decides HOW.
/// Returns `Either<Failure, T>` for explicit, composable error handling.
abstract class InvoiceRepository {
  /// Creates and persists a new invoice with all computed data.
  ///
  /// [nif] and [generatedAt] are required for SHA-256 hash chain computation.
  /// [generatedAt] must be an ISO 8601 string with timezone offset.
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

  /// Returns the generatedAt timestamp of the most recent invoice
  /// in a [seriesPrefix]. Returns null if no invoices exist.
  Future<Either<Failure, DateTime?>> getLastInvoiceTimestamp(
    String seriesPrefix,
  );
}
