import 'package:mollar_core/mollar_core.dart';

/// Emitted when an invoice is voided (anulación).
class InvoiceVoided extends DomainEvent {
  InvoiceVoided({
    required this.invoiceId,
    required this.anulacionHash,
  }) : super(aggregateId: invoiceId, aggregateType: 'Invoice');

  final String invoiceId;
  final String anulacionHash;

  @override
  String get eventType => 'InvoiceVoided';

  @override
  Map<String, dynamic> toPayload() => {
        'invoiceId': invoiceId,
        'anulacionHash': anulacionHash,
      };
}
