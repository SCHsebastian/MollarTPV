import 'package:mollar_core/mollar_core.dart';

class ClientCreated extends DomainEvent {
  ClientCreated({
    required this.clientId,
    required this.clientName,
    required this.clientNif,
  }) : super(aggregateId: clientId, aggregateType: 'Client');

  final String clientId;
  final String clientName;
  final String clientNif;

  @override
  String get eventType => 'ClientCreated';

  @override
  Map<String, dynamic> toPayload() => {
        'clientId': clientId,
        'clientName': clientName,
        'clientNif': clientNif,
      };
}
