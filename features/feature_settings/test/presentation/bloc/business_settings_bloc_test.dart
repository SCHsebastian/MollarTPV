import 'package:bloc_test/bloc_test.dart';
import 'package:feature_settings/src/domain/usecases/get_business_config_use_case.dart';
import 'package:feature_settings/src/domain/usecases/save_business_config_use_case.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_bloc.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_event.dart';
import 'package:feature_settings/src/presentation/bloc/business_settings_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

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
    province: Province.fromCode('28')!,
    invoiceSeriesPrefix: InvoiceSeries.fromTrusted('FAC'),
    installationNumber: '001',
    softwareId: 'MOLLAR-TPV-001',
    softwareVersion: '1.0.0',
  );

  setUp(() {
    mockGetConfig = MockGetBusinessConfigUseCase();
    mockSaveConfig = MockSaveBusinessConfigUseCase();

    registerFallbackValue(const NoParams());
    registerFallbackValue(
      SaveBusinessConfigParams(
        nif: '12345678Z',
        nombreRazon: 'fallback',
        street: 'street',
        postalCode: '00000',
        city: 'city',
        province: Province.fromCode('08')!,
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
      ),
    );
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
    final saveEvent = BusinessSettingsSaveRequested(
      nif: '12345678Z',
      nombreRazon: 'Test Business SL',
      street: 'Calle Mayor 1',
      postalCode: '28001',
      city: 'Madrid',
      province: Province.fromCode('28')!,
      invoiceSeriesPrefix: 'FAC',
      installationNumber: '001',
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, saved(config)] on success',
      setUp: () {
        when(() => mockSaveConfig(any()))
            .thenAnswer((_) async => Right(testConfig));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(saveEvent),
      expect: () => [
        const BusinessSettingsLoading(),
        BusinessSettingsSaved(config: testConfig),
      ],
    );

    blocTest<BusinessSettingsBloc, BusinessSettingsState>(
      'emits [loading, error] when use case returns validation failure',
      setUp: () {
        when(() => mockSaveConfig(any())).thenAnswer(
          (_) async => const Left(
            ValidationFailure(SpanishTaxIdValidationError.invalidNif),
          ),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(saveEvent),
      expect: () => [
        const BusinessSettingsLoading(),
        const BusinessSettingsError(message: 'invalidNif'),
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
      act: (bloc) => bloc.add(saveEvent),
      expect: () => [
        const BusinessSettingsLoading(),
        const BusinessSettingsError(message: 'save failed'),
      ],
    );
  });
}
