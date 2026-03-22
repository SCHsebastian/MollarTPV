import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_invoice/data/tables/invoice_tables.dart';

part 'invoice_dao.g.dart';

/// Data Access Object for invoice persistence operations.
///
/// Encapsulates all drift queries for invoices and line items.
/// The repository depends on this DAO, keeping SQL concerns isolated.
@DriftAccessor(tables: [Invoices, InvoiceLineItems])
class InvoiceDao extends DatabaseAccessor<AppDatabase>
    with _$InvoiceDaoMixin {
  InvoiceDao(super.attachedDatabase);

  /// Inserts an invoice record and its line items in a single transaction.
  Future<void> insertInvoiceWithItems({
    required InvoiceRecord invoice,
    required List<LineItemRecord> items,
  }) {
    return transaction(() async {
      await into(invoices).insert(
        InvoicesCompanion.insert(
          id: invoice.id,
          issuedAt: invoice.issuedAt,
          status: invoice.status,
        ),
      );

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
}
