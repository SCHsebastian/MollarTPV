import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/entities/client.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

void main() {
  group('Client', () {
    late SpanishTaxId nif;

    setUp(() {
      nif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
    });

    test('can be constructed with required fields only', () {
      final client = Client(
        id: 'client-1',
        nif: nif,
        name: 'Juan García',
      );

      expect(client.id, 'client-1');
      expect(client.nif, nif);
      expect(client.name, 'Juan García');
      expect(client.street, isNull);
      expect(client.city, isNull);
    });

    test('can be constructed with all fields', () {
      final client = Client(
        id: 'client-1',
        nif: nif,
        name: 'Juan García',
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: 'Valencia',
      );

      expect(client.street, 'Calle Mayor 1');
      expect(client.city, 'Valencia');
    });

    test('copyWith updates specified fields', () {
      final client = Client(id: 'client-1', nif: nif, name: 'Original');
      final updated = client.copyWith(name: 'Updated');
      expect(updated.name, 'Updated');
      expect(updated.id, 'client-1');
    });

    test('equality holds for same values', () {
      final a = Client(id: 'client-1', nif: nif, name: 'Juan García');
      final b = a.copyWith();
      expect(a, equals(b));
    });
  });
}
