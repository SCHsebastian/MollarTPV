import 'package:drift/native.dart';
import 'package:feature_settings/src/data/datasources/business_config_dao.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';
import 'package:feature_settings/src/data/repositories/business_config_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  late SettingsDatabase db;
  late BusinessConfigDao dao;
  late BusinessConfigRepositoryImpl repository;

  final testNif = SpanishTaxId.parse('B00000018').getOrElse(
    (_) => throw StateError('invalid test NIF'),
  );

  final testConfig = BusinessConfig(
    nif: testNif,
    nombreRazon: 'Peluquería Ana',
    street: 'Calle Mayor 5',
    postalCode: '28001',
    city: 'Madrid',
    province: Province.fromCode('28') ?? Province.values.first,
    invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
    installationNumber: '1234567890',
    softwareId: 'MOLLAR-TPV',
    softwareVersion: '1.0.0',
  );

  setUp(() {
    db = SettingsDatabase(NativeDatabase.memory());
    dao = BusinessConfigDao(db);
    repository = BusinessConfigRepositoryImpl(businessConfigDao: dao);
  });

  tearDown(() async {
    await db.close();
  });

  // ---------------------------------------------------------------------------
  // getConfig
  // ---------------------------------------------------------------------------
  group('getConfig', () {
    test('returns Right(null) on empty database', () async {
      final result = await repository.getConfig();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c, isNull),
      );
    });

    test('returns Right(config) after save', () async {
      await repository.saveConfig(testConfig);
      final result = await repository.getConfig();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) {
          expect(c, isNotNull);
          expect(c!.nombreRazon, testConfig.nombreRazon);
          expect(c.nif.value, testNif.value);
          expect(c.city, 'Madrid');
        },
      );
    });
  });

  // ---------------------------------------------------------------------------
  // saveConfig
  // ---------------------------------------------------------------------------
  group('saveConfig', () {
    test('returns Right(config) on first save', () async {
      final result = await repository.saveConfig(testConfig);
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c.nombreRazon, testConfig.nombreRazon),
      );
    });

    test('upserts — second save overwrites the first', () async {
      await repository.saveConfig(testConfig);

      final updated = testConfig.copyWith(nombreRazon: 'Barbería Juan');
      await repository.saveConfig(updated);

      final result = await repository.getConfig();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c?.nombreRazon, 'Barbería Juan'),
      );
    });

    test('persists invoiceSeriesPrefix', () async {
      await repository.saveConfig(testConfig);
      final result = await repository.getConfig();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(
          c?.invoiceSeriesPrefix.value,
          testConfig.invoiceSeriesPrefix.value,
        ),
      );
    });

    test('persists optional nombreComercial', () async {
      final configWithComercial = testConfig.copyWith(
        nombreComercial: 'Ana Beauty',
      );
      await repository.saveConfig(configWithComercial);

      final result = await repository.getConfig();
      result.fold(
        (f) => fail('Expected Right: $f'),
        (c) => expect(c?.nombreComercial, 'Ana Beauty'),
      );
    });
  });
}
