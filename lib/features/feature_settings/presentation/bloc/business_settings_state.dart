import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';

part 'business_settings_state.freezed.dart';

@freezed
sealed class BusinessSettingsState with _$BusinessSettingsState {
  const factory BusinessSettingsState.initial() =
      BusinessSettingsInitial;

  const factory BusinessSettingsState.loading() =
      BusinessSettingsLoading;

  const factory BusinessSettingsState.loaded({
    BusinessConfig? config,
  }) = BusinessSettingsLoaded;

  const factory BusinessSettingsState.saved({
    required BusinessConfig config,
  }) = BusinessSettingsSaved;

  const factory BusinessSettingsState.error({
    required String message,
  }) = BusinessSettingsError;
}
