import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Client', () {
    late SpanishTaxId nif;
    late ClientName name;

    setUp(() {
      nif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      name = ClientName.fromTrusted('Juan García');
    });

    test('can be constructed with required fields only', () {
      final client = Client(
        id: 'client-1',
        nif: nif,
        name: name,
      );

      expect(client.id, 'client-1');
      expect(client.nif, nif);
      expect(client.name.value, 'Juan García');
      expect(client.email, isNull);
      expect(client.phone, isNull);
      expect(client.street, isNull);
      expect(client.city, isNull);
    });

    test('can be constructed with all fields', () {
      final email = Email.fromTrusted('juan@gmail.com');
      final phone = PhoneNumber.fromTrusted('612345678');
      final client = Client(
        id: 'client-1',
        nif: nif,
        name: name,
        email: email,
        phone: phone,
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46'),
      );

      expect(client.email, email);
      expect(client.phone, phone);
      expect(client.street, 'Calle Mayor 1');
      expect(client.city, 'Valencia');
    });

    test('copyWith updates specified fields', () {
      final client = Client(id: 'client-1', nif: nif, name: name);
      final newName = ClientName.fromTrusted('Updated');
      final updated = client.copyWith(name: newName);
      expect(updated.name.value, 'Updated');
      expect(updated.id, 'client-1');
    });

    test('equality holds for same values', () {
      final a = Client(id: 'client-1', nif: nif, name: name);
      final b = a.copyWith();
      expect(a, equals(b));
    });
  });
}
