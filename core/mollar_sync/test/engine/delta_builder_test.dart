import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_sync/src/engine/delta_builder.dart';

// Drift stores DateTime columns as Unix seconds, so test rows must use the
// same unit as the production DAOs. See DeltaBuilder.buildDelta.
int _unixSeconds(DateTime dt) => dt.millisecondsSinceEpoch ~/ 1000;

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
            'updatedAt': _unixSeconds(DateTime(2026, 3, 26, 9)),
          },
          {
            'id': 'p2',
            'name': 'New',
            'updatedAt': _unixSeconds(DateTime(2026, 3, 26, 11)),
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
            'updatedAt': _unixSeconds(DateTime(2026, 3, 26, 9)),
          },
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(delta.isEmpty, true);
    });

    test('includes rows from multiple tables', () {
      final since = DateTime(2026, 3, 26, 10);
      final ts = _unixSeconds(DateTime(2026, 3, 26, 11));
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
            'updatedAt': _unixSeconds(DateTime(2026, 3, 26, 11)),
          },
        ],
        'clients': [
          {
            'id': 'c1',
            'updatedAt': _unixSeconds(DateTime(2026, 3, 26, 9)),
          },
        ],
      };
      final delta = builder.buildDelta(allRows: allRows, since: since);
      expect(delta.tableDeltas.containsKey('products'), true);
      expect(delta.tableDeltas.containsKey('clients'), false);
    });
  });
}
