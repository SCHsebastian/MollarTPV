import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/get_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/save_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_event.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_state.dart';

class BusinessSettingsBloc
    extends Bloc<BusinessSettingsEvent, BusinessSettingsState> {
  BusinessSettingsBloc({
    required GetBusinessConfigUseCase getBusinessConfigUseCase,
    required SaveBusinessConfigUseCase saveBusinessConfigUseCase,
  })  : _getConfig = getBusinessConfigUseCase,
        _saveConfig = saveBusinessConfigUseCase,
        super(const BusinessSettingsInitial()) {
    on<BusinessSettingsLoadRequested>(_onLoad);
    on<BusinessSettingsSaveRequested>(_onSave);
  }

  final GetBusinessConfigUseCase _getConfig;
  final SaveBusinessConfigUseCase _saveConfig;

  // Default software identity constants.
  static const _softwareId = 'MOLLAR-TPV-001';
  static const _softwareVersion = '1.0.0';

  Future<void> _onLoad(
    BusinessSettingsLoadRequested event,
    Emitter<BusinessSettingsState> emit,
  ) async {
    emit(const BusinessSettingsLoading());
    final result = await _getConfig(const NoParams());
    result.fold(
      (failure) => emit(
        BusinessSettingsError(message: failure.message),
      ),
      (config) => emit(BusinessSettingsLoaded(config: config)),
    );
  }

  Future<void> _onSave(
    BusinessSettingsSaveRequested event,
    Emitter<BusinessSettingsState> emit,
  ) async {
    // Validate NIF before attempting to save.
    final nifResult = SpanishTaxId.parse(event.nif);

    switch (nifResult) {
      case Left(:final value):
        emit(BusinessSettingsError(message: value.message));
        return;
      case Right(:final value):
        emit(const BusinessSettingsLoading());

        final config = BusinessConfig(
          nif: value,
          nombreRazon: event.nombreRazon,
          nombreComercial: event.nombreComercial,
          street: event.street,
          postalCode: event.postalCode,
          city: event.city,
          province: event.province,
          invoiceSeriesPrefix: event.invoiceSeriesPrefix,
          installationNumber: event.installationNumber,
          softwareId: _softwareId,
          softwareVersion: _softwareVersion,
        );

        final result = await _saveConfig(config);
        result.fold(
          (failure) => emit(
            BusinessSettingsError(message: failure.message),
          ),
          (saved) => emit(
            BusinessSettingsSaved(config: saved),
          ),
        );
    }
  }
}
