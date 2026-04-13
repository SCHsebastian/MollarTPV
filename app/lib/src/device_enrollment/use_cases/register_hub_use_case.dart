import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

class RegisterHubParams {
  const RegisterHubParams({
    required this.platform,
    required this.appVersion,
  });

  final String platform;
  final String appVersion;
}

class RegisterHubUseCase extends UseCase<DeviceId, RegisterHubParams> {
  RegisterHubUseCase({
    required DeviceRepository deviceRepository,
    required DeviceIdService deviceIdService,
    required EventBus eventBus,
  })  : _deviceRepository = deviceRepository,
        _deviceIdService = deviceIdService,
        _eventBus = eventBus;

  final DeviceRepository _deviceRepository;
  final DeviceIdService _deviceIdService;
  final EventBus _eventBus;

  static const _hubId = 'D01';
  static const _hubName = 'Principal';

  @override
  Future<Either<Failure, DeviceId>> execute(RegisterHubParams params) async {
    final result = await _deviceRepository.registerDevice(
      deviceId: _hubId,
      deviceName: _hubName,
      role: DeviceRole.owner,
      platform: params.platform,
      appVersion: params.appVersion,
    );

    return result.fold(
      Left.new,
      (_) async {
        await _deviceIdService.save(_hubId);
        await _eventBus.publish(
          HubRegistered(
            deviceId: DeviceId.fromTrusted(_hubId),
            deviceName: DeviceName.fromTrusted(_hubName),
          ),
        );
        return Right(DeviceId.fromTrusted(_hubId));
      },
    );
  }
}
