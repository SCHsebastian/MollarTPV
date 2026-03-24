import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/tables/invoice_tables.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart'
    show InvoiceStatus;

part 'invoice_dao.g.dart';

/// Data Access Object for invoice persistence operations.
@DriftAccessor(
  tables: [
    Invoices,
    InvoiceLineItems,
    InvoiceTaxBreakdowns,
    InvoiceCounters,
    InvoiceHashes,
  ],
)
class InvoiceDao extends DatabaseAccessor<GeneratedDatabase>
    with _$InvoiceDaoMixin {
  InvoiceDao(super.attachedDatabase);

  /// Inserts an invoice, its line items, tax breakdowns, and increments
  /// the series counter — all in a single atomic transaction.
  Future<int> insertInvoiceWithDetails({
    required InvoiceRecord invoice,
    required List<LineItemRecord> items,
    required List<TaxBreakdownRecord> breakdowns,
  }) {
    return transaction(() async {
      // 1. Get next sequential number atomically.
      final counter = await (select(invoiceCounters)
            ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix)))
          .getSingleOrNull();

      final nextNumber = (counter?.lastNumber ?? 0) + 1;

      if (counter == null) {
        await into(invoiceCounters).insert(
          InvoiceCountersCompanion.insert(
            seriesPrefix: invoice.seriesPrefix,
            lastNumber: nextNumber,
          ),
        );
      } else {
        await (update(invoiceCounters)
              ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix)))
            .write(InvoiceCountersCompanion(
          lastNumber: Value(nextNumber),
        ));
      }

      // 2. Insert the invoice with the sequential number.
      await into(invoices).insert(
        InvoicesCompanion.insert(
          id: invoice.id,
          seriesPrefix: invoice.seriesPrefix,
          sequentialNumber: nextNumber,
          invoiceType: invoice.invoiceType,
          clientId: Value(invoice.clientId),
          totalAmount: invoice.totalAmount,
          totalTax: invoice.totalTax,
          issuedAt: invoice.issuedAt,
          generatedAt: invoice.generatedAt,
          status: invoice.status,
        ),
      );

      // 3. Insert line items.
      for (final item in items) {
        await into(invoiceLineItems).insert(
          InvoiceLineItemsCompanion.insert(
            invoiceId: invoice.id,
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            ivaType: item.ivaType,
            productId: Value(item.productId),
          ),
        );
      }

      // 4. Insert tax breakdowns.
      for (final breakdown in breakdowns) {
        await into(invoiceTaxBreakdowns).insert(
          InvoiceTaxBreakdownsCompanion.insert(
            invoiceId: invoice.id,
            ivaType: breakdown.ivaType,
            tipoImpositivo: breakdown.tipoImpositivo,
            baseImponible: breakdown.baseImponible,
            cuotaIva: breakdown.cuotaIva,
          ),
        );
      }

      return nextNumber;
    });
  }

  /// Retrieves an invoice record by [id].
  Future<InvoiceRecord?> getInvoiceById(String id) {
    return (select(invoices)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Retrieves all line items for a given [invoiceId].
  Future<List<LineItemRecord>> getLineItemsByInvoiceId(String invoiceId) {
    return (select(invoiceLineItems)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Retrieves all tax breakdowns for a given [invoiceId].
  Future<List<TaxBreakdownRecord>> getTaxBreakdownsByInvoiceId(
    String invoiceId,
  ) {
    return (select(invoiceTaxBreakdowns)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Updates the status of an invoice by [id].
  Future<void> updateInvoiceStatus(String id, String newStatus) {
    return (update(invoices)..where((t) => t.id.equals(id)))
        .write(InvoicesCompanion(status: Value(newStatus)));
  }

  /// Fetch invoices with optional date range and status filters.
  Future<List<InvoiceRecord>> fetchInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus>? statuses,
  }) async {
    final query = select(invoices);

    if (startDate != null && endDate != null) {
      query.where(
        (invoice) => invoice.issuedAt.isBetween(
          Constant<DateTime>(startDate),
          Constant<DateTime>(endDate),
        ),
      );
    }

    if (statuses != null && statuses.isNotEmpty) {
      final statusNames = statuses.map((s) => s.name).toList();
      query.where((invoice) => invoice.status.isIn(statusNames));
    }

    query.orderBy([
      (tbl) => OrderingTerm(
        expression: tbl.issuedAt,
        mode: OrderingMode.desc,
      ),
    ]);

    return query.get();
  }

  // ---------------------------------------------------------------------------
  // Hash chain operations
  // ---------------------------------------------------------------------------

  /// Inserts a new hash record into the chain.
  Future<void> insertHash(InvoiceHashesCompanion record) {
    return into(invoiceHashes).insert(record);
  }

  /// Returns the last hash record for a given [prefix], or null if none.
  Future<InvoiceHashRecord?> getLastHashForSeries(String prefix) {
    return (select(invoiceHashes)
          ..where((t) => t.seriesPrefix.equals(prefix))
          ..orderBy([(t) => OrderingTerm.desc(t.sequenceNumber)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Returns all hash records for a [prefix], ordered by sequence number.
  Future<List<InvoiceHashRecord>> getFullChain(String prefix) {
    return (select(invoiceHashes)
          ..where((t) => t.seriesPrefix.equals(prefix))
          ..orderBy([(t) => OrderingTerm.asc(t.sequenceNumber)]))
        .get();
  }

  /// Returns the hash record for a specific invoice, or null.
  Future<InvoiceHashRecord?> getHashByInvoiceId(String invoiceId) {
    return (select(invoiceHashes)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .getSingleOrNull();
  }

  /// Returns all distinct series prefixes that have hash records.
  Future<List<String>> getAllHashSeriesPrefixes() async {
    final query = selectOnly(invoiceHashes, distinct: true)
      ..addColumns([invoiceHashes.seriesPrefix]);
    final rows = await query.get();
    return rows.map((row) => row.read(invoiceHashes.seriesPrefix)!).toList();
  }
}
