import 'package:mollar_device_domain/mollar_device_domain.dart';

class DeviceInfo {
  const DeviceInfo({
    required this.deviceId,
    required this.deviceName,
    required this.role,
    required this.platform,
    required this.appVersion,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      deviceId: json['deviceId'] as String,
      deviceName: json['deviceName'] as String,
      role: DeviceRole.values.byName(json['role'] as String),
      platform: json['platform'] as String,
      appVersion: json['appVersion'] as String,
    );
  }

  final String deviceId;
  final String deviceName;
  final DeviceRole role;
  final String platform;
  final String appVersion;

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'deviceName': deviceName,
        'role': role.name,
        'platform': platform,
        'appVersion': appVersion,
      };
}
