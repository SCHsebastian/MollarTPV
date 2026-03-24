import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_repository.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';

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
    TaxBreakdownCalculator calculator = const TaxBreakdownCalculator(),
  })  : _invoiceRepository = invoiceRepository,
        _configRepository = businessConfigRepository,
        _calculator = calculator;

  final InvoiceRepository _invoiceRepository;
  final BusinessConfigRepository _configRepository;
  final TaxBreakdownCalculator _calculator;

  static const double _f2MaxAmount = 3000;

  @override
  Future<Either<Failure, Invoice>> call(IssueInvoiceParams params) async {
    // Compute tax breakdown first (needed for total validation).
    final taxResult = _calculator.calculate(params.lineItems);

    // Domain rule: F2 cannot exceed 3,000€.
    if (params.invoiceType == InvoiceType.f2 &&
        taxResult.totalAmount > _f2MaxAmount) {
      return const Left(ValidationFailure(
        'F2 invoices cannot exceed €3,000. Use F1 (factura completa) instead.',
      ));
    }

    // Domain rule: F1 requires client.
    if (params.invoiceType == InvoiceType.f1 && params.clientId == null) {
      return const Left(ValidationFailure(
        'F1 invoices require a client. Please select or create a client.',
      ));
    }

    // Read business config for series prefix.
    final configResult = await _configRepository.getConfig();
    return configResult.fold(
      Left.new,
      (config) async {
        if (config == null) {
          return const Left(ValidationFailure(
            'Business configuration required. Complete setup in Settings.',
          ));
        }

        return _invoiceRepository.issueInvoice(
          lineItems: params.lineItems,
          invoiceType: params.invoiceType,
          clientId: params.clientId,
          seriesPrefix: config.invoiceSeriesPrefix,
          taxBreakdowns: taxResult.breakdowns,
          totalAmount: taxResult.totalAmount,
          totalTax: taxResult.totalTax,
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
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final String? clientId;
}
