import 'package:mollar_core/mollar_core.dart';

class ClientDeleted extends DomainEvent {
  ClientDeleted({
    required this.clientId,
  }) : super(aggregateId: clientId, aggregateType: 'Client');

  final String clientId;

  @override
  String get eventType => 'ClientDeleted';

  @override
  Map<String, dynamic> toPayload() => {
        'clientId': clientId,
      };
}
