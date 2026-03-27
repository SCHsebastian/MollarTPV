import 'package:mollar_core/mollar_core.dart';

class ClientUpdated extends DomainEvent {
  ClientUpdated({
    required this.clientId,
    required this.clientName,
  }) : super(aggregateId: clientId, aggregateType: 'Client');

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
