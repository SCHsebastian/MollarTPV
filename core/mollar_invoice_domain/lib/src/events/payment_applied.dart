import 'package:mollar_core/mollar_core.dart';

/// Emitted when a payment is applied to an invoice.
class PaymentApplied extends DomainEvent {
  PaymentApplied({
    required this.invoiceId,
    required this.paymentMethod,
    required this.amount,
  }) : super(aggregateId: invoiceId, aggregateType: 'Invoice');

  PaymentApplied.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.invoiceId,
    required this.paymentMethod,
    required this.amount,
  }) : super.reconstruct();

  final String invoiceId;
  final String paymentMethod;
  final double amount;

  @override
  String get eventType => 'PaymentApplied';

  @override
  Map<String, dynamic> toPayload() => {
        'invoiceId': invoiceId,
        'paymentMethod': paymentMethod,
        'amount': amount,
      };
}
