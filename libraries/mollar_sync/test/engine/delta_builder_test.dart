import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_sync/src/engine/delta_builder.dart';

void main() {
  late DeltaBuilder builder;

  setUp(() {
    builder = const DeltaBuilder();
  });

  group('DeltaBuilder', () {
    test('filters rows with updatedAt after since timestamp', () {
      final since = DateTime(2026, 3, 26, 10);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'name': 'Old',
            'updatedAt': DateTime(2026, 3, 26, 9).millisecondsSinceEpoch,
          },
          {
            'id': 'p2',
            'name': 'New',
            'updatedAt': DateTime(2026, 3, 26, 11).millisecondsSinceEpoch,
          },
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(delta.tableDeltas['products']!.length, 1);
      expect(delta.tableDeltas['products']![0]['id'], 'p2');
    });

    test('returns empty delta when no rows changed', () {
      final since = DateTime(2026, 3, 26, 12);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'updatedAt': DateTime(2026, 3, 26, 9).millisecondsSinceEpoch,
          },
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(delta.isEmpty, true);
    });

    test('includes rows from multiple tables', () {
      final since = DateTime(2026, 3, 26, 10);
      final ts = DateTime(2026, 3, 26, 11).millisecondsSinceEpoch;
      final allRows = {
        'products': [
          {'id': 'p1', 'updatedAt': ts},
        ],
        'clients': [
          {'id': 'c1', 'updatedAt': ts},
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(
        delta.tableDeltas.keys,
        containsAll(['products', 'clients']),
      );
      expect(delta.totalRows, 2);
    });

    test('excludes tables with no changed rows', () {
      final since = DateTime(2026, 3, 26, 10);
      final allRows = {
        'products': [
          {
            'id': 'p1',
            'updatedAt': DateTime(2026, 3, 26, 11).millisecondsSinceEpoch,
          },
        ],
        'clients': [
          {
            'id': 'c1',
            'updatedAt': DateTime(2026, 3, 26, 9).millisecondsSinceEpoch,
          },
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(delta.tableDeltas.containsKey('products'), true);
      expect(delta.tableDeltas.containsKey('clients'), false);
    });
  });
}
