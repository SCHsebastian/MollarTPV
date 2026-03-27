import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/src/entities/complement.dart';
import 'package:mollar_core/mollar_core.dart';

/// Domain contract for complement persistence.
///
/// Complements are add-ons/modifiers associated with a category.
abstract class ComplementRepository {
  /// Returns all complements for a given [categoryId], ordered by sort order.
  Future<Either<Failure, List<Complement>>> getComplementsByCategory(
    String categoryId,
  );

  Future<Either<Failure, Complement>> createComplement(Complement complement);
  Future<Either<Failure, Complement>> updateComplement(Complement complement);
  Future<Either<Failure, Unit>> deleteComplement(String id);
}
