import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';
import 'package:feature_catalog/src/data/datasources/complement_dao.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class ComplementRepositoryImpl implements ComplementRepository {
  ComplementRepositoryImpl({required ComplementDao complementDao})
      : _dao = complementDao;

  final ComplementDao _dao;

  Complement _toDomain(ComplementRecord record) => Complement(
        id: record.id,
        name: ComplementName.fromTrusted(record.name),
        ticketName: record.ticketName,
        price: Money.fromTrusted(record.price),
        categoryId: record.categoryId,
        sortOrder: record.sortOrder,
      );

  @override
  Future<Either<Failure, List<Complement>>> getComplementsByCategory(
    String categoryId,
  ) async {
    try {
      final records = await _dao.getComplementsByCategory(categoryId);
      return Right(records.map(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get complements: $e'));
    }
  }

  @override
  Future<Either<Failure, Complement>> createComplement(
    Complement complement,
  ) async {
    try {
      await _dao.insertComplement(
        ComplementsCompanion.insert(
          id: complement.id,
          name: complement.name.value,
          ticketName: complement.ticketName,
          price: complement.price.value,
          categoryId: complement.categoryId,
          sortOrder: Value(complement.sortOrder),
        ),
      );
      return Right(complement);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create complement: $e'));
    }
  }

  @override
  Future<Either<Failure, Complement>> updateComplement(
    Complement complement,
  ) async {
    try {
      await _dao.updateComplement(
        ComplementsCompanion(
          id: Value(complement.id),
          name: Value(complement.name.value),
          ticketName: Value(complement.ticketName),
          price: Value(complement.price.value),
          categoryId: Value(complement.categoryId),
          sortOrder: Value(complement.sortOrder),
        ),
      );
      return Right(complement);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update complement: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteComplement(String id) async {
    try {
      await _dao.deleteComplementById(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete complement: $e'));
    }
  }
}
