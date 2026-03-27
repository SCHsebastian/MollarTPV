import 'package:drift/drift.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart'
    show InvoiceStatus;

/// Callback that computes a hash given the sequential number and
/// the previous hash in the chain (null for the first invoice).
typedef HashComputer = String Function(
  int sequentialNumber,
  String? previousHash,
);

/// Ancillary data needed to persist a hash record alongside the
/// computed hash value.
class HashInsertData {
  const HashInsertData({
    required this.nif,
    required this.generatedAtIso,
  });

  final String nif;
  final String generatedAtIso;
}

/// Data Access Object for invoice persistence operations.
class InvoiceDao {
  InvoiceDao(this._db);

  final GeneratedDatabase _db;

  late final $InvoicesTable invoices = $InvoicesTable(_db);
  late final $InvoiceLineItemsTable invoiceLineItems =
      $InvoiceLineItemsTable(_db);
  late final $InvoiceTaxBreakdownsTable invoiceTaxBreakdowns =
      $InvoiceTaxBreakdownsTable(_db);
  late final $InvoiceCountersTable invoiceCounters =
      $InvoiceCountersTable(_db);
  late final $InvoiceHashesTable invoiceHashes = $InvoiceHashesTable(_db);
  late final $InvoicePaymentsTable invoicePayments =
      $InvoicePaymentsTable(_db);
  late final $PendingSubmissionsTable pendingSubmissions =
      $PendingSubmissionsTable(_db);

  /// Inserts an invoice, its line items, tax breakdowns, and increments
  /// the series counter — all in a single atomic transaction.
  ///
  /// When [computeHash] and [hashData] are provided, the hash chain
  /// record is also inserted in the same transaction, guaranteeing
  /// atomicity between the invoice and its hash.
  ///
  /// Returns a record with the assigned sequential number and optional
  /// hash chain data.
  Future<({int sequentialNumber, String? currentHash, String? previousHash})>
      insertInvoiceWithDetails({
    required InvoiceRecord invoice,
    required List<LineItemRecord> items,
    required List<TaxBreakdownRecord> breakdowns,
    List<PaymentRecord> payments = const [],
    HashComputer? computeHash,
    HashInsertData? hashData,
  }) {
    return _db.transaction(() async {
      // 1. Get next sequential number atomically.
      final counter = await (_db.select(invoiceCounters)
            ..where((t) => t.seriesPrefix.equals(invoice.seriesPrefix)))
          .getSingleOrNull();

      final nextNumber = (counter?.lastNumber ?? 0) + 1;

      if (counter == null) {
        await _db.into(invoiceCounters).insert(
          InvoiceCountersCompanion.insert(
            seriesPrefix: invoice.seriesPrefix,
            lastNumber: nextNumber,
          ),
        );
      } else {
        await (_db.update(invoiceCounters)
              ..where(
                (t) => t.seriesPrefix.equals(invoice.seriesPrefix),
              ))
            .write(InvoiceCountersCompanion(
          lastNumber: Value(nextNumber),
        ));
      }

      // 2. Compute hash inside transaction (if requested).
      String? currentHash;
      String? previousHash;

      if (computeHash != null && hashData != null) {
        final lastHash = await (_db.select(invoiceHashes)
              ..where(
                (t) => t.seriesPrefix.equals(invoice.seriesPrefix),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.sequenceNumber),
              ])
              ..limit(1))
            .getSingleOrNull();

        previousHash = lastHash?.currentHash;
        currentHash = computeHash(nextNumber, previousHash);
      }

      // 3. Insert the invoice with the sequential number.
      await _db.into(invoices).insert(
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
          rectifiedInvoiceId: Value(invoice.rectifiedInvoiceId),
          correctionMethod: Value(invoice.correctionMethod),
        ),
      );

      // 4. Insert line items.
      for (final item in items) {
        await _db.into(invoiceLineItems).insert(
          InvoiceLineItemsCompanion.insert(
            invoiceId: invoice.id,
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            ivaType: item.ivaType,
            productId: Value(item.productId),
            parentLineIndex: Value(item.parentLineIndex),
          ),
        );
      }

