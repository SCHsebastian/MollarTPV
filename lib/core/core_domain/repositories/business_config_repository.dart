import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for business configuration persistence.
///
/// Shared in core because multiple features (settings, invoicing) need
/// access to the emitting business details for Veri*factu compliance.
abstract class BusinessConfigRepository {
  /// Returns the current business config, or `null` if not yet configured.
  Future<Either<Failure, BusinessConfig?>> getConfig();

  /// Creates or updates the single business configuration (upsert).
  Future<Either<Failure, BusinessConfig>> saveConfig(BusinessConfig config);
}
