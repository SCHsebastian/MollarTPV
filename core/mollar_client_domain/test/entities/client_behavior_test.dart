import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  late SpanishTaxId nif;
  late ClientName name;

  setUp(() {
    nif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
    name = ClientName.fromTrusted('Juan García');
  });

  group('canReceiveInvoice', () {
    test('returns true — NIF is required, so client is always invoiceable', () {
      final client = Client(id: 'c-1', nif: nif, name: name);
      expect(client.canReceiveInvoice, isTrue);
    });

    test('returns true even without optional fields', () {
      final client = Client(id: 'c-2', nif: nif, name: name);
      expect(client.canReceiveInvoice, isTrue);
    });
  });

  group('hasCompleteAddress', () {
    test('returns true when all address fields are present', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46'),
      );
      expect(client.hasCompleteAddress, isTrue);
    });

    test('returns false when street is missing', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46'),
      );
      expect(client.hasCompleteAddress, isFalse);
    });

    test('returns false when postalCode is missing', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        street: 'Calle Mayor 1',
        city: 'Valencia',
        province: Province.fromCode('46'),
      );
      expect(client.hasCompleteAddress, isFalse);
    });

    test('returns false when city is missing', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        street: 'Calle Mayor 1',
        postalCode: '46001',
        province: Province.fromCode('46'),
      );
      expect(client.hasCompleteAddress, isFalse);
    });

    test('returns false when province is missing', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
      );
      expect(client.hasCompleteAddress, isFalse);
    });

    test('returns false when no address fields are present', () {
      final client = Client(id: 'c-1', nif: nif, name: name);
      expect(client.hasCompleteAddress, isFalse);
    });
  });

  group('hasContactInfo', () {
    test('returns true when email is present', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        email: Email.fromTrusted('juan@gmail.com'),
      );
      expect(client.hasContactInfo, isTrue);
    });

    test('returns true when phone is present', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        phone: PhoneNumber.fromTrusted('612345678'),
      );
      expect(client.hasContactInfo, isTrue);
    });

    test('returns true when both email and phone are present', () {
      final client = Client(
        id: 'c-1',
        nif: nif,
        name: name,
        email: Email.fromTrusted('juan@gmail.com'),
        phone: PhoneNumber.fromTrusted('612345678'),
      );
      expect(client.hasContactInfo, isTrue);
    });

    test('returns false when neither email nor phone is present', () {
      final client = Client(id: 'c-1', nif: nif, name: name);
      expect(client.hasContactInfo, isFalse);
    });
  });
}
