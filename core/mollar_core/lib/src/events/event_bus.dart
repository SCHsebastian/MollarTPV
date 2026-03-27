import 'package:mollar_core/src/events/domain_event.dart';

abstract class EventBus {
  Future<void> publish(DomainEvent event);
  Stream<T> on<T extends DomainEvent>();
  Stream<DomainEvent> get allEvents;
  Future<void> replayUndispatched();
}
