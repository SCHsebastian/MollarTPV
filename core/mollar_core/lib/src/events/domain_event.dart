import 'package:uuid/uuid.dart';

abstract class DomainEvent {
  DomainEvent({
    required this.aggregateId,
    required this.aggregateType,
  })  : eventId = const Uuid().v4(),
        occurredAt = DateTime.now();

  /// Reconstruct a domain event from persisted data (e.g. EventStore replay).
  ///
  /// Unlike the default constructor, this preserves the original [eventId]
  /// and [occurredAt] instead of generating new ones.
  DomainEvent.reconstruct({
    required this.eventId,
    required this.aggregateId,
    required this.aggregateType,
    required this.occurredAt,
  });

  final String eventId;
  final String aggregateId;
  final String aggregateType;
  final DateTime occurredAt;

  String get eventType;
  Map<String, dynamic> toPayload();
}
