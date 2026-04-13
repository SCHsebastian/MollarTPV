import 'package:get_it/get_it.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';
import 'package:mollar_tpv/src/sync/app_table_sync_adapter.dart';

class SyncEngineInitializer {
  SyncEngineInitializer({
    required AppTableSyncAdapter adapter,
    required DeviceRegistry deviceRegistry,
    required DeviceRepository deviceRepository,
    required GetIt sl,
  })  : _adapter = adapter,
        _deviceRegistry = deviceRegistry,
        _deviceRepository = deviceRepository,
        _sl = sl;

  final AppTableSyncAdapter _adapter;
  final DeviceRegistry _deviceRegistry;
  final DeviceRepository _deviceRepository;
  final GetIt _sl;

  Future<void> initialize(DeviceId deviceId) async {
    if (_sl.isRegistered<SyncEngine>()) return;
    final engine = _build(deviceId.value);
    _sl.registerSingleton<SyncEngine>(engine);
    await engine.start();
    AppLogger.instance.info(
      'SyncEngine started as ${deviceId.value}',
      tag: 'SyncEngineInitializer',
    );
  }

  SyncEngine _build(String deviceId) {
    return SyncEngine(
      deviceId: deviceId,
      serverFactory: () => SyncServer(
        tableReader: _adapter.readTable,
        tableWriter: _adapter.writeTable,
        roleLookup: (id) async {
          final result = await _deviceRepository.getDeviceById(id);
          return result.fold((_) => null, (d) => d?.role);
        },
        pairDevice: ({
          required String code,
          required String deviceName,
          required String platform,
          required String appVersion,
        }) async {
          if (!_deviceRegistry.validatePairingCode(code)) return null;
          final existingDevices =
              (await _deviceRepository.getDevices()).getOrElse((_) => []);
          final newId = _deviceRegistry.nextDeviceId(existingDevices);
          await _deviceRepository.registerDevice(
            deviceId: newId,
            deviceName: deviceName,
            role: DeviceRole.terminal,
            platform: platform,
            appVersion: appVersion,
          );
          return DeviceInfo(
            deviceId: newId,
            deviceName: deviceName,
            role: DeviceRole.terminal,
            platform: platform,
            appVersion: appVersion,
          );
        },
      ),
      clientFactory: (host, port) => SyncClient(
        hubHost: host,
        hubPort: port,
        deviceId: deviceId,
      ),
      readAllTables: _adapter.readAllSyncableTables,
      writeTable: _adapter.writeTable,
    );
  }
}
