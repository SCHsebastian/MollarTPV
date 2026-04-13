import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_device_domain/src/value_objects/device_id.dart';
import 'package:mollar_device_domain/src/value_objects/device_name.dart';

part 'device.freezed.dart';

/// Role assigned to a device, controlling write permissions.
///
/// - [owner]: Full control. Can manage devices, edit catalog/clients/settings.
/// - [manager]: Can edit catalog and clients. Cannot manage devices or
///   settings.
/// - [terminal]: Checkout only. Can issue invoices but cannot modify shared
///   data.
enum DeviceRole { owner, manager, terminal }

/// Domain entity representing a registered device on the local network.
@freezed
abstract class Device with _$Device {
  const factory Device({
    required DeviceId deviceId,
    required DeviceName deviceName,
    required DeviceRole role,
    required String platform,
    required String appVersion,
    required DateTime lastSeenAt,
    required DateTime registeredAt,
  }) = _Device;
}
