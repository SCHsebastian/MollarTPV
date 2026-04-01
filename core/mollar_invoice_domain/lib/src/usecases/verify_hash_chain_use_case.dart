import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_hash_repository.dart';
import 'package:mollar_invoice_domain/src/services/invoice_hash_service.dart';

/// Result of verifying a hash chain for a single series.
class ChainVerificationResult {
  const ChainVerificationResult({
    required this.seriesPrefix,
    required this.totalLinks,
    required this.brokenLinks,
  });

  final InvoiceSeries seriesPrefix;
  final int totalLinks;
  final List<BrokenLink> brokenLinks;

  bool get isValid => brokenLinks.isEmpty;
}

/// Describes a single broken link in the hash chain.
class BrokenLink {
  const BrokenLink({
    required this.invoiceId,
    required this.sequenceNumber,
    required this.reason,
  });

  final String invoiceId;
  final int sequenceNumber;
  final String reason;
}

/// Walks the hash chain for a series, recomputes each hash,
/// and confirms integrity.
class VerifyHashChainUseCase {
  const VerifyHashChainUseCase({
    required InvoiceHashRepository hashRepository,
    required InvoiceHashService hashService,
  })  : _hashRepository = hashRepository,
        _hashService = hashService;

  final InvoiceHashRepository _hashRepository;
  final InvoiceHashService _hashService;

  /// Verifies the hash chain for a single [seriesPrefix].
  Future<Either<Failure, ChainVerificationResult>> verify(
    InvoiceSeries seriesPrefix,
  ) async {
    final chainResult =
        await _hashRepository.getChainForVerification(seriesPrefix);

    return chainResult.fold(
      Left.new,
      (chain) {
        final brokenLinks = <BrokenLink>[];
        String? expectedPreviousHash;
        int? previousSeqNumber;

        for (final link in chain) {
          // 1. Check sequence number continuity (detect gaps).
          final expectedSeq = (previousSeqNumber ?? 0) + 1;
          if (link.sequenceNumber != expectedSeq) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Sequence gap: expected $expectedSeq, '
                  'found ${link.sequenceNumber}',
            ));
          }

          // 2. Check previousHash continuity.
          if (link.storedPreviousHash != expectedPreviousHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Previous hash mismatch: '
                  'stored="${link.storedPreviousHash}", '
                  'expected="$expectedPreviousHash"',
            ));
          }

          // 3. Recompute hash and compare (formula depends on record type).
          final recomputed = switch (link.recordType) {
            HashRecordType.anulacion => _hashService.computeAnulacionHash(
                nif: link.nif,
                seriesPrefix: link.seriesPrefix,
                issuedAt: link.issuedAt,
                previousHash: link.storedPreviousHash ?? '',
                generatedAt: link.generatedAt,
              ),
            HashRecordType.alta => _hashService.computeAltaHash(
                nif: link.nif,
                seriesPrefix: link.seriesPrefix,
                issuedAt: link.issuedAt,
                invoiceType: link.invoiceType,
                totalTax: link.totalTax,
                totalAmount: link.totalAmount,
                previousHash: link.storedPreviousHash ?? '',
                generatedAt: link.generatedAt,
              ),
          };

          if (recomputed.value != link.storedHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Hash mismatch: stored="${link.storedHash}", '
                  'recomputed="${recomputed.value}"',
            ));
          }

          expectedPreviousHash = link.storedHash;
          previousSeqNumber = link.sequenceNumber;
        }

        return Right(ChainVerificationResult(
          seriesPrefix: seriesPrefix,
          totalLinks: chain.length,
          brokenLinks: brokenLinks,
        ));
      },
    );
  }

  /// Verifies all hash chains across all series.
  Future<Either<Failure, List<ChainVerificationResult>>> verifyAll() async {
    final prefixesResult = await _hashRepository.getAllSeriesPrefixes();

    return prefixesResult.fold(
      Left.new,
      (prefixes) async {
        final results = <ChainVerificationResult>[];
        for (final prefix in prefixes) {
          final result = await verify(prefix);
          final verification = result.fold(
            (failure) => ChainVerificationResult(
              seriesPrefix: prefix,
              totalLinks: 0,
              brokenLinks: [
                BrokenLink(
                  invoiceId: '',
                  sequenceNumber: 0,
                  reason: 'Failed to load chain: ${failure.message}',
                ),
              ],
            ),
            (v) => v,
          );
          results.add(verification);
        }
        return Right(results);
      },
    );
  }
}
