import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/value_objects/invoice_hash.dart';

/// Emitted when an invoice is voided (anulación).
class InvoiceVoided extends DomainEvent {
  InvoiceVoided({
    required this.invoiceId,
    required this.anulacionHash,
  }) : super(aggregateId: invoiceId, aggregateType: 'Invoice');

  InvoiceVoided.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.invoiceId,
    required this.anulacionHash,
  }) : super.reconstruct();

  final String invoiceId;
  final InvoiceHash anulacionHash;

  @override
  String get eventType => 'InvoiceVoided';

  @override
  Map<String, dynamic> toPayload() => {
        'invoiceId': invoiceId,
        'anulacionHash': anulacionHash.value,
      };
}
