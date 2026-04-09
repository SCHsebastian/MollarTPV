import 'package:drift/drift.dart';
import 'package:feature_settings/src/data/daos/device_dao.dart';
import 'package:feature_settings/src/data/datasources/settings_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl({required this.dao});
  final DeviceDao dao;

  @override
  Future<Either<Failure, List<Device>>> getDevices() async {
    try {
      final records = await dao.getAllDevices();
      return Right(records.map(_toEntity).toList());
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Device?>> getDeviceById(String deviceId) async {
    try {
      final record = await dao.getById(deviceId);
      return Right(record != null ? _toEntity(record) : null);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> registerDevice({
    required String deviceId,
    required String deviceName,
    required DeviceRole role,
    required String platform,
    required String appVersion,
  }) async {
    try {
      final existing = await dao.getById(deviceId);
      await dao.upsert(
        DevicesCompanion(
          deviceId: Value(deviceId),
          deviceName: Value(deviceName),
          role: Value(role.name),
          platform: Value(platform),
          appVersion: Value(appVersion),
          lastSeenAt: Value(DateTime.now()),
          registeredAt: Value(existing?.registeredAt ?? DateTime.now()),
        ),
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateDeviceRole({
    required String deviceId,
    required DeviceRole role,
  }) async {
    try {
      final existing = await dao.getById(deviceId);
      if (existing == null) {
        return Left(CacheFailure('Device $deviceId not found'));
      }
      await dao.upsert(
        existing.toCompanion(true).copyWith(role: Value(role.name)),
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> revokeDevice(String deviceId) async {
    try {
      await dao.deleteById(deviceId);
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLastSeen(String deviceId) async {
    try {
      final existing = await dao.getById(deviceId);
      if (existing == null) return const Right(null);
      await dao.upsert(
        existing
            .toCompanion(true)
            .copyWith(lastSeenAt: Value(DateTime.now())),
      );
      return const Right(null);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  Device _toEntity(DeviceRecord r) => Device(
        deviceId: DeviceId.fromTrusted(r.deviceId),
        deviceName: DeviceName.fromTrusted(r.deviceName),
        role: DeviceRole.values.byName(r.role),
        platform: r.platform,
        appVersion: r.appVersion,
        lastSeenAt: r.lastSeenAt,
        registeredAt: r.registeredAt,
      );
}
