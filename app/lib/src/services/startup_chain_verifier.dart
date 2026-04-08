import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Runs hash chain verification on app startup.
///
/// Non-blocking — returns broken chain results (if any).
/// If verification fails to run, returns an empty list
/// to avoid blocking the user.
class StartupChainVerifier {
  const StartupChainVerifier({
    required VerifyAllHashChainsUseCase verifyAllHashChains,
  }) : _verifyAllHashChains = verifyAllHashChains;

  final VerifyAllHashChainsUseCase _verifyAllHashChains;

  /// Runs verification and returns only broken chains.
  Future<List<ChainVerificationResult>> verify() async {
    final result = await _verifyAllHashChains(const NoParams());
    return result.fold(
      (_) => [],
      (results) => results.where((r) => !r.isValid).toList(),
    );
  }
}
