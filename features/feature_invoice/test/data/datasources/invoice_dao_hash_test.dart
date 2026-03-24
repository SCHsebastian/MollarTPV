import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InvoiceDatabase db;
  late InvoiceDao dao;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
  });

  tearDown(() => db.close());

  /// Helper: insert a minimal invoice record for FK satisfaction.
  Future<void> insertInvoice(String id, String prefix, int seqNum) async {
    await db.into(db.invoices).insert(
      InvoicesCompanion.insert(
        id: id,
        seriesPrefix: prefix,
        sequentialNumber: seqNum,
        invoiceType: 'f2',
        totalAmount: 25.0,
        totalTax: 4.34,
        issuedAt: DateTime(2027, 1, 15),
        generatedAt: DateTime(2027, 1, 15),
        status: 'issued',
      ),
    );
  }

  group('getLastHashForSeries', () {
    test('returns null when no hashes exist for series', () async {
      final result = await dao.getLastHashForSeries('A');
      expect(result, isNull);
    });

    test('returns the latest hash record for a given series', () async {
      await insertInvoice('inv-1', 'A', 1);
      await insertInvoice('inv-2', 'A', 2);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hash1',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'A',
        sequenceNumber: 2,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T20:00:00+01:00',
        previousHash: const Value('hash1'),
        currentHash: 'hash2',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getLastHashForSeries('A');
      expect(result, isNotNull);
      expect(result!.currentHash, 'hash2');
      expect(result.sequenceNumber, 2);
    });

    test('does not return hashes from other series', () async {
      await insertInvoice('inv-1', 'A', 1);
      await insertInvoice('inv-2', 'B', 1);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hashA',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'B',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hashB',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getLastHashForSeries('A');
      expect(result!.currentHash, 'hashA');
    });
  });

  group('getFullChain', () {
    test('returns empty list when no hashes exist', () async {
      final result = await dao.getFullChain('A');
      expect(result, isEmpty);
    });

    test('returns all hashes in sequence order', () async {
      await insertInvoice('inv-1', 'A', 1);
      await insertInvoice('inv-2', 'A', 2);
      await insertInvoice('inv-3', 'A', 3);

      // Insert out of order to verify sorting
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hash1',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-3',
        seriesPrefix: 'A',
        sequenceNumber: 3,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T21:00:00+01:00',
        previousHash: const Value('hash2'),
        currentHash: 'hash3',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'A',
        sequenceNumber: 2,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T20:00:00+01:00',
        previousHash: const Value('hash1'),
        currentHash: 'hash2',
        computedAt: DateTime(2027, 1, 15),
      ));

      final chain = await dao.getFullChain('A');
      expect(chain.length, 3);
      expect(chain[0].sequenceNumber, 1);
      expect(chain[1].sequenceNumber, 2);
      expect(chain[2].sequenceNumber, 3);
    });
  });

  group('getHashByInvoiceId', () {
    test('returns null when no hash exists', () async {
      final result = await dao.getHashByInvoiceId('nonexistent');
      expect(result, isNull);
    });

    test('returns hash record for existing invoice', () async {
      await insertInvoice('inv-1', 'A', 1);
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'hash1',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getHashByInvoiceId('inv-1');
      expect(result, isNotNull);
      expect(result!.currentHash, 'hash1');
      expect(result.nif, '12345678Z');
    });
  });

  group('getAllHashSeriesPrefixes', () {
    test('returns empty list when no hashes exist', () async {
      final result = await dao.getAllHashSeriesPrefixes();
      expect(result, isEmpty);
    });

    test('returns distinct prefixes', () async {
      await insertInvoice('inv-1', 'A', 1);
      await insertInvoice('inv-2', 'A', 2);
      await insertInvoice('inv-3', 'B', 1);

      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'h1',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-2',
        seriesPrefix: 'A',
        sequenceNumber: 2,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T20:00:00+01:00',
        previousHash: const Value('h1'),
        currentHash: 'h2',
        computedAt: DateTime(2027, 1, 15),
      ));
      await dao.insertHash(InvoiceHashesCompanion.insert(
        invoiceId: 'inv-3',
        seriesPrefix: 'B',
        sequenceNumber: 1,
        nif: '12345678Z',
        generatedAtIso: '2027-01-15T19:20:30+01:00',
        currentHash: 'h3',
        computedAt: DateTime(2027, 1, 15),
      ));

      final result = await dao.getAllHashSeriesPrefixes();
      expect(result.length, 2);
      expect(result, containsAll(['A', 'B']));
    });
  });
}
