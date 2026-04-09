import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/src/entities/device.dart';

/// Repository interface for device management operations.
abstract class DeviceRepository {
  Future<Either<Failure, List<Device>>> getDevices();
  Future<Either<Failure, Device?>> getDeviceById(String deviceId);
  Future<Either<Failure, void>> registerDevice({
    required String deviceId,
    required String deviceName,
    required DeviceRole role,
    required String platform,
    required String appVersion,
  });
  Future<Either<Failure, void>> updateDeviceRole({
    required String deviceId,
    required DeviceRole role,
  });
  Future<Either<Failure, void>> revokeDevice(String deviceId);
  Future<Either<Failure, void>> updateLastSeen(String deviceId);
}
