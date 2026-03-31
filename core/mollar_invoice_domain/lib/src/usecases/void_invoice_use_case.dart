import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/events/invoice_voided.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';

enum VoidInvoiceValidationError {
  onlyPaidCanBeVoided,
  businessConfigRequired,
  clockAppearsBehind,
}

/// Voids (annuls) an invoice after applying domain validations:
/// - Invoice must be in [InvoiceStatus.paid] state.
/// - Business configuration must be present (NIF required for hash).
/// - Device clock must not be behind the last recorded timestamp.
///
/// On success, delegates to [InvoiceRepository.voidInvoice] which inserts
/// the Registro de Anulación into the hash chain and updates the status.
class VoidInvoiceUseCase extends UseCase<VoidResult, String> {
  VoidInvoiceUseCase({
    required InvoiceRepository invoiceRepository,
    required BusinessConfigRepository businessConfigRepository,
    required EventBus eventBus,
  })  : _invoiceRepository = invoiceRepository,
        _configRepository = businessConfigRepository,
        _eventBus = eventBus;

  final InvoiceRepository _invoiceRepository;
  final BusinessConfigRepository _configRepository;
  final EventBus _eventBus;

  static String _formatGeneratedAt(DateTime dateTime) {
    final local = dateTime.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final iso = local.toIso8601String().split('.').first;
    return '$iso$sign$hours:$minutes';
  }

  @override
  Future<Either<Failure, VoidResult>> execute(String invoiceId) async {
    // 1. Fetch invoice
    final invoiceResult = await _invoiceRepository.getInvoiceById(invoiceId);
    return invoiceResult.fold(
      Left.new,
      (invoice) async {
        // 2. Validate status
        if (!invoice.canBeVoided) {
          return Left(
            ValidationFailure(VoidInvoiceValidationError.onlyPaidCanBeVoided),
          );
        }

        // 3. Get business config
        final configResult = await _configRepository.getConfig();
        return configResult.fold(
          Left.new,
          (config) async {
            if (config == null) {
              return const Left(
                ValidationFailure(
                  VoidInvoiceValidationError.businessConfigRequired,
                ),
              );
            }

            // 4. Clock guard
            final tsResult = await _invoiceRepository.getLastInvoiceTimestamp(
              invoice.seriesPrefix,
            );
            return tsResult.fold(
              Left.new,
              (lastTs) async {
                if (lastTs != null && DateTime.now().isBefore(lastTs)) {
                  return const Left(
                    ValidationFailure(
                      VoidInvoiceValidationError.clockAppearsBehind,
                    ),
                  );
                }

                // 5. Delegate to repository
                final result = await _invoiceRepository.voidInvoice(
                  invoiceId: invoiceId,
                  nif: config.nif.value,
                  generatedAt: _formatGeneratedAt(DateTime.now()),
                );
                await result.fold(
                  (_) async {},
                  (voidResult) async => _eventBus.publish(
                    InvoiceVoided(
                      invoiceId: voidResult.voidedInvoice.id,
                      anulacionHash: voidResult.anulacionHash,
                    ),
                  ),
                );
                return result;
              },
            );
          },
        );
      },
    );
  }
}
