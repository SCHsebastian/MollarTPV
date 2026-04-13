import 'package:flutter/foundation.dart';
import 'package:mollar_tpv/src/sync/device_id_service.dart';

/// Guards all routes until this device has been assigned an identity.
///
/// Works with GoRouter's `redirect` + `refreshListenable` so that:
/// 1. On first launch (no stored device ID), all routes redirect to `/device-enrollment`.
/// 2. After hub registration or terminal pairing, [markEnrolled] is called,
///    which notifies GoRouter to re-evaluate and let the user through.
class DeviceEnrollmentGuard extends ChangeNotifier {
  DeviceEnrollmentGuard({required DeviceIdService deviceIdService})
      : _deviceIdService = deviceIdService;

  final DeviceIdService _deviceIdService;

  bool _isEnrolled = false;
  bool _checked = false;

  bool get isEnrolled => _isEnrolled;
  bool get hasChecked => _checked;

  Future<void> check() async {
    final id = await _deviceIdService.load();
    _isEnrolled = id != null;
    _checked = true;
    notifyListeners();
  }

  void markEnrolled() {
    _isEnrolled = true;
    notifyListeners();
  }
}
