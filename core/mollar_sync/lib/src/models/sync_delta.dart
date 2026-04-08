class SyncDelta {
  const SyncDelta({required this.tableDeltas});

  factory SyncDelta.fromJson(Map<String, dynamic> json) {
    final deltas = <String, List<Map<String, dynamic>>>{};
    for (final entry in json.entries) {
      final rows = (entry.value as List<dynamic>)
          .cast<Map<String, dynamic>>();
      deltas[entry.key] = rows;
    }
    return SyncDelta(tableDeltas: deltas);
  }

  final Map<String, List<Map<String, dynamic>>> tableDeltas;

  int get totalRows =>
      tableDeltas.values.fold(0, (sum, rows) => sum + rows.length);

  bool get isEmpty => tableDeltas.isEmpty || totalRows == 0;

  Map<String, dynamic> toJson() => tableDeltas;
}
