import 'package:flutter/foundation.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

@immutable
sealed class DeviceManagementEvent {
  const DeviceManagementEvent();
}

class DevicesLoadRequested extends DeviceManagementEvent {
  const DevicesLoadRequested();
}

class PairingCodeRefreshRequested extends DeviceManagementEvent {
  const PairingCodeRefreshRequested();
}

class DeviceRoleChanged extends DeviceManagementEvent {
  const DeviceRoleChanged({required this.deviceId, required this.role});

  final String deviceId;
  final DeviceRole role;
}

class DeviceRevoked extends DeviceManagementEvent {
  const DeviceRevoked({required this.deviceId});

  final String deviceId;
}
