import 'package:feature_settings/src/presentation/bloc/device_management_event.dart';
import 'package:feature_settings/src/presentation/bloc/device_management_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';
import 'package:mollar_sync/mollar_sync.dart';

class DeviceManagementBloc
    extends Bloc<DeviceManagementEvent, DeviceManagementState> {
  DeviceManagementBloc({
    required DeviceRepository deviceRepository,
    required DeviceRegistry deviceRegistry,
  })  : _deviceRepository = deviceRepository,
        _deviceRegistry = deviceRegistry,
        super(const DeviceManagementState()) {
    on<DevicesLoadRequested>(_onLoad);
    on<PairingCodeRefreshRequested>(_onRefreshCode);
    on<DeviceRoleChanged>(_onRoleChanged);
    on<DeviceRevoked>(_onRevoked);
  }

  final DeviceRepository _deviceRepository;
  final DeviceRegistry _deviceRegistry;

  Future<void> _onLoad(
    DevicesLoadRequested event,
    Emitter<DeviceManagementState> emit,
  ) async {
    emit(state.copyWith(status: DeviceManagementStatus.loading));
    final result = await _deviceRepository.getDevices();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DeviceManagementStatus.failure,
          error: failure,
        ),
      ),
      (devices) => emit(
        state.copyWith(
          status: DeviceManagementStatus.loaded,
          devices: devices,
          pairingCode: _deviceRegistry.generatePairingCode(),
        ),
      ),
    );
  }

  Future<void> _onRefreshCode(
    PairingCodeRefreshRequested event,
    Emitter<DeviceManagementState> emit,
  ) async {
    emit(
      state.copyWith(pairingCode: _deviceRegistry.generatePairingCode()),
    );
  }

  Future<void> _onRoleChanged(
    DeviceRoleChanged event,
    Emitter<DeviceManagementState> emit,
  ) async {
    await _deviceRepository.updateDeviceRole(
      deviceId: event.deviceId,
      role: event.role,
    );
    add(const DevicesLoadRequested());
  }

  Future<void> _onRevoked(
    DeviceRevoked event,
    Emitter<DeviceManagementState> emit,
  ) async {
    await _deviceRepository.revokeDevice(event.deviceId);
    add(const DevicesLoadRequested());
  }
}
