import 'package:uuid/uuid.dart';

abstract class DomainEvent {
  DomainEvent({
    required this.aggregateId,
    required this.aggregateType,
  })  : eventId = const Uuid().v4(),
        occurredAt = DateTime.now();

  final String eventId;
  final String aggregateId;
  final String aggregateType;
  final DateTime occurredAt;

  String get eventType;
  Map<String, dynamic> toPayload();
}
