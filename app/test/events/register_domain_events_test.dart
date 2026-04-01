import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_tpv/src/events/register_domain_events.dart';

/// Helper to simulate a round trip: event → StoredEvent → deserialized event.
StoredEvent _toStored(DomainEvent event) => StoredEvent(
      eventId: event.eventId,
      aggregateType: event.aggregateType,
      aggregateId: event.aggregateId,
      eventType: event.eventType,
      payload: jsonEncode(event.toPayload()),
      occurredAt: event.occurredAt,
      dispatched: false,
    );

void main() {
  late EventDeserializer deserializer;

  setUp(() {
    deserializer = buildEventDeserializerRegistry();
  });

  group('buildEventDeserializerRegistry round-trip', () {
    // ----- Business Context -----

    test('BusinessConfigured', () {
      final original = BusinessConfigured(
        nif: 'B12345678',
        nombreRazon: 'Test Corp',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<BusinessConfigured>());
      final r = result! as BusinessConfigured;
      expect(r.eventId, original.eventId);
      expect(r.occurredAt, original.occurredAt);
      expect(r.nif, 'B12345678');
      expect(r.nombreRazon, 'Test Corp');
    });

    test('BusinessConfigUpdated', () {
      final original = BusinessConfigUpdated(nif: 'B99999999');
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<BusinessConfigUpdated>());
      final r = result! as BusinessConfigUpdated;
      expect(r.eventId, original.eventId);
      expect(r.nif, 'B99999999');
    });

    // ----- Catalog Context -----

    test('CategoryCreated', () {
      final original = CategoryCreated(
        categoryId: 'cat-1',
        categoryName: 'Drinks',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<CategoryCreated>());
      final r = result! as CategoryCreated;
      expect(r.eventId, original.eventId);
      expect(r.categoryId, 'cat-1');
      expect(r.categoryName, 'Drinks');
    });

    test('CategoryUpdated', () {
      final original = CategoryUpdated(
        categoryId: 'cat-1',
        categoryName: 'Beverages',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<CategoryUpdated>());
      final r = result! as CategoryUpdated;
      expect(r.categoryName, 'Beverages');
    });

    test('CategoryDeleted', () {
      final original = CategoryDeleted(categoryId: 'cat-1');
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<CategoryDeleted>());
      final r = result! as CategoryDeleted;
      expect(r.categoryId, 'cat-1');
    });

    test('ProductCreated', () {
      final original = ProductCreated(
        productId: 'prod-1',
        productName: 'Espresso',
        pvp: 2.50,
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ProductCreated>());
      final r = result! as ProductCreated;
      expect(r.productId, 'prod-1');
      expect(r.productName, 'Espresso');
      expect(r.pvp, 2.50);
    });

    test('ProductUpdated', () {
      final original = ProductUpdated(
        productId: 'prod-1',
        productName: 'Latte',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ProductUpdated>());
      final r = result! as ProductUpdated;
      expect(r.productName, 'Latte');
    });

    test('ProductDeleted', () {
      final original = ProductDeleted(productId: 'prod-1');
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ProductDeleted>());
      expect((result! as ProductDeleted).productId, 'prod-1');
    });

    // ----- Client Context -----

    test('ClientCreated', () {
      final original = ClientCreated(
        clientId: 'cli-1',
        clientName: 'Jane',
        clientNif: 'A12345678',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ClientCreated>());
      final r = result! as ClientCreated;
      expect(r.clientId, 'cli-1');
      expect(r.clientName, 'Jane');
      expect(r.clientNif, 'A12345678');
    });

    test('ClientUpdated', () {
      final original = ClientUpdated(
        clientId: 'cli-1',
        clientName: 'Jane Doe',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ClientUpdated>());
      expect((result! as ClientUpdated).clientName, 'Jane Doe');
    });

    test('ClientDeleted', () {
      final original = ClientDeleted(clientId: 'cli-1');
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<ClientDeleted>());
      expect((result! as ClientDeleted).clientId, 'cli-1');
    });

    // ----- Invoice Context -----

    test('InvoiceIssued with clientId', () {
      final original = InvoiceIssued(
        invoiceId: 'inv-1',
        seriesPrefix: 'F',
        invoiceType: 'standard',
        totalAmount: 100.50,
        clientId: 'cli-1',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<InvoiceIssued>());
      final r = result! as InvoiceIssued;
      expect(r.invoiceId, 'inv-1');
      expect(r.seriesPrefix, 'F');
      expect(r.totalAmount, 100.50);
      expect(r.clientId, 'cli-1');
    });

    test('InvoiceIssued without clientId', () {
      final original = InvoiceIssued(
        invoiceId: 'inv-2',
        seriesPrefix: 'S',
        invoiceType: 'simplified',
        totalAmount: 50,
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<InvoiceIssued>());
      expect((result! as InvoiceIssued).clientId, isNull);
    });

    test('InvoiceVoided', () {
      final hash = InvoiceHash.fromTrusted(
        'a' * 64, // 64 hex chars
      );
      final original = InvoiceVoided(
        invoiceId: 'inv-1',
        anulacionHash: hash,
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<InvoiceVoided>());
      final r = result! as InvoiceVoided;
      expect(r.invoiceId, 'inv-1');
      expect(r.anulacionHash.value, 'a' * 64);
    });

    test('PaymentApplied', () {
      final original = PaymentApplied(
        invoiceId: 'inv-1',
        paymentMethod: 'card',
        amount: 50.25,
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<PaymentApplied>());
      final r = result! as PaymentApplied;
      expect(r.paymentMethod, 'card');
      expect(r.amount, 50.25);
    });

    test('RectificativaIssued', () {
      final original = RectificativaIssued(
        rectificativaId: 'rect-1',
        originalInvoiceId: 'inv-1',
        correctionMethod: 'differences',
      );
      final result = deserializer.deserialize(_toStored(original));

      expect(result, isA<RectificativaIssued>());
      final r = result! as RectificativaIssued;
      expect(r.rectificativaId, 'rect-1');
      expect(r.originalInvoiceId, 'inv-1');
      expect(r.correctionMethod, 'differences');
    });

    // ----- Unknown event type -----

    test('returns null for unregistered event type', () {
      final stored = StoredEvent(
        eventId: 'e1',
        aggregateType: 'X',
        aggregateId: 'a1',
        eventType: 'LegacyEvent',
        payload: '{}',
        occurredAt: DateTime(2024),
        dispatched: false,
      );
      expect(deserializer.deserialize(stored), isNull);
    });
  });
}
