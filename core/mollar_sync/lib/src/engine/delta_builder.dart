import 'package:mollar_sync/src/models/sync_delta.dart';

class DeltaBuilder {
  const DeltaBuilder();

  SyncDelta buildDelta({
    required Map<String, List<Map<String, dynamic>>> allRows,
    required DateTime since,
  }) {
    // Drift stores DateTime as Unix seconds; compare in the same unit.
    final sinceSeconds = since.millisecondsSinceEpoch ~/ 1000;
    final deltas = <String, List<Map<String, dynamic>>>{};

    for (final entry in allRows.entries) {
      final changedRows = entry.value
          .where((row) {
            final updatedAt = row['updatedAt'] as int?;
            return updatedAt == null || updatedAt > sinceSeconds;
          })
          .toList();
      if (changedRows.isNotEmpty) {
        deltas[entry.key] = changedRows;
      }
    }

    return SyncDelta(tableDeltas: deltas);
  }
}
