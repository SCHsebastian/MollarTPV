import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_tpv/src/dev/seed_parser.dart';

void main() {
  group('SeedParser', () {
    test('parses valid JSON with all sections', () {
      final json = jsonEncode({
        'templateName': 'Test Template',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
        'categories': [
          {'id': 'cat-1', 'name': 'Cortes', 'color': 4290145660},
        ],
        'products': [
          {
            'id': 'prod-1',
            'name': 'Corte caballero',
            'ticketName': 'Corte cab.',
            'pvp': 15.0,
            'ivaType': 'general',
            'categoryId': 'cat-1',
          },
        ],
        'complements': [
          {
            'id': 'comp-1',
            'name': 'Leche de avena',
            'ticketName': 'Avena',
            'price': 0.30,
            'categoryId': 'cat-1',
            'sortOrder': 0,
          },
        ],
        'clients': [
          {
            'id': 'cli-1',
            'nif': '12345678Z',
            'name': 'Cliente Demo',
          },
        ],
      });

      final result = SeedParser.parse(json);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.templateName, 'Test Template');
          expect(data.businessConfig.nombreRazon, 'Test S.L.');
          expect(data.categories.length, 1);
          expect(data.products.length, 1);
          expect(data.complements.length, 1);
          expect(data.complements.first.name.value, 'Leche de avena');
          expect(data.clients.length, 1);
        },
      );
    });

    test('parses valid JSON with only businessConfig', () {
      final json = jsonEncode({
        'templateName': 'Minimal',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.categories, isEmpty);
          expect(data.products, isEmpty);
          expect(data.complements, isEmpty);
          expect(data.clients, isEmpty);
        },
      );
    });

    test('returns Failure for invalid JSON string', () {
      final result = SeedParser.parse('not json');
      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for missing businessConfig', () {
      final json = jsonEncode({'templateName': 'No Config'});
      final result = SeedParser.parse(json);
      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for invalid NIF in businessConfig', () {
      final json = jsonEncode({
        'templateName': 'Bad NIF',
        'businessConfig': {
          'nif': 'INVALIDNIF',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);
      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for invalid ivaType in product', () {
      final json = jsonEncode({
        'templateName': 'Bad IVA',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
        'products': [
          {
            'id': 'p1',
            'name': 'Bad',
            'ticketName': 'Bad',
            'pvp': 10.0,
            'ivaType': 'nonexistent',
          },
        ],
      });

      final result = SeedParser.parse(json);
      expect(result.isLeft(), isTrue);
    });

    test('applies defaults for optional BusinessConfig fields', () {
      final json = jsonEncode({
        'templateName': 'Defaults',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);

      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.businessConfig.countryCode, 'ES');
          expect(data.businessConfig.softwareName, 'Mollar TPV');
          expect(data.businessConfig.nombreComercial, isNull);
        },
      );
    });
  });
}
