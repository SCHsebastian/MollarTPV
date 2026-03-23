import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_data/converters/spanish_tax_id_converter.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/business_config_repository.dart';
import 'package:mollar_tpv/features/feature_settings/data/datasources/business_config_dao.dart';

class BusinessConfigRepositoryImpl implements BusinessConfigRepository {
  BusinessConfigRepositoryImpl({required BusinessConfigDao businessConfigDao})
      : _dao = businessConfigDao;

  final BusinessConfigDao _dao;
  static const _nifConverter = SpanishTaxIdConverter();

  @override
  Future<Either<Failure, BusinessConfig?>> getConfig() async {
    try {
      final record = await _dao.getConfig();
      return Right(record == null ? null : _toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get business config: $e'));
    }
  }

  @override
  Future<Either<Failure, BusinessConfig>> saveConfig(
    BusinessConfig config,
  ) async {
    try {
      await _dao.saveConfig(
        BusinessConfigsCompanion.insert(
          id: '', // overridden by DAO singleton ID
          nif: _nifConverter.toSql(config.nif),
          nombreRazon: config.nombreRazon,
          nombreComercial: Value(config.nombreComercial),
          street: config.street,
          postalCode: config.postalCode,
          city: config.city,
          province: config.province,
          countryCode: Value(config.countryCode),
          invoiceSeriesPrefix: config.invoiceSeriesPrefix,
          installationNumber: config.installationNumber,
          softwareId: config.softwareId,
          softwareVersion: config.softwareVersion,
          softwareName: Value(config.softwareName),
        ),
      );
      return Right(config);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to save business config: $e'));
    }
  }

  BusinessConfig _toDomain(BusinessConfigRecord record) {
    return BusinessConfig(
      nif: _nifConverter.fromSql(record.nif),
      nombreRazon: record.nombreRazon,
      nombreComercial: record.nombreComercial,
      street: record.street,
      postalCode: record.postalCode,
      city: record.city,
      province: record.province,
      countryCode: record.countryCode,
      invoiceSeriesPrefix: record.invoiceSeriesPrefix,
      installationNumber: record.installationNumber,
      softwareId: record.softwareId,
      softwareVersion: record.softwareVersion,
      softwareName: record.softwareName,
    );
  }
}
