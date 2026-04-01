import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';

/// A record containing all data needed to verify a hash chain link.
class HashChainLink {
  const HashChainLink({
    required this.invoiceId,
    required this.seriesPrefix,
    required this.sequenceNumber,
    required this.nif,
    required this.issuedAt,
    required this.invoiceType,
    required this.totalTax,
    required this.totalAmount,
    required this.generatedAt,
    required this.storedHash,
    required this.recordType,
    this.storedPreviousHash,
  });

  final String invoiceId;
  final InvoiceSeries seriesPrefix;
  final int sequenceNumber;
  final String nif;
  final DateTime issuedAt;
  final InvoiceType invoiceType;
  final Money totalTax;
  final Money totalAmount;
  final String generatedAt;
  final String storedHash;

  /// Record type: [HashRecordType.alta] for issued, [HashRecordType.anulacion] for voided.
  final HashRecordType recordType;

  final String? storedPreviousHash;
}

/// Domain contract for hash chain verification data access.
abstract class InvoiceHashRepository {
  /// Returns the full chain for a series with all data needed
  /// for recomputation.
  Future<Either<Failure, List<HashChainLink>>> getChainForVerification(
    InvoiceSeries seriesPrefix,
  );

  /// Returns all unique series prefixes that have hash chains.
  Future<Either<Failure, List<InvoiceSeries>>> getAllSeriesPrefixes();
}