      // 5. Insert tax breakdowns.
      for (final breakdown in breakdowns) {
        await _db.into(invoiceTaxBreakdowns).insert(
          InvoiceTaxBreakdownsCompanion.insert(
            invoiceId: invoice.id,
            ivaType: breakdown.ivaType,
            tipoImpositivo: breakdown.tipoImpositivo,
            baseImponible: breakdown.baseImponible,
            cuotaIva: breakdown.cuotaIva,
          ),
        );
      }

      // 6. Insert payment records.
      for (final payment in payments) {
        await _db.into(invoicePayments).insert(
          InvoicePaymentsCompanion.insert(
            invoiceId: invoice.id,
            method: payment.method,
            amount: payment.amount,
          ),
        );
      }

      // 7. Insert hash record (if computed).
      if (currentHash != null && hashData != null) {
        await _db.into(invoiceHashes).insert(
          InvoiceHashesCompanion.insert(
            invoiceId: invoice.id,
            seriesPrefix: invoice.seriesPrefix,
            sequenceNumber: nextNumber,
            nif: hashData.nif,
            generatedAtIso: hashData.generatedAtIso,
            previousHash: Value(previousHash),
            currentHash: currentHash,
            computedAt: DateTime.now(),
            recordType: const Value('alta'),
          ),
        );
      }

