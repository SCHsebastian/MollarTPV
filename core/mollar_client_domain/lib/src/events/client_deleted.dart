import 'package:mollar_core/mollar_core.dart';

class ClientDeleted extends DomainEvent {
  ClientDeleted({
    required this.clientId,
  }) : super(aggregateId: clientId, aggregateType: 'Client');

  ClientDeleted.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.clientId,
  }) : super.reconstruct();

  final String clientId;

  @override
  String get eventType => 'ClientDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'clientId': clientId,
      };
}
