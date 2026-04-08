import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_hash_repository.dart';
import 'package:mollar_invoice_domain/src/usecases/verify_hash_chain_use_case.dart';

/// Verifies all hash chains across every invoice series.
///
/// Composes [VerifyHashChainUseCase] for each series prefix found
/// in the repository. Individual series failures are reported as
/// broken chains rather than propagated as [Failure].
class VerifyAllHashChainsUseCase
    extends UseCase<List<ChainVerificationResult>, NoParams> {
  VerifyAllHashChainsUseCase({
    required InvoiceHashRepository hashRepository,
    required VerifyHashChainUseCase verifyHashChain,
  })  : _hashRepository = hashRepository,
        _verifyHashChain = verifyHashChain;

  final InvoiceHashRepository _hashRepository;
  final VerifyHashChainUseCase _verifyHashChain;

  @override
  Future<Either<Failure, List<ChainVerificationResult>>> execute(
    NoParams params,
  ) async {
    final prefixesResult = await _hashRepository.getAllSeriesPrefixes();

    return prefixesResult.fold(
      Left.new,
      (prefixes) async {
        final results = <ChainVerificationResult>[];
        for (final prefix in prefixes) {
          final result = await _verifyHashChain(prefix);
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
