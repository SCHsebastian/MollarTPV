import 'package:mollar_core/mollar_core.dart';

/// Emitted when a rectificativa (corrective invoice) is issued.
class RectificativaIssued extends DomainEvent {
  RectificativaIssued({
    required this.rectificativaId,
    required this.originalInvoiceId,
    required this.correctionMethod,
  }) : super(aggregateId: rectificativaId, aggregateType: 'Invoice');

  RectificativaIssued.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.rectificativaId,
    required this.originalInvoiceId,
    required this.correctionMethod,
  }) : super.reconstruct();

  final String rectificativaId;
  final String originalInvoiceId;
  final String correctionMethod;

  @override
  String get eventType => 'RectificativaIssued';

  @override
  Map<String, dynamic> toPayload() => {
        'rectificativaId': rectificativaId,
        'originalInvoiceId': originalInvoiceId,
        'correctionMethod': correctionMethod,
      };
}
