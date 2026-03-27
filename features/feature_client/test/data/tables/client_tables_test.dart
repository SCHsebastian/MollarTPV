import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:feature_client/src/data/datasources/client_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ClientDatabase db;

  setUp(() {
    db = ClientDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Clients table', () {
    test('can insert and read a client record', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
        ),
      );

      final records = await db.select(db.clients).get();
      expect(records.length, 1);
      expect(records.first.id, 'client-1');
      expect(records.first.nif, '12345678Z');
      expect(records.first.name, 'Juan García');
      expect(records.first.street, isNull);
      expect(records.first.city, isNull);
    });

    test('nullable address fields can be stored and retrieved', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
          street: const Value('Calle Mayor 1'),
          postalCode: const Value('46001'),
          city: const Value('Valencia'),
          province: const Value('Valencia'),
        ),
      );

      final record = await db.select(db.clients).getSingle();
      expect(record.street, 'Calle Mayor 1');
      expect(record.city, 'Valencia');
    });

    test('email and phone columns can be stored and retrieved', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
          email: const Value('juan@gmail.com'),
          phone: const Value('612345678'),
        ),
      );

      final record = await db.select(db.clients).getSingle();
      expect(record.email, 'juan@gmail.com');
      expect(record.phone, '612345678');
    });

    test('email and phone default to null', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
        ),
      );

      final record = await db.select(db.clients).getSingle();
      expect(record.email, isNull);
      expect(record.phone, isNull);
    });

    test('can insert multiple clients', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
        ),
      );
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-2',
          nif: 'X0000000T',
          name: 'María López',
        ),
      );

      final records = await db.select(db.clients).get();
      expect(records.length, 2);
    });

    test('duplicate id fails (primary key constraint)', () async {
      await db.into(db.clients).insert(
        ClientsCompanion.insert(
          id: 'client-1',
          nif: '12345678Z',
          name: 'Juan García',
        ),
      );

      expect(
        () => db.into(db.clients).insert(
          ClientsCompanion.insert(
            id: 'client-1',
            nif: '12345678Z',
            name: 'Duplicate',
          ),
        ),
        throwsA(anything),
      );
    });
  });
}
