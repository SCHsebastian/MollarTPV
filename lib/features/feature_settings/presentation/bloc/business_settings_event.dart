import 'package:freezed_annotation/freezed_annotation.dart';

part 'business_settings_event.freezed.dart';

@freezed
sealed class BusinessSettingsEvent with _$BusinessSettingsEvent {
  const factory BusinessSettingsEvent.loadRequested() =
      BusinessSettingsLoadRequested;

  const factory BusinessSettingsEvent.saveRequested({
    required String nif,
    required String nombreRazon,
    String? nombreComercial,
    required String street,
    required String postalCode,
    required String city,
    required String province,
    required String invoiceSeriesPrefix,
    required String installationNumber,
  }) = BusinessSettingsSaveRequested;
}
