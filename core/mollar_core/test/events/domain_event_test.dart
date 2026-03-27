import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

class TestEvent extends DomainEvent {
  TestEvent({required this.testData})
      : super(
          aggregateId: 'agg-123',
          aggregateType: 'TestAggregate',
        );

  final String testData;

  @override
  String get eventType => 'TestEvent';

  @override
  Map<String, dynamic> toPayload() => {'testData': testData};
}

void main() {
  group('DomainEvent', () {
    test('concrete event has auto-generated eventId', () {
      final event = TestEvent(testData: 'hello');
      expect(event.eventId, isNotEmpty);
      expect(event.eventId.length, 36);
    });

    test('concrete event records occurredAt as now', () {
      final before = DateTime.now();
      final event = TestEvent(testData: 'hello');
      final after = DateTime.now();

      expect(event.occurredAt.isAfter(before) || event.occurredAt == before,
          isTrue);
      expect(event.occurredAt.isBefore(after) || event.occurredAt == after,
          isTrue);
    });

    test('concrete event exposes aggregateId and aggregateType', () {
      final event = TestEvent(testData: 'hello');
      expect(event.aggregateId, 'agg-123');
      expect(event.aggregateType, 'TestAggregate');
    });

    test('concrete event serializes to payload', () {
      final event = TestEvent(testData: 'hello');
      expect(event.toPayload(), {'testData': 'hello'});
    });

    test('each event gets a unique eventId', () {
      final a = TestEvent(testData: 'a');
      final b = TestEvent(testData: 'b');
      expect(a.eventId, isNot(equals(b.eventId)));
    });
  });
}
