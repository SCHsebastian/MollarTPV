import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/repositories/invoice_hash_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  late InvoiceDatabase db;
  late InvoiceDao dao;
  late InvoiceHashRepositoryImpl repository;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
    repository = InvoiceHashRepositoryImpl(invoiceDao: dao);
  });

  tearDown(() async {
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // getAllSeriesPrefixes
  // ---------------------------------------------------------------------------
  group('getAllSeriesPrefixes', () {
    test('returns Right([]) on empty database', () async {
      final result = await repository.getAllSeriesPrefixes();
      result.fold(
        (f) => fail('Expected Right but got Left: $f'),
        (series) => expect(series, isEmpty),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // getChainForVerification
  // ---------------------------------------------------------------------------
  group('getChainForVerification', () {
    test('returns Right([]) when no hashes exist for series', () async {
      final result = await repository.getChainForVerification(
        InvoiceSeries.fromTrusted('A'),
      );
      result.fold(
        (f) => fail('Expected Right but got Left: $f'),
        (links) => expect(links, isEmpty),
      );
    });
  });
}
