import 'dart:async';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_sync/src/client/sync_client.dart';
import 'package:mollar_sync/src/client/sync_scheduler.dart';
import 'package:mollar_sync/src/discovery/hub_elector.dart';
import 'package:mollar_sync/src/engine/merge_strategy.dart';
import 'package:mollar_sync/src/models/sync_delta.dart';
import 'package:mollar_sync/src/server/sync_server.dart';

enum SyncRole { hub, client, standalone }

class SyncEngine {
  SyncEngine({
    required String deviceId,
    required SyncServer Function() serverFactory,
    required SyncClient Function(String host, int port) clientFactory,
    required Future<Map<String, List<Map<String, dynamic>>>> Function()
        readAllTables,
    required Future<void> Function(
      String tableName,
      List<Map<String, dynamic>> rows,
    ) writeTable,
    int port = 8642,
  })  : _deviceId = deviceId,
        _serverFactory = serverFactory,
        _clientFactory = clientFactory,
        _readAllTables = readAllTables,
        _writeTable = writeTable,
        _port = port;

  final String _deviceId;
  final SyncServer Function() _serverFactory;
  final SyncClient Function(String host, int port) _clientFactory;
  final Future<Map<String, List<Map<String, dynamic>>>> Function()
      _readAllTables;
  final Future<void> Function(
    String tableName,
    List<Map<String, dynamic>> rows,
  ) _writeTable;
  final int _port;

  final _hubElector = HubElector();
  final _mergeStrategy = const MergeStrategy();

  SyncRole _role = SyncRole.standalone;
  SyncServer? _server;
  SyncClient? _client;
  SyncScheduler? _scheduler;
  DateTime _lastSyncedAt = DateTime.fromMillisecondsSinceEpoch(0);

  final _roleController = StreamController<SyncRole>.broadcast();
  Stream<SyncRole> get roleStream => _roleController.stream;
  SyncRole get currentRole => _role;

  Future<void> start() async {
    AppLogger.instance.info(
      'Starting sync engine for device $_deviceId',
      tag: 'SyncEngine',
    );
    final hub = await _hubElector.discoverHub();
    if (hub != null) {
      // Verify the discovered hub is actually reachable before committing to
      // client role — stale mDNS records persist after a dirty process kill.
      final probe = _clientFactory(hub.host, hub.port);
      final alive = await probe.checkHealth();
      probe.dispose();
      if (alive) {
        await _becomeClient(hub.host, hub.port);
      } else {
        AppLogger.instance.info(
          'Discovered hub at ${hub.host}:${hub.port} is unreachable — '
          'becoming hub instead',
          tag: 'SyncEngine',
        );
        await _becomeHub();
      }
    } else {
      await _becomeHub();
    }
  }

  Future<void> _becomeHub() async {
    _role = SyncRole.hub;
    _roleController.add(_role);
    _server = _serverFactory();
    await _server!.start();
    await _hubElector.advertiseHub(port: _port);
    AppLogger.instance.info('This device is now the hub', tag: 'SyncEngine');
  }

  Future<void> _becomeClient(String host, int port) async {
    _role = SyncRole.client;
    _roleController.add(_role);
    _client = _clientFactory(host, port);
    _scheduler = SyncScheduler(onSync: _performSyncCycle);
    _scheduler!.start();
    AppLogger.instance.info(
      'Connected to hub at $host:$port',
      tag: 'SyncEngine',
    );
  }

  Future<void> _performSyncCycle() async {
    if (_client == null) return;

    final remoteDelta = await _client!.pullDelta(_lastSyncedAt);
    if (!remoteDelta.isEmpty) {
      for (final entry in remoteDelta.tableDeltas.entries) {
        final localRows = (await _readAllTables())[entry.key] ?? [];
        final merged = _mergeStrategy.mergeTable(
          localRows: localRows,
          remoteRows: entry.value,
          primaryKey: 'id',
        );
        await _writeTable(entry.key, merged);
      }
    }

    // Drift stores DateTime as Unix seconds; compare in the same unit.
    final lastSyncedSeconds = _lastSyncedAt.millisecondsSinceEpoch ~/ 1000;
    final localData = await _readAllTables();
    final localDelta = SyncDelta(
      tableDeltas: {
        for (final entry in localData.entries)
          if (entry.value.any((row) {
            final ts = row['updatedAt'] as int?;
            return ts != null && ts > lastSyncedSeconds;
          }))
            entry.key: entry.value.where((row) {
              final ts = row['updatedAt'] as int?;
              return ts != null && ts > lastSyncedSeconds;
            }).toList(),
      },
    );

    if (!localDelta.isEmpty) {
      await _client!.pushDelta(localDelta);
    }

    _lastSyncedAt = DateTime.now();
    AppLogger.instance.debug(
      'Sync cycle complete: pulled ${remoteDelta.totalRows},'
      ' pushed ${localDelta.totalRows}',
      tag: 'SyncEngine',
    );
  }

  Future<void> stop() async {
    _scheduler?.stop();
    _client?.dispose();
    await _server?.stop();
    await _hubElector.stopAdvertising();
    _role = SyncRole.standalone;
    _roleController.add(_role);
  }

  /// Triggers an immediate sync cycle outside the scheduler interval.
  ///
  /// Used by InitialSyncPage on mount so the first pull from the hub
  /// happens immediately instead of waiting for the 15-second timer.
  /// No-op if this device is not in client role (scheduler is null).
  Future<void> syncNow() async => _scheduler?.syncNow();

  void dispose() {
    _roleController.close();
  }
}
