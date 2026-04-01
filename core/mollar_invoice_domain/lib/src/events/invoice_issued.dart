import 'package:mollar_core/mollar_core.dart';

/// Emitted when a new invoice is successfully issued.
class InvoiceIssued extends DomainEvent {
  InvoiceIssued({
    required this.invoiceId,
    required this.seriesPrefix,
    required this.invoiceType,
    required this.totalAmount,
    this.clientId,
  }) : super(aggregateId: invoiceId, aggregateType: 'Invoice');

  InvoiceIssued.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.invoiceId,
    required this.seriesPrefix,
    required this.invoiceType,
    required this.totalAmount,
    this.clientId,
  }) : super.reconstruct();

  final String invoiceId;
  final String seriesPrefix;
  final String invoiceType;
  final double totalAmount;
  final String? clientId;

  @override
  String get eventType => 'InvoiceIssued';

  @override
  Map<String, dynamic> toPayload() => {
        'invoiceId': invoiceId,
        'seriesPrefix': seriesPrefix,
        'invoiceType': invoiceType,
        'totalAmount': totalAmount,
        if (clientId != null) 'clientId': clientId,
      };
}
