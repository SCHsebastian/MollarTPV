import 'package:meta/meta.dart';

@immutable
class StoredEvent {
  const StoredEvent({
    required this.eventId,
    required this.aggregateType,
    required this.aggregateId,
    required this.eventType,
    required this.payload,
    required this.occurredAt,
    required this.dispatched,
  });

  final String eventId;
  final String aggregateType;
  final String aggregateId;
  final String eventType;
  final String payload;
  final DateTime occurredAt;
  final bool dispatched;
}
