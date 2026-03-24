import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SettingsDatabase db;

  setUp(() {
    db = SettingsDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('BusinessConfigs table', () {
    test('can insert and read a business config record', () async {
      await db.into(db.businessConfigs).insert(
        BusinessConfigsCompanion.insert(
          id: '1',
          nif: '12345678Z',
          nombreRazon: 'Peluquería Mollar S.L.',
          street: 'Calle Mayor 1',
          postalCode: '46001',
          city: 'Valencia',
          province: 'Valencia',
          invoiceSeriesPrefix: 'A',
          installationNumber: '001',
          softwareId: 'MOLLAR-TPV',
          softwareVersion: '1.0.0',
        ),
      );

      final records = await db.select(db.businessConfigs).get();
      expect(records.length, 1);
      expect(records.first.id, '1');
      expect(records.first.nif, '12345678Z');
      expect(records.first.nombreRazon, 'Peluquería Mollar S.L.');
      expect(records.first.countryCode, 'ES'); // default applied
      expect(records.first.softwareName, 'Mollar TPV'); // default applied
      expect(records.first.nombreComercial, isNull); // nullable
    });

    test('singleton upsert: second insert with id=1 replaces the first',
        () async {
      await db.into(db.businessConfigs).insertOnConflictUpdate(
        BusinessConfigsCompanion.insert(
          id: '1',
          nif: '12345678Z',
          nombreRazon: 'Original Name',
          street: 'Calle Mayor 1',
          postalCode: '46001',
          city: 'Valencia',
          province: 'Valencia',
          invoiceSeriesPrefix: 'A',
          installationNumber: '001',
          softwareId: 'MOLLAR-TPV',
          softwareVersion: '1.0.0',
        ),
      );

      await db.into(db.businessConfigs).insertOnConflictUpdate(
        BusinessConfigsCompanion.insert(
          id: '1',
          nif: '87654321Q',
          nombreRazon: 'Updated Name',
          street: 'Calle Mayor 1',
          postalCode: '46001',
          city: 'Valencia',
          province: 'Valencia',
          invoiceSeriesPrefix: 'B',
          installationNumber: '001',
          softwareId: 'MOLLAR-TPV',
          softwareVersion: '1.0.1',
        ),
      );

      final records = await db.select(db.businessConfigs).get();
      expect(records.length, 1); // still only one record
      expect(records.first.nombreRazon, 'Updated Name');
      expect(records.first.nif, '87654321Q');
    });

    test('nullable nombreComercial can be stored and retrieved', () async {
      await db.into(db.businessConfigs).insert(
        BusinessConfigsCompanion.insert(
          id: '1',
          nif: '12345678Z',
          nombreRazon: 'Peluquería Mollar',
          nombreComercial: const Value('Mollar Peluquería'),
          street: 'Calle Mayor 1',
          postalCode: '46001',
          city: 'Valencia',
          province: 'Valencia',
          invoiceSeriesPrefix: 'A',
          installationNumber: '001',
          softwareId: 'MOLLAR-TPV',
          softwareVersion: '1.0.0',
        ),
      );

      final record = await db.select(db.businessConfigs).getSingle();
      expect(record.nombreComercial, 'Mollar Peluquería');
    });
  });
}
