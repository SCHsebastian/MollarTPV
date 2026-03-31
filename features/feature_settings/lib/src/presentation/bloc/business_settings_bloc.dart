import 'package:feature_settings/src/domain/usecases/get_business_config_use_case.dart';
import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';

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
    emit(const BusinessSettingsLoading());

    final params = SaveBusinessConfigParams(
      nif: event.nif,
      nombreRazon: event.nombreRazon,
      nombreComercial: event.nombreComercial,
      street: event.street,
      postalCode: event.postalCode,
      city: event.city,
      province: event.province,
      invoiceSeriesPrefix: event.invoiceSeriesPrefix,
      installationNumber: event.installationNumber,
    );

    final result = await _saveConfig(params);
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
