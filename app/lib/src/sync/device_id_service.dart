import 'package:shared_preferences/shared_preferences.dart';

/// Persists this device's assigned ID across app restarts.
///
/// - Hub: stores 'D01' on first launch.
/// - Client: null until paired; stores 'D02', 'D03', etc. after pairing.
class DeviceIdService {
  static const _key = 'mollar_device_id';

  Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> save(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, deviceId);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
