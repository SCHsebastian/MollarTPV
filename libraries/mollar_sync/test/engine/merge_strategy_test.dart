import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';

void main() {
  late MergeStrategy strategy;

  setUp(() {
    strategy = const MergeStrategy();
  });

  group('MergeStrategy', () {
    test('remote row wins when updatedAt is later', () {
      final local = {
        'id': 'p1',
        'name': 'Haircut',
        'updatedAt': DateTime(2026, 3, 26, 10).millisecondsSinceEpoch,
        'deviceOrigin': 'D01',
      };
      final remote = {
        'id': 'p1',
        'name': 'Corte de pelo',
        'updatedAt': DateTime(2026, 3, 26, 10, 5).millisecondsSinceEpoch,
        'deviceOrigin': 'D02',
      };
      final winner = strategy.resolve(local: local, remote: remote);
      expect(winner['name'], 'Corte de pelo');
    });

    test('local row wins when updatedAt is later', () {
      final local = {
        'id': 'p1',
        'name': 'Corte premium',
        'updatedAt': DateTime(2026, 3, 26, 11).millisecondsSinceEpoch,
        'deviceOrigin': 'D01',
      };
      final remote = {
        'id': 'p1',
        'name': 'Haircut',
        'updatedAt': DateTime(2026, 3, 26, 10).millisecondsSinceEpoch,
        'deviceOrigin': 'D02',
      };
      final winner = strategy.resolve(local: local, remote: remote);
      expect(winner['name'], 'Corte premium');
    });

    test('on tie, lower deviceOrigin wins (deterministic)', () {
      final ts = DateTime(2026, 3, 26, 10).millisecondsSinceEpoch;
      final local = {
        'id': 'p1',
        'name': 'From D02',
        'updatedAt': ts,
        'deviceOrigin': 'D02',
      };
      final remote = {
        'id': 'p1',
        'name': 'From D01',
        'updatedAt': ts,
        'deviceOrigin': 'D01',
      };
      final winner = strategy.resolve(local: local, remote: remote);
      expect(winner['name'], 'From D01');
    });

    test('mergeTable inserts new remote rows', () {
      final localRows = <Map<String, dynamic>>[];
      final remoteRows = [
        {
          'id': 'p1',
          'name': 'New product',
          'updatedAt': DateTime(2026, 3, 26, 10).millisecondsSinceEpoch,
          'deviceOrigin': 'D02',
        },
      ];
      final result = strategy.mergeTable(
        localRows: localRows,
        remoteRows: remoteRows,
        primaryKey: 'id',
      );
      expect(result.length, 1);
      expect(result[0]['name'], 'New product');
    });

    test('mergeTable keeps local rows not in remote', () {
      final localRows = [
        {
          'id': 'p1',
          'name': 'Local only',
          'updatedAt': DateTime(2026, 3, 26, 10).millisecondsSinceEpoch,
          'deviceOrigin': 'D01',
        },
      ];
      final result = strategy.mergeTable(
        localRows: localRows,
        remoteRows: <Map<String, dynamic>>[],
        primaryKey: 'id',
      );
      expect(result.length, 1);
      expect(result[0]['name'], 'Local only');
    });
  });
}
