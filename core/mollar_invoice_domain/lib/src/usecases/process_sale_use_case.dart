import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/entities/invoice.dart';
import 'package:mollar_invoice_domain/src/entities/payment_entry.dart';
import 'package:mollar_invoice_domain/src/events/invoice_issued.dart';
import 'package:mollar_invoice_domain/src/events/payment_applied.dart';
import 'package:mollar_invoice_domain/src/services/tax_breakdown_calculator.dart';
import 'package:mollar_invoice_domain/src/usecases/issue_invoice_use_case.dart';
import 'package:mollar_invoice_domain/src/usecases/submit_invoice_use_case.dart';

enum ProcessSaleValidationError { insufficientPayment, cardExceedsTotal }

/// Atomic checkout: validates payments, computes change, issues invoice as paid.
class ProcessSaleUseCase extends UseCase<SaleResult, ProcessSaleParams> {
  ProcessSaleUseCase({
    required IssueInvoiceUseCase issueInvoice,
    required SubmitInvoiceUseCase submitInvoice,
    required EventBus eventBus,
    TaxBreakdownCalculator calculator = const TaxBreakdownCalculator(),
  })  : _issueInvoice = issueInvoice,
        _submitInvoice = submitInvoice,
        _eventBus = eventBus,
        _calculator = calculator;

  final IssueInvoiceUseCase _issueInvoice;
  final SubmitInvoiceUseCase _submitInvoice;
  final EventBus _eventBus;
  final TaxBreakdownCalculator _calculator;

  @override
  Future<Either<Failure, SaleResult>> execute(ProcessSaleParams params) async {
    // 1. Compute total to validate payments against.
    final taxResult = _calculator.calculate(params.lineItems);
    final total = taxResult.totalAmount;

    // 2. Validate payments cover total.
    final paymentSum = params.payments.fold<Money>(
      Money.zero,
      (sum, p) => sum + p.amount,
    );
    if (paymentSum < total) {
      return Left(
        ValidationFailure(ProcessSaleValidationError.insufficientPayment),
      );
    }

    // 3. Validate card cannot produce change.
    final cashTotal = params.payments
        .where((p) => p.method == PaymentMethod.cash)
        .fold<Money>(Money.zero, (sum, p) => sum + p.amount);
    final cardTotal = params.payments
        .where((p) => p.method == PaymentMethod.card)
        .fold<Money>(Money.zero, (sum, p) => sum + p.amount);

    if (cardTotal > total) {
      return Left(
        ValidationFailure(ProcessSaleValidationError.cardExceedsTotal),
      );
    }

    // 4. Compute change (only from cash overpayment).
    final change = (cashTotal + cardTotal) - total;

    // 5. Delegate to IssueInvoiceUseCase.
    final result = await _issueInvoice(IssueInvoiceParams(
      lineItems: params.lineItems,
      invoiceType: params.invoiceType,
      clientId: params.clientId,
      payments: params.payments,
    ));

    // 6. Queue for AEAT submission (fire-and-forget — don't block checkout).
    result.fold(
      (_) {},
      (invoice) => unawaited(
        _submitInvoice(SubmitInvoiceParams(invoiceId: invoice.id)),
      ),
    );

    // 7. Publish domain events on success.
    await result.fold(
      (_) async {},
      (invoice) async {
        await _eventBus.publish(
          InvoiceIssued(
            invoiceId: invoice.id,
            seriesPrefix: invoice.seriesPrefix.value,
            invoiceType: invoice.invoiceType.name,
            totalAmount: invoice.totalAmount.value,
            clientId: invoice.clientId,
          ),
        );
        for (final payment in params.payments) {
          await _eventBus.publish(
            PaymentApplied(
              invoiceId: invoice.id,
              paymentMethod: payment.method.name,
              amount: payment.amount.value,
            ),
          );
        }
      },
    );

    return result.map(
      (invoice) => SaleResult(invoice: invoice, change: change),
    );
  }
}

/// Parameters for processing a sale.
class ProcessSaleParams {
  const ProcessSaleParams({
    required this.lineItems,
    required this.invoiceType,
    required this.payments,
    this.clientId,
  });

  final List<InvoiceLineItem> lineItems;
  final InvoiceType invoiceType;
  final List<PaymentEntry> payments;
  final String? clientId;
}

/// Result of a successful sale.
class SaleResult {
  const SaleResult({required this.invoice, required this.change});

  final Invoice invoice;
  final Money change;
}
