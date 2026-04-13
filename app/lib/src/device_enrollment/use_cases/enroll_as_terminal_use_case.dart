import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart' show DeviceInfo;
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class EnrollAsTerminalUseCase extends UseCase<DeviceId, DeviceInfo> {
  EnrollAsTerminalUseCase({
    required DeviceIdService deviceIdService,
    required EventBus eventBus,
  })  : _deviceIdService = deviceIdService,
        _eventBus = eventBus;

  final DeviceIdService _deviceIdService;
  final EventBus _eventBus;

  @override
  Future<Either<Failure, DeviceId>> execute(DeviceInfo params) async {
    final deviceIdResult = DeviceId.create(params.deviceId);
    if (deviceIdResult.isLeft()) {
      return Left(
        deviceIdResult.getLeft().getOrElse(
              () => const ValidationFailure(DeviceIdValidationError.empty),
            ),
      );
    }
    final deviceId =
        deviceIdResult.getOrElse((_) => throw StateError('unreachable'));

    final deviceNameResult = DeviceName.create(params.deviceName);
    if (deviceNameResult.isLeft()) {
      return Left(
        deviceNameResult.getLeft().getOrElse(
              () => const ValidationFailure(DeviceNameValidationError.empty),
            ),
      );
    }
    final deviceName =
        deviceNameResult.getOrElse((_) => throw StateError('unreachable'));

    await _deviceIdService.save(params.deviceId);
    await _eventBus.publish(
      TerminalPaired(deviceId: deviceId, deviceName: deviceName),
    );
    return Right(deviceId);
  }
}
