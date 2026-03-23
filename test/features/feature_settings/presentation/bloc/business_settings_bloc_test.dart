import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/get_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/domain/usecases/save_business_config_use_case.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_bloc.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_event.dart';
import 'package:mollar_tpv/features/feature_settings/presentation/bloc/business_settings_state.dart';

class MockGetBusinessConfigUseCase extends Mock
    implements GetBusinessConfigUseCase {}

class MockSaveBusinessConfigUseCase extends Mock
    implements SaveBusinessConfigUseCase {}

void main() {
  late MockGetBusinessConfigUseCase mockGetConfig;
  late MockSaveBusinessConfigUseCase mockSaveConfig;

  // Extract a valid SpanishTaxId once for use across tests.
  final validNif =
      (SpanishTaxId.parse('12345678Z')
              as Right<ValidationFailure, SpanishTaxId>)
          .value;

  final testConfig = BusinessConfig(
    nif: validNif,
    nombreRazon: 'Test Business SL',
    street: 'Calle Mayor 1',
    postalCode: '28001',
    city: 'Madrid',
    province: 'Madrid',
    invoiceSeriesPrefix: 'FAC',
    installationNumber: '001',
    softwareId: 'MOLLAR-TPV-001',
    softwareVersion: '1.0.0',
  );

  setUp(() {
    mockGetConfig = MockGetBusinessConfigUseCase();
    mockSaveConfig = MockSaveBusinessConfigUseCase();

    registerFallbackValue(const NoParams());
    registerFallbackValue(testConfig);
  });

  BusinessSettingsBloc buildBloc() => BusinessSettingsBloc(
        getBusinessConfigUseCase: mockGetConfig,
        saveBusinessConfigUseCase: mockSaveConfig,
      );

  // ---------------------------------------------------------------------------
  // Load
  // ---------------------------------------------------------------------------

  group('BusinessSettingsLoadRequested', () {
    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, loaded(config)] when config exists',
      setUp: () {
        when(() => mockGetConfig(any()))
            .thenAnswer((_) async => Right(testConfig));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const BusinessSettingsLoadRequested()),
      expect: () => [
        const BusinessSettingsLoading(),
        BusinessSettingsLoaded(config: testConfig),
      ],
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, loaded(null)] when no config exists',
      setUp: () {
        when(() => mockGetConfig(any()))
            .thenAnswer((_) async => const Right(null));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const BusinessSettingsLoadRequested()),
      expect: () => [
        const BusinessSettingsLoading(),
        const BusinessSettingsLoaded(),
      ],
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, error] when repository fails',
      setUp: () {
        when(() => mockGetConfig(any())).thenAnswer(
          (_) async => const Left(CacheFailure('db error')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const BusinessSettingsLoadRequested()),
      expect: () => [
        const BusinessSettingsLoading(),
        const BusinessSettingsError(message: 'db error'),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------

  group('BusinessSettingsSaveRequested', () {
    const saveEventWithValidNif = BusinessSettingsSaveRequested(
      nif: '12345678Z',
      nombreRazon: 'Test Business SL',
      street: 'Calle Mayor 1',
      postalCode: '28001',
      city: 'Madrid',
      province: 'Madrid',
      invoiceSeriesPrefix: 'FAC',
      installationNumber: '001',
    );

    const saveEventWithInvalidNif = BusinessSettingsSaveRequested(
      nif: 'INVALID',
      nombreRazon: 'Test Business SL',
      street: 'Calle Mayor 1',
      postalCode: '28001',
      city: 'Madrid',
      province: 'Madrid',
      invoiceSeriesPrefix: 'FAC',
      installationNumber: '001',
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [error] (no loading) when NIF is invalid',
      build: buildBloc,
      act: (bloc) => bloc.add(saveEventWithInvalidNif),
      expect: () => [
        isA<BusinessSettingsError>(),
      ],
      // Verify that saveConfig was never called — the bloc returned early after
      // NIF validation failed, before emitting a loading state.
      verify: (_) {
        verifyNever(() => mockSaveConfig(any()));
      },
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, saved(config)] on success with valid NIF',
      setUp: () {
        when(() => mockSaveConfig(any()))
            .thenAnswer((_) async => Right(testConfig));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(saveEventWithValidNif),
      expect: () => [
        const BusinessSettingsLoading(),
        BusinessSettingsSaved(config: testConfig),
      ],
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, error] when repository fails on save',
      setUp: () {
        when(() => mockSaveConfig(any())).thenAnswer(
          (_) async => const Left(CacheFailure('save failed')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(saveEventWithValidNif),
      expect: () => [
        const BusinessSettingsLoading(),
        const BusinessSettingsError(message: 'save failed'),
      ],
    );
  });
}
