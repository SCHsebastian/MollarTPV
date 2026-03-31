import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/events/rectificativa_issued.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';

enum IssueRectificativaValidationError {
  onlyPaidCanBeRectified,
  substitutionMustHavePositiveTotal,
  r5ExceedsLimit,
  r1RequiresClient,
  businessConfigRequired,
  clockAppearsBehind,
}

/// Issues a rectificativa invoice after applying domain validations:
/// - Original invoice must be in [InvoiceStatus.paid] state.
/// - Rectificativa type is auto-detected: F2 → R5, F1 → R1.
/// - Series prefix is derived: "R" + original prefix (e.g. "A" → "RA").
/// - R5 + sustitución cannot exceed €3,000.
/// - R1 requires a clientId.
/// - Sustitución requires a positive total amount.
/// - Business configuration must be present (NIF required for hash).
/// - Device clock must not be behind the last recorded timestamp.
class IssueRectificativaUseCase
    extends UseCase<RectificativaResult, IssueRectificativaParams> {
  IssueRectificativaUseCase({
    required InvoiceRepository invoiceRepository,
    required BusinessConfigRepository businessConfigRepository,
    required EventBus eventBus,
    TaxBreakdownCalculator calculator = const TaxBreakdownCalculator(),
  })  : _invoiceRepository = invoiceRepository,
        _configRepository = businessConfigRepository,
        _eventBus = eventBus,
        _calculator = calculator;

  final InvoiceRepository _invoiceRepository;
  final BusinessConfigRepository _configRepository;
  final EventBus _eventBus;
  final TaxBreakdownCalculator _calculator;

  static final Money _f2MaxAmount = Money.fromTrusted(3000);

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
  Future<Either<Failure, RectificativaResult>> execute(
    IssueRectificativaParams params,
  ) async {
    // 1. Fetch original invoice
    final originalResult =
        await _invoiceRepository.getInvoiceById(params.originalInvoiceId);
    return originalResult.fold(
      Left.new,
      (original) async {
        // 2. Validate status = paid
        if (!original.canBeRectified) {
          return Left(
            ValidationFailure(
              IssueRectificativaValidationError.onlyPaidCanBeRectified,
            ),
          );
        }

        // 3. Determine rectificativa type from original invoice
        final rectType = original.rectificativaType;

        // 4. Derive series prefix: "R" + original prefix
        final seriesPrefix = InvoiceSeries.fromTrusted(
          'R${original.seriesPrefix.value}',
        );

        // 5. Compute tax breakdown
        final taxResult = _calculator.calculate(params.lineItems);

        // 6. Validate correction method rules
        if (params.correctionMethod == CorrectionMethod.sustitution &&
            taxResult.totalAmount <= Money.zero) {
          return const Left(
            ValidationFailure(
              IssueRectificativaValidationError.substitutionMustHavePositiveTotal,
            ),
          );
        }

        // 7. R5 + sustitución + total > 3000€ → return specific failure
        if (rectType == InvoiceType.r5 &&
            params.correctionMethod == CorrectionMethod.sustitution &&
            taxResult.totalAmount > _f2MaxAmount) {
          return const Left(
            ValidationFailure(IssueRectificativaValidationError.r5ExceedsLimit),
          );
        }

        // 8. R1 requires clientId
        if (rectType == InvoiceType.r1 && params.clientId == null) {
          return const Left(
            ValidationFailure(IssueRectificativaValidationError.r1RequiresClient),
          );
        }

        // 9. Get business config
        final configResult = await _configRepository.getConfig();
        return configResult.fold(
          Left.new,
          (config) async {
            if (config == null) {
              return const Left(
                ValidationFailure(
                  IssueRectificativaValidationError.businessConfigRequired,
                ),
              );
            }

            // 10. Clock guard
            final tsResult =
                await _invoiceRepository.getLastInvoiceTimestamp(
              seriesPrefix,
            );
            return tsResult.fold(
              Left.new,
              (lastTs) async {
                if (lastTs != null && DateTime.now().isBefore(lastTs)) {
                  return const Left(
                    ValidationFailure(
                      IssueRectificativaValidationError.clockAppearsBehind,
                    ),
                  );
                }

                // 11. Delegate to repository
                final result = await _invoiceRepository.issueRectificativa(
                  originalInvoiceId: params.originalInvoiceId,
                  correctionMethod: params.correctionMethod,
                  rectificativaType: rectType,
                  lineItems: params.lineItems,
                  payments: params.payments,
                  seriesPrefix: seriesPrefix,
                  taxBreakdowns: taxResult.breakdowns,
                  totalAmount: taxResult.totalAmount,
                  totalTax: taxResult.totalTax,
                  nif: config.nif.value,
                  generatedAt: _formatGeneratedAt(DateTime.now()),
                  clientId: params.clientId,
                );
                await result.fold(
                  (_) async {},
                  (rectResult) async => _eventBus.publish(
                    RectificativaIssued(
                      rectificativaId: rectResult.rectificativa.id,
                      originalInvoiceId: rectResult.originalInvoice.id,
                      correctionMethod: params.correctionMethod.name,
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

/// Parameters for issuing a rectificativa invoice.
class IssueRectificativaParams {
  const IssueRectificativaParams({
    required this.originalInvoiceId,
    required this.correctionMethod,
    required this.lineItems,
    required this.payments,
    this.clientId,
  });

  final String originalInvoiceId;
  final CorrectionMethod correctionMethod;
  final List<InvoiceLineItem> lineItems;
  final List<PaymentEntry> payments;
  final String? clientId;
}
