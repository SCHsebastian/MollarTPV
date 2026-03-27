import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

void main() {
  group('ClientCreated', () {
    late ClientCreated event;

    setUp(() {
      event = ClientCreated(
        clientId: 'client-123',
        clientName: 'Juan García',
        clientNif: '12345678A',
      );
    });

    test('aggregateId equals clientId', () {
      expect(event.aggregateId, equals('client-123'));
    });

    test('aggregateType is Client', () {
      expect(event.aggregateType, equals('Client'));
    });

    test('eventType is ClientCreated', () {
      expect(event.eventType, equals('ClientCreated'));
    });

    test('toPayload contains expected keys and values', () {
      final payload = event.toPayload();
      expect(payload['clientId'], equals('client-123'));
      expect(payload['clientName'], equals('Juan García'));
      expect(payload['clientNif'], equals('12345678A'));
    });

    test('eventId is non-empty', () {
      expect(event.eventId, isNotEmpty);
    });

    test('two instances have different eventIds', () {
      final other = ClientCreated(
        clientId: 'client-123',
        clientName: 'Juan García',
        clientNif: '12345678A',
      );
      expect(event.eventId, isNot(equals(other.eventId)));
    });
  });

  group('ClientUpdated', () {
    late ClientUpdated event;

    setUp(() {
      event = ClientUpdated(
        clientId: 'client-456',
        clientName: 'Pedro López',
      );
    });

    test('aggregateId equals clientId', () {
      expect(event.aggregateId, equals('client-456'));
    });

    test('aggregateType is Client', () {
      expect(event.aggregateType, equals('Client'));
    });

    test('eventType is ClientUpdated', () {
      expect(event.eventType, equals('ClientUpdated'));
    });

    test('toPayload contains expected keys and values', () {
      final payload = event.toPayload();
      expect(payload['clientId'], equals('client-456'));
      expect(payload['clientName'], equals('Pedro López'));
    });

    test('eventId is non-empty', () {
      expect(event.eventId, isNotEmpty);
    });

    test('two instances have different eventIds', () {
      final other = ClientUpdated(
        clientId: 'client-456',
        clientName: 'Pedro López',
      );
      expect(event.eventId, isNot(equals(other.eventId)));
    });
  });

  group('ClientDeleted', () {
    late ClientDeleted event;

    setUp(() {
      event = ClientDeleted(clientId: 'client-789');
    });

    test('aggregateId equals clientId', () {
      expect(event.aggregateId, equals('client-789'));
    });

    test('aggregateType is Client', () {
      expect(event.aggregateType, equals('Client'));
    });

    test('eventType is ClientDeleted', () {
      expect(event.eventType, equals('ClientDeleted'));
    });

    test('toPayload contains expected keys and values', () {
      final payload = event.toPayload();
      expect(payload['clientId'], equals('client-789'));
    });

    test('eventId is non-empty', () {
      expect(event.eventId, isNotEmpty);
    });

    test('two instances have different eventIds', () {
      final other = ClientDeleted(clientId: 'client-789');
      expect(event.eventId, isNot(equals(other.eventId)));
    });
  });
}
