import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Creates a minimal Invoice for testing domain behavior.
Invoice _invoice({
  InvoiceType invoiceType = InvoiceType.f2,
  InvoiceStatus status = InvoiceStatus.paid,
  List<InvoiceLineItem> lineItems = const [],
  List<PaymentEntry> payments = const [],
  Money? totalAmount,
  Money? totalTax,
  String? rectifiedInvoiceId,
  CorrectionMethod? correctionMethod,
}) {
  return Invoice(
    id: 'test-id',
    seriesPrefix: InvoiceSeries.fromTrusted('A'),
    sequentialNumber: 1,
    invoiceType: invoiceType,
    lineItems: lineItems,
    taxBreakdowns: const [],
    totalAmount: totalAmount ?? Money.fromTrusted(100),
    totalTax: totalTax ?? Money.fromTrusted(21),
    issuedAt: DateTime(2026, 3, 31),
    generatedAt: DateTime(2026, 3, 31),
    status: status,
    payments: payments,
    rectifiedInvoiceId: rectifiedInvoiceId,
    correctionMethod: correctionMethod,
  );
}

void main() {
  group('Invoice aggregate behavior', () {
    // ── computedTotal ──────────────────────────────────────────────────

    group('computedTotal', () {
      test('returns Money.zero for empty line items', () {
        final invoice = _invoice(lineItems: const []);
        expect(invoice.computedTotal, Money.zero);
      });

      test('sums line item totals (quantity * unitPrice)', () {
        final invoice = _invoice(
          lineItems: [
            InvoiceLineItem(
              description: 'Haircut',
              quantity: 2,
              unitPrice: Money.fromTrusted(15),
              ivaType: IvaType.general,
            ),
            InvoiceLineItem(
              description: 'Wash',
              quantity: 1,
              unitPrice: Money.fromTrusted(5),
              ivaType: IvaType.general,
            ),
          ],
        );
        // 2*15 + 1*5 = 35
        expect(invoice.computedTotal, Money.fromTrusted(35));
      });
    });

    // ── totalPaid ──────────────────────────────────────────────────────

    group('totalPaid', () {
      test('returns Money.zero when no payments', () {
        final invoice = _invoice();
        expect(invoice.totalPaid, Money.zero);
      });

      test('sums all payment amounts', () {
        final invoice = _invoice(
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(60),
            ),
            PaymentEntry(
              method: PaymentMethod.card,
              amount: Money.fromTrusted(40),
            ),
          ],
        );
        expect(invoice.totalPaid, Money.fromTrusted(100));
      });
    });

    // ── isFullyPaid ────────────────────────────────────────────────────

    group('isFullyPaid', () {
      test('true when payments equal total', () {
        final invoice = _invoice(
          totalAmount: Money.fromTrusted(50),
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(50),
            ),
          ],
        );
        expect(invoice.isFullyPaid, true);
      });

      test('true when payments exceed total', () {
        final invoice = _invoice(
          totalAmount: Money.fromTrusted(50),
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(60),
            ),
          ],
        );
        expect(invoice.isFullyPaid, true);
      });

      test('false when payments are insufficient', () {
        final invoice = _invoice(
          totalAmount: Money.fromTrusted(50),
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(30),
            ),
          ],
        );
        expect(invoice.isFullyPaid, false);
      });

      test('false when no payments', () {
        final invoice = _invoice(totalAmount: Money.fromTrusted(50));
        expect(invoice.isFullyPaid, false);
      });
    });

    // ── remainingBalance ───────────────────────────────────────────────

    group('remainingBalance', () {
      test('equals totalAmount when no payments', () {
        final invoice = _invoice(totalAmount: Money.fromTrusted(100));
        expect(invoice.remainingBalance, Money.fromTrusted(100));
      });

      test('is zero when fully paid', () {
        final invoice = _invoice(
          totalAmount: Money.fromTrusted(100),
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(100),
            ),
          ],
        );
        expect(invoice.remainingBalance, Money.zero);
      });

      test('reflects partial payment', () {
        final invoice = _invoice(
          totalAmount: Money.fromTrusted(100),
          payments: [
            PaymentEntry(
              method: PaymentMethod.cash,
              amount: Money.fromTrusted(40),
            ),
          ],
        );
        expect(invoice.remainingBalance, Money.fromTrusted(60));
      });
    });

    // ── isRectificativa ────────────────────────────────────────────────

    group('isRectificativa', () {
      test('true for R1', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r1,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.sustitution,
        );
        expect(invoice.isRectificativa, true);
      });

      test('true for R5', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r5,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.diferencias,
        );
        expect(invoice.isRectificativa, true);
      });

      test('false for F1', () {
        final invoice = _invoice(invoiceType: InvoiceType.f1);
        expect(invoice.isRectificativa, false);
      });

      test('false for F2', () {
        final invoice = _invoice(invoiceType: InvoiceType.f2);
        expect(invoice.isRectificativa, false);
      });
    });

    // ── isSimplified ───────────────────────────────────────────────────

    group('isSimplified', () {
      test('true for F2', () {
        final invoice = _invoice(invoiceType: InvoiceType.f2);
        expect(invoice.isSimplified, true);
      });

      test('true for R5', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r5,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.diferencias,
        );
        expect(invoice.isSimplified, true);
      });

      test('false for F1', () {
        final invoice = _invoice(invoiceType: InvoiceType.f1);
        expect(invoice.isSimplified, false);
      });

      test('false for R1', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r1,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.sustitution,
        );
        expect(invoice.isSimplified, false);
      });
    });

    // ── canBeVoided ────────────────────────────────────────────────────

    group('canBeVoided', () {
      test('true when status is paid', () {
        expect(_invoice(status: InvoiceStatus.paid).canBeVoided, true);
      });

      test('false when status is issued', () {
        expect(_invoice(status: InvoiceStatus.issued).canBeVoided, false);
      });

      test('false when status is annulled', () {
        expect(_invoice(status: InvoiceStatus.annulled).canBeVoided, false);
      });

      test('false when status is corrected', () {
        expect(_invoice(status: InvoiceStatus.corrected).canBeVoided, false);
      });
    });

    // ── canBeRectified ─────────────────────────────────────────────────

    group('canBeRectified', () {
      test('true when status is paid', () {
        expect(_invoice(status: InvoiceStatus.paid).canBeRectified, true);
      });

      test('false when status is issued', () {
        expect(
          _invoice(status: InvoiceStatus.issued).canBeRectified,
          false,
        );
      });

      test('false when status is annulled', () {
        expect(
          _invoice(status: InvoiceStatus.annulled).canBeRectified,
          false,
        );
      });

      test('false when status is corrected', () {
        expect(
          _invoice(status: InvoiceStatus.corrected).canBeRectified,
          false,
        );
      });
    });

    // ── rectificativaType ──────────────────────────────────────────────

    group('rectificativaType', () {
      test('F1 → R1', () {
        expect(
          _invoice(invoiceType: InvoiceType.f1).rectificativaType,
          InvoiceType.r1,
        );
      });

      test('F2 → R5', () {
        expect(
          _invoice(invoiceType: InvoiceType.f2).rectificativaType,
          InvoiceType.r5,
        );
      });

      test('R1 → R1 (correction of a correction)', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r1,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.sustitution,
        );
        expect(invoice.rectificativaType, InvoiceType.r1);
      });

      test('R5 → R5 (correction of a correction)', () {
        final invoice = _invoice(
          invoiceType: InvoiceType.r5,
          rectifiedInvoiceId: 'orig-1',
          correctionMethod: CorrectionMethod.diferencias,
        );
        expect(invoice.rectificativaType, InvoiceType.r5);
      });
    });
  });
}
