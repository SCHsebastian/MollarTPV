import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';

void main() {
  group('BusinessConfigured', () {
    test('populates fields and payload', () {
      final event = BusinessConfigured(
        nif: '12345678Z',
        nombreRazon: 'Peluquería Mollar S.L.',
      );

      expect(event.nif, '12345678Z');
      expect(event.nombreRazon, 'Peluquería Mollar S.L.');
      expect(event.aggregateId, 'singleton');
      expect(event.aggregateType, 'BusinessConfig');
      expect(event.eventType, 'BusinessConfigured');
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
      expect(event.toPayload(), {
        'nif': '12345678Z',
        'nombreRazon': 'Peluquería Mollar S.L.',
      });
    });
  });

  group('BusinessConfigUpdated', () {
    test('populates fields and payload', () {
      final event = BusinessConfigUpdated(nif: '87654321Q');

      expect(event.nif, '87654321Q');
      expect(event.aggregateId, 'singleton');
      expect(event.aggregateType, 'BusinessConfig');
      expect(event.eventType, 'BusinessConfigUpdated');
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
      expect(event.toPayload(), {'nif': '87654321Q'});
    });
  });
}
