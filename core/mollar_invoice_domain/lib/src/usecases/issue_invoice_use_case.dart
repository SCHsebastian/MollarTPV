import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/events/invoice_issued.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';
import 'package:mollar_invoice_domain/src/services/verifactu_timestamp.dart';

enum IssueInvoiceValidationError {
  f2ExceedsLimit,
  f1RequiresClient,
  businessConfigRequired,
  clockAppearsBehind,
}

/// Issues (creates) a new Verifactu-compliant invoice.
///
/// Validates domain rules:
/// - F2 invoices cannot exceed 3,000€.
/// - F1 invoices require a clientId.
/// - BusinessConfig must be configured (provides seriesPrefix).
///
/// Computes the tax breakdown before delegating to the repository.
class IssueInvoiceUseCase extends UseCase<Invoice, IssueInvoiceParams> {
  IssueInvoiceUseCase({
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

  @override
  Future<Either<Failure, Invoice>> execute(IssueInvoiceParams params) async {
    // Compute tax breakdown first (needed for total validation).
    final taxResult = _calculator.calculate(params.lineItems);

    // Domain rule: F2 cannot exceed 3,000€.
    if (params.invoiceType == InvoiceType.f2 &&
        taxResult.totalAmount > _f2MaxAmount) {
      return const Left(
        ValidationFailure(IssueInvoiceValidationError.f2ExceedsLimit),
      );
    }

    // Domain rule: F1 requires client.
    if (params.invoiceType == InvoiceType.f1 && params.clientId == null) {
      return const Left(
        ValidationFailure(IssueInvoiceValidationError.f1RequiresClient),
      );
    }

    // Read business config for series prefix.
    final configResult = await _configRepository.getConfig();
    return configResult.fold(
      Left.new,
      (config) async {
        if (config == null) {
          return const Left(
            ValidationFailure(
              IssueInvoiceValidationError.businessConfigRequired,
            ),
          );
        }

        final series = InvoiceSeries.fromTrusted(
          config.invoiceSeriesPrefix,
        );

        // Clock manipulation guard: reject if now < last invoice time.
        final timestampResult =
            await _invoiceRepository.getLastInvoiceTimestamp(
          series,
        );

        return timestampResult.fold(
          Left.new,
          (lastTimestamp) async {
            if (lastTimestamp != null &&
                DateTime.now().isBefore(lastTimestamp)) {
              return const Left(
                ValidationFailure(
                  IssueInvoiceValidationError.clockAppearsBehind,
                ),
              );
            }

            final result = await _invoiceRepository.issueInvoice(
              lineItems: params.lineItems,
              invoiceType: params.invoiceType,
              clientId: params.clientId,
              seriesPrefix: series,
              taxBreakdowns: taxResult.breakdowns,
              totalAmount: taxResult.totalAmount,
              totalTax: taxResult.totalTax,
              nif: config.nif.value,
              generatedAt: VerifactuTimestamp.format(DateTime.now()),
              payments: params.payments,
            );
            await result.fold(
              (_) async {},
              (invoice) async => _eventBus.publish(
                InvoiceIssued(
                  invoiceId: invoice.id,
                  seriesPrefix: invoice.seriesPrefix.value,
                  invoiceType: invoice.invoiceType.name,
                  totalAmount: invoice.totalAmount.value,
                  clientId: invoice.clientId,
                ),
              ),
            );
            return result;
          },
        );
      },
    );
  }
}

/// Parameters for issuing a new invoice.
class IssueInvoiceParams {
  const IssueInvoiceParams({
    required this.lineItems,
    required this.invoiceType,
    this.clientId,
    this.payments = const [],
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final String? clientId;
  final List<PaymentEntry> payments;
}
