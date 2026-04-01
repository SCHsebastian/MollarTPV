import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/src/stored_event.dart';

/// Reconstructs typed [DomainEvent] instances from persisted [StoredEvent]s.
///
/// Implementations maintain a registry of event-type → factory mappings.
/// Returns `null` when the event type is unknown (e.g. a legacy event
/// that has been removed from the codebase).
abstract class EventDeserializer {
  DomainEvent? deserialize(StoredEvent storedEvent);
}
