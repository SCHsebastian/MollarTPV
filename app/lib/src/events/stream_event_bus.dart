import 'dart:async';

import 'package:mollar_core/mollar_core.dart';

/// Simple in-process broadcast [EventBus] backed by a [StreamController].
///
/// Events are dispatched synchronously to all current listeners on [publish].
/// Does not persist events — use alongside [DriftEventStore] if persistence
/// is required in a future iteration.
class StreamEventBus implements EventBus {
  final _controller = StreamController<DomainEvent>.broadcast();

  @override
  Future<void> publish(DomainEvent event) async => _controller.add(event);

  @override
  Stream<T> on<T extends DomainEvent>() =>
      _controller.stream.where((e) => e is T).cast<T>();

  @override
  Stream<DomainEvent> get allEvents => _controller.stream;

  @override
  Future<void> replayUndispatched() async {}
}