      return (
        sequentialNumber: nextNumber,
        currentHash: currentHash,
        previousHash: previousHash,
      );
    });
  }

  /// Retrieves an invoice record by [id].
  Future<InvoiceRecord?> getInvoiceById(String id) {
    return (_db.select(invoices)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Retrieves all line items for a given [invoiceId].
  Future<List<LineItemRecord>> getLineItemsByInvoiceId(String invoiceId) {
    return (_db.select(invoiceLineItems)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Retrieves all tax breakdowns for a given [invoiceId].
  Future<List<TaxBreakdownRecord>> getTaxBreakdownsByInvoiceId(
    String invoiceId,
  ) {
    return (_db.select(invoiceTaxBreakdowns)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Updates the status of an invoice by [id].
  Future<void> updateInvoiceStatus(String id, String newStatus) {
    return (_db.update(invoices)..where((t) => t.id.equals(id)))
        .write(InvoicesCompanion(status: Value(newStatus)));
  }

  /// Fetch invoices with optional date range and status filters.
  Future<List<InvoiceRecord>> fetchInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus>? statuses,
  }) async {
    final query = _db.select(invoices);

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
    return _db.into(invoiceHashes).insert(record);
  }

  /// Returns the last hash record for a given [prefix], or null if none.
  Future<InvoiceHashRecord?> getLastHashForSeries(String prefix) {
    return (_db.select(invoiceHashes)
          ..where((t) => t.seriesPrefix.equals(prefix))
          ..orderBy([(t) => OrderingTerm.desc(t.sequenceNumber)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Returns all hash records for a [prefix], ordered by sequence number.
  Future<List<InvoiceHashRecord>> getFullChain(String prefix) {
    return (_db.select(invoiceHashes)
          ..where((t) => t.seriesPrefix.equals(prefix))
          ..orderBy([(t) => OrderingTerm.asc(t.sequenceNumber)]))
        .get();
  }

  /// Returns the most recent hash record for a specific invoice, or null.
  ///
  /// An invoice can have more than one hash record after voiding (an `alta`
  /// record and an `anulacion` record both share the same [invoiceId]).
  /// We return the one with the highest sequence number so callers always
  /// see the current state of the chain for that invoice.
  Future<InvoiceHashRecord?> getHashByInvoiceId(String invoiceId) {
    return (_db.select(invoiceHashes)
          ..where((t) => t.invoiceId.equals(invoiceId))
          ..orderBy([(t) => OrderingTerm.desc(t.sequenceNumber)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Returns all distinct series prefixes that have hash records.
  Future<List<String>> getAllHashSeriesPrefixes() async {
    final query = _db.selectOnly(invoiceHashes, distinct: true)
      ..addColumns([invoiceHashes.seriesPrefix]);
    final rows = await query.get();
    return rows.map((row) => row.read(invoiceHashes.seriesPrefix)!).toList();
  }

  /// Retrieves all payment records for a given [invoiceId].
  Future<List<PaymentRecord>> getPaymentsByInvoiceId(String invoiceId) {
    return (_db.select(invoicePayments)
          ..where((t) => t.invoiceId.equals(invoiceId)))
        .get();
  }

  /// Finds the rectificativa that corrects a given [invoiceId], if any.
  Future<InvoiceRecord?> getRectificativaForInvoice(String invoiceId) {
    return (_db.select(invoices)
          ..where((t) => t.rectifiedInvoiceId.equals(invoiceId)))
        .getSingleOrNull();
  }

  // ---------------------------------------------------------------------------
  // Pending submissions (AEAT queue) operations
  // ---------------------------------------------------------------------------

  /// Inserts a new pending submission into the queue.
  Future<void> insertPendingSubmission(PendingSubmissionRecord record) {
    return _db.into(pendingSubmissions).insert(
      PendingSubmissionsCompanion.insert(
        id: record.id,
        invoiceId: record.invoiceId,
        xmlContent: record.xmlContent,
        createdAt: record.createdAt,
      ),
    );
  }

  /// Returns the next pending submission in chronological order.
  Future<PendingSubmissionRecord?> getNextPendingSubmission() {
    return (_db.select(pendingSubmissions)
          ..where((t) => t.status.equals('pending'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Returns all submissions with the given [statuses].
  Future<List<PendingSubmissionRecord>> getSubmissionsByStatus(
    List<String> statuses,
  ) {
    return (_db.select(pendingSubmissions)
          ..where((t) => t.status.isIn(statuses))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Updates a submission's status and optionally its error/response fields.
  Future<void> updateSubmissionStatus(
    String id, {
    required String status,
    String? aeatCsv,
    String? errorCode,
  }) {
    return (_db.update(pendingSubmissions)..where((t) => t.id.equals(id)))
        .write(
      PendingSubmissionsCompanion(
        status: Value(status),
        lastAttemptAt: Value(DateTime.now()),
        aeatCsv: Value(aeatCsv),
        errorCode: Value(errorCode),
      ),
    );
  }

  /// Increments the attempt counter and updates status.
  Future<void> incrementSubmissionAttempt(
    String id, {
    required String status,
  }) {
    return _db.transaction(() async {
      final current = await (_db.select(pendingSubmissions)
            ..where((t) => t.id.equals(id)))
          .getSingle();
      await (_db.update(pendingSubmissions)..where((t) => t.id.equals(id)))
          .write(
        PendingSubmissionsCompanion(
          status: Value(status),
          attempts: Value(current.attempts + 1),
          lastAttemptAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Returns the count of pending submissions.
  Future<int> getPendingSubmissionCount() async {
    final count = countAll();
    final query = _db.selectOnly(pendingSubmissions)
      ..where(pendingSubmissions.status.equals('pending'))
      ..addColumns([count]);
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Returns submission counts grouped by status.
  Future<Map<String, int>> getSubmissionCountsByStatus() async {
    final count = countAll();
    final query = _db.selectOnly(pendingSubmissions)
      ..addColumns([pendingSubmissions.status, count])
      ..groupBy([pendingSubmissions.status]);
    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(pendingSubmissions.status)!: row.read(count) ?? 0,
    };
  }

  /// Inserts an anulacion hash record and updates invoice status atomically.
  Future<({String currentHash, String? previousHash})> insertAnulacionRecord({
    required String invoiceId,
    required String seriesPrefix,
    required String nif,
    required String generatedAtIso,
    required String Function(String? previousHash) computeHash,
  }) {
    return _db.transaction(() async {
      final lastHash = await getLastHashForSeries(seriesPrefix);
      final nextSeq = (lastHash?.sequenceNumber ?? 0) + 1;
      final previousHash = lastHash?.currentHash;

      final currentHash = computeHash(previousHash);

      await _db.into(invoiceHashes).insert(
        InvoiceHashesCompanion.insert(
          invoiceId: invoiceId,
          seriesPrefix: seriesPrefix,
          sequenceNumber: nextSeq,
          nif: nif,
          generatedAtIso: generatedAtIso,
          previousHash: Value(previousHash),
          currentHash: currentHash,
          computedAt: DateTime.now(),
          recordType: const Value('anulacion'),
        ),
      );

      await updateInvoiceStatus(invoiceId, 'annulled');

      return (currentHash: currentHash, previousHash: previousHash);
    });
  }
}
