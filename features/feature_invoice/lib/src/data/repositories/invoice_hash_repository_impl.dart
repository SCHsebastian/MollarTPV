import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Concrete implementation of [InvoiceHashRepository] backed by Drift.
class InvoiceHashRepositoryImpl implements InvoiceHashRepository {
  const InvoiceHashRepositoryImpl({required InvoiceDao invoiceDao})
      : _dao = invoiceDao;

  final InvoiceDao _dao;

  @override
  Future<Either<Failure, List<HashChainLink>>> getChainForVerification(
    InvoiceSeries seriesPrefix,
  ) async {
    try {
      final hashRecords = await _dao.getFullChain(seriesPrefix.value);
      final links = <HashChainLink>[];

      for (final hash in hashRecords) {
        final invoice = await _dao.getInvoiceById(hash.invoiceId);
        if (invoice == null) {
          return Left(CacheFailure(
            'Invoice ${hash.invoiceId} referenced by hash chain '
            'but not found',
          ));
        }

        links.add(HashChainLink(
          invoiceId: hash.invoiceId,
          seriesPrefix: InvoiceSeries.fromTrusted(hash.seriesPrefix),
          sequenceNumber: hash.sequenceNumber,
          nif: hash.nif,
          issuedAt: invoice.issuedAt.toLocal(),
          invoiceType: InvoiceType.values.byName(invoice.invoiceType),
          totalTax: Money.fromTrusted(invoice.totalTax),
          totalAmount: Money.fromTrusted(invoice.totalAmount),
          generatedAt: hash.generatedAtIso,
          storedHash: hash.currentHash,
          recordType: HashRecordType.fromString(hash.recordType),
          storedPreviousHash: hash.previousHash,
        ));
      }

      return Right(links);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to load chain: $e'));
    }
  }

  @override
  Future<Either<Failure, List<InvoiceSeries>>> getAllSeriesPrefixes() async {
    try {
      final prefixes = await _dao.getAllHashSeriesPrefixes();
      return Right(
        prefixes.map(InvoiceSeries.fromTrusted).toList(),
      );
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to load series prefixes: $e'));
    }
  }
}
