import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/src/value_objects/device_id.dart';
import 'package:mollar_device_domain/src/value_objects/device_name.dart';

/// Emitted when this device is successfully paired to a hub as a terminal.
class TerminalPaired extends DomainEvent {
  TerminalPaired({
    required this.deviceId,
    required this.deviceName,
  }) : super(aggregateId: deviceId.value, aggregateType: 'Device');

  TerminalPaired.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required String rawDeviceId,
    required String rawDeviceName,
  })  : deviceId = DeviceId.fromTrusted(rawDeviceId),
        deviceName = DeviceName.fromTrusted(rawDeviceName),
        super.reconstruct();

  final DeviceId deviceId;
  final DeviceName deviceName;

  @override
  String get eventType => 'TerminalPaired';

  @override
  Map<String, dynamic> toPayload() => {
        'deviceId': deviceId.value,
        'deviceName': deviceName.value,
      };
}
