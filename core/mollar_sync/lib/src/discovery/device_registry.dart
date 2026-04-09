import 'dart:math';

import 'package:mollar_device_domain/mollar_device_domain.dart';

class DeviceRegistry {
  DeviceRegistry();

  String? _activePairingCode;
  DateTime? _pairingCodeExpiry;
  final _random = Random.secure();

  String generatePairingCode({
    Duration duration = const Duration(seconds: 60),
  }) {
    _activePairingCode = (_random.nextInt(900000) + 100000).toString();
    _pairingCodeExpiry = DateTime.now().add(duration);
    return _activePairingCode!;
  }

  bool validatePairingCode(String code) {
    if (_activePairingCode == null || _pairingCodeExpiry == null) return false;
    if (DateTime.now().isAfter(_pairingCodeExpiry!)) {
      _activePairingCode = null;
      return false;
    }
    return code == _activePairingCode;
  }

  String nextDeviceId(List<Device> existingDevices) {
    final existingIds = existingDevices
        .map((d) => d.deviceId.value)
        .where((id) => id.startsWith('D'))
        .map((id) => int.tryParse(id.substring(1)) ?? 0)
        .toList();
    final maxId =
        existingIds.isEmpty ? 0 : existingIds.reduce((a, b) => a > b ? a : b);
    return 'D${(maxId + 1).toString().padLeft(2, '0')}';
  }
}
