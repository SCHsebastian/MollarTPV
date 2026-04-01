import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

void main() {
  group('InvoiceIssued', () {
    test('populates fields and payload', () {
      final event = InvoiceIssued(
        invoiceId: 'inv-1',
        seriesPrefix: 'A',
        invoiceType: 'f2',
        totalAmount: 25.0,
        clientId: 'client-1',
      );
      expect(event.invoiceId, 'inv-1');
      expect(event.seriesPrefix, 'A');
      expect(event.invoiceType, 'f2');
      expect(event.totalAmount, 25.0);
      expect(event.clientId, 'client-1');
      expect(event.aggregateId, 'inv-1');
      expect(event.aggregateType, 'Invoice');
      expect(event.eventType, 'InvoiceIssued');
      expect(event.toPayload(), {
        'invoiceId': 'inv-1',
        'seriesPrefix': 'A',
        'invoiceType': 'f2',
        'totalAmount': 25.0,
        'clientId': 'client-1',
      });
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
    });

    test('omits clientId from payload when null', () {
      final event = InvoiceIssued(
        invoiceId: 'inv-2',
        seriesPrefix: 'B',
        invoiceType: 'f2',
        totalAmount: 50.0,
      );
      expect(event.clientId, isNull);
      expect(event.toPayload(), {
        'invoiceId': 'inv-2',
        'seriesPrefix': 'B',
        'invoiceType': 'f2',
        'totalAmount': 50.0,
      });
    });
  });

  group('InvoiceVoided', () {
    test('populates fields and payload', () {
      final hash = InvoiceHash.fromTrusted('a' * 64);
      final event = InvoiceVoided(
        invoiceId: 'inv-1',
        anulacionHash: hash,
      );
      expect(event.invoiceId, 'inv-1');
      expect(event.anulacionHash, hash);
      expect(event.aggregateId, 'inv-1');
      expect(event.aggregateType, 'Invoice');
      expect(event.eventType, 'InvoiceVoided');
      expect(event.toPayload(), {
        'invoiceId': 'inv-1',
        'anulacionHash': 'a' * 64,
      });
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
    });
  });

  group('PaymentApplied', () {
    test('populates fields and payload', () {
      final event = PaymentApplied(
        invoiceId: 'inv-1',
        paymentMethod: 'cash',
        amount: 25.0,
      );
      expect(event.invoiceId, 'inv-1');
      expect(event.paymentMethod, 'cash');
      expect(event.amount, 25.0);
      expect(event.aggregateId, 'inv-1');
      expect(event.aggregateType, 'Invoice');
      expect(event.eventType, 'PaymentApplied');
      expect(event.toPayload(), {
        'invoiceId': 'inv-1',
        'paymentMethod': 'cash',
        'amount': 25.0,
      });
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
    });
  });

  group('RectificativaIssued', () {
    test('populates fields and payload', () {
      final event = RectificativaIssued(
        rectificativaId: 'rect-1',
        originalInvoiceId: 'inv-1',
        correctionMethod: 'diferencias',
      );
      expect(event.rectificativaId, 'rect-1');
      expect(event.originalInvoiceId, 'inv-1');
      expect(event.correctionMethod, 'diferencias');
      expect(event.aggregateId, 'rect-1');
      expect(event.aggregateType, 'Invoice');
      expect(event.eventType, 'RectificativaIssued');
      expect(event.toPayload(), {
        'rectificativaId': 'rect-1',
        'originalInvoiceId': 'inv-1',
        'correctionMethod': 'diferencias',
      });
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
    });
  });
}
