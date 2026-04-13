import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

enum DeviceManagementStatus { initial, loading, loaded, failure }

class DeviceManagementState extends Equatable {
  const DeviceManagementState({
    this.status = DeviceManagementStatus.initial,
    this.devices = const [],
    this.pairingCode,
    this.error,
  });

  final DeviceManagementStatus status;
  final List<Device> devices;
  final String? pairingCode;
  final Failure? error;

  bool get isLoading => status == DeviceManagementStatus.loading;
  bool get isLoaded => status == DeviceManagementStatus.loaded;

  DeviceManagementState copyWith({
    DeviceManagementStatus? status,
    List<Device>? devices,
    String? pairingCode,
    Failure? error,
  }) =>
      DeviceManagementState(
        status: status ?? this.status,
        devices: devices ?? this.devices,
        pairingCode: pairingCode ?? this.pairingCode,
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [status, devices, pairingCode, error];
}
