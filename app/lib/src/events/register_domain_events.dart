import 'dart:convert';

import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';
import 'package:mollar_tpv/src/events/event_deserializer_registry.dart';

/// Builds an [EventDeserializerRegistry] with factories for every domain event.
///
/// This is the infrastructure mapping layer (app package) that knows how to
/// reconstruct typed [DomainEvent]s from [StoredEvent]s. Each bounded context's
/// events are registered in a dedicated helper to keep the code organized.
///
/// Adding a new event type requires only a new [register] call here — no
/// existing code is modified (Open-Closed Principle).
EventDeserializerRegistry buildEventDeserializerRegistry() {
  final registry = EventDeserializerRegistry();
  _registerBusinessEvents(registry);
  _registerCatalogEvents(registry);
  _registerClientEvents(registry);
  _registerInvoiceEvents(registry);
  _registerDeviceEvents(registry);
  return registry;
}

// ---------------------------------------------------------------------------
// Business Context
// ---------------------------------------------------------------------------

void _registerBusinessEvents(EventDeserializerRegistry registry) {
  registry
    ..register('BusinessConfigured', (stored) {
      final p = _decodePayload(stored);
      return BusinessConfigured.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        nif: p['nif'] as String,
        nombreRazon: p['nombreRazon'] as String,
      );
    })
    ..register('BusinessConfigUpdated', (stored) {
      final p = _decodePayload(stored);
      return BusinessConfigUpdated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        nif: p['nif'] as String,
      );
    });
}

// ---------------------------------------------------------------------------
// Catalog Context
// ---------------------------------------------------------------------------

void _registerCatalogEvents(EventDeserializerRegistry registry) {
  registry
    ..register('CategoryCreated', (stored) {
      final p = _decodePayload(stored);
      return CategoryCreated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        categoryId: p['categoryId'] as String,
        categoryName: p['categoryName'] as String,
      );
    })
    ..register('CategoryUpdated', (stored) {
      final p = _decodePayload(stored);
      return CategoryUpdated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        categoryId: p['categoryId'] as String,
        categoryName: p['categoryName'] as String,
      );
    })
    ..register('CategoryDeleted', (stored) {
      final p = _decodePayload(stored);
      return CategoryDeleted.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        categoryId: p['categoryId'] as String,
      );
    })
    ..register('ProductCreated', (stored) {
      final p = _decodePayload(stored);
      return ProductCreated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        productId: p['productId'] as String,
        productName: p['productName'] as String,
        pvp: (p['pvp'] as num).toDouble(),
      );
    })
    ..register('ProductUpdated', (stored) {
      final p = _decodePayload(stored);
      return ProductUpdated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        productId: p['productId'] as String,
        productName: p['productName'] as String,
      );
    })
    ..register('ProductDeleted', (stored) {
      final p = _decodePayload(stored);
      return ProductDeleted.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        productId: p['productId'] as String,
      );
    });
}

// ---------------------------------------------------------------------------
// Client Context
// ---------------------------------------------------------------------------

void _registerClientEvents(EventDeserializerRegistry registry) {
  registry
    ..register('ClientCreated', (stored) {
      final p = _decodePayload(stored);
      return ClientCreated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        clientId: p['clientId'] as String,
        clientName: p['clientName'] as String,
        clientNif: p['clientNif'] as String,
      );
    })
    ..register('ClientUpdated', (stored) {
      final p = _decodePayload(stored);
      return ClientUpdated.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        clientId: p['clientId'] as String,
        clientName: p['clientName'] as String,
      );
    })
    ..register('ClientDeleted', (stored) {
      final p = _decodePayload(stored);
      return ClientDeleted.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        clientId: p['clientId'] as String,
      );
    });
}

// ---------------------------------------------------------------------------
// Invoice Context
// ---------------------------------------------------------------------------

void _registerInvoiceEvents(EventDeserializerRegistry registry) {
  registry
    ..register('InvoiceIssued', (stored) {
      final p = _decodePayload(stored);
      return InvoiceIssued.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        invoiceId: p['invoiceId'] as String,
        seriesPrefix: p['seriesPrefix'] as String,
        invoiceType: p['invoiceType'] as String,
        totalAmount: (p['totalAmount'] as num).toDouble(),
        clientId: p['clientId'] as String?,
      );
    })
    ..register('InvoiceVoided', (stored) {
      final p = _decodePayload(stored);
      return InvoiceVoided.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        invoiceId: p['invoiceId'] as String,
        anulacionHash:
            InvoiceHash.fromTrusted(p['anulacionHash'] as String),
      );
    })
    ..register('PaymentApplied', (stored) {
      final p = _decodePayload(stored);
      return PaymentApplied.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        invoiceId: p['invoiceId'] as String,
        paymentMethod: p['paymentMethod'] as String,
        amount: (p['amount'] as num).toDouble(),
      );
    })
    ..register('RectificativaIssued', (stored) {
      final p = _decodePayload(stored);
      return RectificativaIssued.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        rectificativaId: p['rectificativaId'] as String,
        originalInvoiceId: p['originalInvoiceId'] as String,
        correctionMethod: p['correctionMethod'] as String,
      );
    });
}

// ---------------------------------------------------------------------------
// Device Context
// ---------------------------------------------------------------------------

void _registerDeviceEvents(EventDeserializerRegistry registry) {
  registry
    ..register('HubRegistered', (stored) {
      final p = _decodePayload(stored);
      return HubRegistered.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        rawDeviceId: p['deviceId'] as String,
        rawDeviceName: p['deviceName'] as String,
      );
    })
    ..register('TerminalPaired', (stored) {
      final p = _decodePayload(stored);
      return TerminalPaired.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        rawDeviceId: p['deviceId'] as String,
        rawDeviceName: p['deviceName'] as String,
      );
    });
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Map<String, dynamic> _decodePayload(StoredEvent stored) =>
    jsonDecode(stored.payload) as Map<String, dynamic>;
