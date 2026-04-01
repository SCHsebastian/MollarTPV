import 'package:mollar_core/mollar_core.dart';

class ClientUpdated extends DomainEvent {
  ClientUpdated({
    required this.clientId,
    required this.clientName,
  }) : super(aggregateId: clientId, aggregateType: 'Client');

  ClientUpdated.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.clientId,
    required this.clientName,
  }) : super.reconstruct();

  final String clientId;
  final String clientName;

  @override
  String get eventType => 'ClientUpdated';

  @override
  Map<String, dynamic> toPayload() => {
        'clientId': clientId,
        'clientName': clientName,
      };
}
