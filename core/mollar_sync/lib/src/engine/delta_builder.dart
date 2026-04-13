import 'package:mollar_sync/src/models/sync_delta.dart';

class DeltaBuilder {
  const DeltaBuilder();

  SyncDelta buildDelta({
    required Map<String, List<Map<String, dynamic>>> allRows,
    required DateTime since,
  }) {
    final sinceMs = since.millisecondsSinceEpoch;
    final deltas = <String, List<Map<String, dynamic>>>{};

    for (final entry in allRows.entries) {
      final changedRows = entry.value
          .where((row) {
            final updatedAt = row['updatedAt'] as int?;
            return updatedAt == null || updatedAt > sinceMs;
          })
          .toList();
      if (changedRows.isNotEmpty) {
        deltas[entry.key] = changedRows;
      }
    }

    return SyncDelta(tableDeltas: deltas);
  }
}
