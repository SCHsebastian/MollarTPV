class MergeStrategy {
  const MergeStrategy();

  Map<String, dynamic> resolve({
    required Map<String, dynamic> local,
    required Map<String, dynamic> remote,
  }) {
    final localTs = (local['updatedAt'] as int?) ?? 0;
    final remoteTs = (remote['updatedAt'] as int?) ?? 0;

    if (remoteTs > localTs) return remote;
    if (localTs > remoteTs) return local;

    final localDevice = (local['deviceOrigin'] as String?) ?? '';
    final remoteDevice = (remote['deviceOrigin'] as String?) ?? '';
    return localDevice.compareTo(remoteDevice) <= 0 ? local : remote;
  }

  List<Map<String, dynamic>> mergeTable({
    required List<Map<String, dynamic>> localRows,
    required List<Map<String, dynamic>> remoteRows,
    required String primaryKey,
  }) {
    final localIndex = {
      for (final row in localRows) row[primaryKey].toString(): row,
    };

    for (final remoteRow in remoteRows) {
      final key = remoteRow[primaryKey].toString();
      final localRow = localIndex[key];

      if (localRow == null) {
        localIndex[key] = remoteRow;
      } else {
        localIndex[key] = resolve(local: localRow, remote: remoteRow);
      }
    }

    return localIndex.values.toList();
  }
}
