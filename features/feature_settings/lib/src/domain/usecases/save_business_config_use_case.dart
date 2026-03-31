import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class SaveBusinessConfigUseCase
    extends UseCase<BusinessConfig, SaveBusinessConfigParams> {
  SaveBusinessConfigUseCase(
    this._repository, {
    required EventBus eventBus,
  }) : _eventBus = eventBus;

  final BusinessConfigRepository _repository;
  final EventBus _eventBus;

  // Default software identity constants.
  static const _softwareId = 'MOLLAR-TPV-001';
  static const _softwareVersion = '1.0.0';

  @override
  Future<Either<Failure, BusinessConfig>> execute(
    SaveBusinessConfigParams params,
  ) async {
    // Validate NIF.
    final nifResult = SpanishTaxId.parse(params.nif);
    if (nifResult.isLeft()) {
      return Left(nifResult.getLeft().toNullable()!);
    }

    // Validate InvoiceSeries.
    final seriesResult = InvoiceSeries.create(params.invoiceSeriesPrefix);
    if (seriesResult.isLeft()) {
      return Left(seriesResult.getLeft().toNullable()!);
    }

    // Determine if this is the first-time setup or an update.
    final existingResult = await _repository.getConfig();
    final isFirstTime = existingResult.fold((_) => true, (c) => c == null);

    final config = BusinessConfig(
      nif: nifResult.getOrElse((_) => throw StateError('unreachable')),
      nombreRazon: params.nombreRazon,
      nombreComercial: params.nombreComercial,
      street: params.street,
      postalCode: params.postalCode,
      city: params.city,
      province: params.province,
      invoiceSeriesPrefix: seriesResult.getOrElse(
        (_) => throw StateError('unreachable'),
      ),
      installationNumber: params.installationNumber,
      softwareId: _softwareId,
      softwareVersion: _softwareVersion,
    );

    final result = await _repository.saveConfig(config);

    await result.fold(
      (_) async {},
      (saved) async => _eventBus.publish(
        isFirstTime
            ? BusinessConfigured(
                nif: saved.nif.value,
                nombreRazon: saved.nombreRazon,
              )
            : BusinessConfigUpdated(nif: saved.nif.value),
      ),
    );

    return result;
  }
}

class SaveBusinessConfigParams {
  const SaveBusinessConfigParams({
    required this.nif,
    required this.nombreRazon,
    this.nombreComercial,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.province,
    required this.invoiceSeriesPrefix,
    required this.installationNumber,
  });

  final String nif;
  final String nombreRazon;
  final String? nombreComercial;
  final String street;
  final String postalCode;
  final String city;
  final Province province;
  final String invoiceSeriesPrefix;
  final String installationNumber;
}
